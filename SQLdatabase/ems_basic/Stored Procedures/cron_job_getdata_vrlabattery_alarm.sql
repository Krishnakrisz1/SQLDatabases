
-- Exec  [exi_trans].[cron_job_getdata_vrlabattery_alarm]
CREATE PROCEDURE [exi_trans].[cron_job_getdata_vrlabattery_alarm]
AS
BEGIN

-- Step 1: Get latest battery info per controller
WITH LatestBatteryInfo AS (
    SELECT 
        ref_controller_id,
        s_no,
        site_code,
        batt_temp,
        site_id,
        received_on,
        ROW_NUMBER() OVER (
            PARTITION BY ref_controller_id 
            ORDER BY received_on DESC
        ) AS rn
    FROM exi_trans.exi_battery_info WITH(NOLOCK)
    WHERE received_on >= DATEADD(MINUTE, -10, GETDATE())
)

-- Step 2: Join with entry data and apply alert rules
SELECT
    li.ref_controller_id AS controller_id,
    li.s_no,
    li.site_code,
    li.batt_temp AS batt_tmp,
    tbtey.batt_soc,
    tbtey.batt_index, 
    tbtey.batt_volt, 
    li.site_id,
    li.received_on,
    sci.cabin_type,
    sci.controller_code,
    sci.controller_name,
   
    CASE
        WHEN TRY_CAST(tbtey.batt_volt AS FLOAT) >= ai.alert_set_val THEN 0
        WHEN TRY_CAST(tbtey.batt_volt AS FLOAT) <= ai.alert_clear_val THEN 1
        ELSE 1
    END AS battery_volt_high_alert_status,

    CASE
        WHEN TRY_CAST(tbtey.batt_volt AS FLOAT) <= ait.alert_set_val THEN 0
        WHEN TRY_CAST(tbtey.batt_volt AS FLOAT) >= ait.alert_clear_val THEN 1
        ELSE 1
    END AS battery_volt_low_alert_status,

    CASE
        WHEN TRY_CAST(tbtey.batt_soc AS FLOAT) <= aif.alert_set_val THEN 0
        ELSE 1
    END AS battery_soc_status,

    CASE
        WHEN TRY_CAST(li.batt_temp AS FLOAT) >= ail.alert_set_val THEN 0
        WHEN TRY_CAST(li.batt_temp AS FLOAT) <= ail.alert_clear_val THEN 1
        ELSE 1
    END AS battery_temperature_high_alert_status,

    CASE
        WHEN TRY_CAST(li.batt_temp AS FLOAT) <= aim.alert_set_val THEN 0
        WHEN TRY_CAST(li.batt_temp AS FLOAT) >= aim.alert_clear_val THEN 1
        ELSE 1
    END AS battery_temperature_low_alert_status,

    1 AS battery_lost_status
INTO #BatteryAlertStatusTemp
FROM LatestBatteryInfo li
JOIN [exi_trans].[exi_battery_entry_info] tbtey WITH(NOLOCK)
    ON tbtey.ref_batt_sno = li.s_no
LEFT JOIN [ems_shared].[exi_mas].[site_controller_info] sci WITH(NOLOCK)
    ON sci.is_deleted = 0 AND sci.controller_id = li.ref_controller_id
LEFT JOIN [ems_shared].[mas].[alert_info] ai WITH(NOLOCK) ON ai.alert_id = 30 -- High Volt 
LEFT JOIN [ems_shared].[mas].[alert_info] ait WITH(NOLOCK) ON ait.alert_id = 31 -- Low Volt
LEFT JOIN [ems_shared].[mas].[alert_info] aif WITH(NOLOCK) ON aif.alert_id = 32 -- SOC Alert
LEFT JOIN [ems_shared].[mas].[alert_info] ail WITH(NOLOCK)  ON ail.alert_id = 33 -- High Temp 
LEFT JOIN [ems_shared].[mas].[alert_info] aim WITH(NOLOCK)  ON aim.alert_id = 34 -- Low Temp 
WHERE li.rn = 1
    AND li.ref_controller_id IS NOT NULL
    AND li.site_id IS NOT NULL
    AND sci.cabin_type IS NOT NULL
    AND sci.controller_type <> 'DPC';

-- Step 3: Detect controllers where last 3 entries are low voltage alerts
SELECT DISTINCT ref_controller_id
INTO #ControllerIDsWithAlert
FROM (
    SELECT
        elii.ref_controller_id,
        tbtey.batt_volt,
        CASE
            WHEN TRY_CAST(tbtey.batt_volt AS FLOAT) <= ait.alert_set_val THEN 0
            WHEN TRY_CAST(tbtey.batt_volt AS FLOAT) >= ait.alert_clear_val THEN 1
            ELSE NULL
        END AS battery_volt_low_alert_status,
        ROW_NUMBER() OVER (
            PARTITION BY elii.ref_controller_id 
            ORDER BY elii.received_on DESC
        ) AS RowNum
    FROM exi_trans.exi_battery_info elii WITH(NOLOCK)
    JOIN [exi_trans].[exi_battery_entry_info] tbtey WITH(NOLOCK)
        ON tbtey.ref_batt_sno = elii.s_no
    LEFT JOIN [ems_shared].[mas].[alert_info] ait WITH(NOLOCK) ON ait.alert_id = 31 -- Low Volt
) Ranked
WHERE RowNum <= 3 AND battery_volt_low_alert_status = 0;

-- Step 4: Update battery lost status
UPDATE t
SET t.battery_lost_status = 0
FROM #BatteryAlertStatusTemp t
WHERE t.controller_id IN (
    SELECT ref_controller_id FROM #ControllerIDsWithAlert
);

-- Step 5: Final output
SELECT * FROM #BatteryAlertStatusTemp;

-- Step 6: Cleanup
DROP TABLE IF EXISTS #BatteryAlertStatusTemp;
DROP TABLE IF EXISTS #ControllerIDsWithAlert;
End


