
-- Exec  [exi_trans].[cron_job_getdata_wcbmsbattery_alarm]
CREATE PROCEDURE [exi_trans].[cron_job_getdata_wcbmsbattery_alarm]
AS
BEGIN
-- Step 1: Get the latest s_no for each controller in last 10 minutes

WITH LatestSnoPerController AS (

    SELECT

        ref_controller_id,

        site_code,

        site_id,

        s_no,

        received_on,

        ROW_NUMBER() OVER (

            PARTITION BY ref_controller_id

            ORDER BY received_on DESC

        ) AS rn

    FROM [exi_trans].[exi_li_ion_info] WITH(NOLOCK)

    WHERE received_on >= DATEADD(MINUTE, -10, GETDATE())

)

-- Step 2: Aggregate all li_index readings for the latest s_no

SELECT

    lii.ref_controller_id AS controller_id,

    lii.site_code,

    MAX(lii.received_on) AS received_on,

    MAX(sci.cabin_type) AS cabin_type,

    MAX(sci.controller_code) AS controller_code,

    MIN(CAST(lie.li_volt AS DECIMAL(10,2))) AS min_volt,

    MAX(CAST(lie.li_volt AS DECIMAL(10,2))) AS max_volt,

    MIN(CAST(lie.li_temp AS DECIMAL(10,2))) AS min_temp,

    MAX(CAST(lie.li_temp AS DECIMAL(10,2))) AS max_temp,

    MAX(CAST(lie.li_module_soc AS FLOAT)) AS li_module_soc

INTO #BatteryAggregate

FROM LatestSnoPerController lii

JOIN [exi_trans].[exi_li_ion_entry_info] lie WITH(NOLOCK)

    ON lie.ref_li_ion = lii.s_no

JOIN [ems_shared].[exi_mas].[site_controller_info] sci WITH(NOLOCK)

    ON sci.controller_id = lii.ref_controller_id AND sci.is_deleted = 0 --AND sci.controller_type <> 'DPC'

WHERE lii.rn = 1

GROUP BY lii.ref_controller_id, lii.site_code;

-- Step 3: Join with alert_info and compute status flags

SELECT

    agg.controller_id,

    agg.site_code,

    agg.min_volt,

    agg.max_volt,

    agg.min_temp,

    agg.max_temp,

    agg.li_module_soc,

    agg.received_on,

    agg.cabin_type,

    agg.controller_code,

    -- Use thresholds to compute alert statuses

    CASE 

        WHEN agg.min_volt <= ai.alert_set_val THEN 1

        WHEN agg.min_volt >= ai.alert_clear_val THEN 0

        ELSE 0

    END AS battery_volt_low_alert_status,

    CASE 

        WHEN agg.max_volt >= ait.alert_set_val THEN 1

        WHEN agg.max_volt <= ait.alert_clear_val THEN 0

        ELSE 0

    END AS battery_volt_high_alert_status,

    CASE 

        WHEN agg.min_temp <= aim.alert_set_val THEN 1

        WHEN agg.min_temp >= aim.alert_clear_val THEN 0

        ELSE 0

    END AS battery_temperature_low_alert_status,

    CASE 

        WHEN agg.max_temp >= ail.alert_set_val THEN 1

        WHEN agg.max_temp <= ail.alert_clear_val THEN 0

        ELSE 0

    END AS battery_temperature_high_alert_status,

    CASE 

        WHEN agg.li_module_soc <= aif.alert_set_val THEN 1

        ELSE 0

    END AS battery_soc_status,

    0 AS battery_lost_status

INTO #BatteryAlertStatusTemp

FROM #BatteryAggregate agg

LEFT JOIN [ems_shared].[mas].[alert_info] ai  WITH(NOLOCK) ON ai.alert_id = 37 -- Low volt

LEFT JOIN [ems_shared].[mas].[alert_info] ait WITH(NOLOCK) ON ait.alert_id = 36 -- High volt

LEFT JOIN [ems_shared].[mas].[alert_info] aif WITH(NOLOCK) ON aif.alert_id = 38 -- SOC

LEFT JOIN [ems_shared].[mas].[alert_info] ail WITH(NOLOCK) ON ail.alert_id = 39 -- High temp

LEFT JOIN [ems_shared].[mas].[alert_info] aim WITH(NOLOCK) ON aim.alert_id = 40 -- Low temp;

-- Step 4: Battery lost status detection (same as before)

SELECT DISTINCT ref_controller_id

INTO #ControllerIDsWithAlert

FROM (

    SELECT

        elii.s_no,

        elii.ref_controller_id,

        eliei.li_volt,

        CASE

            WHEN CAST(eliei.li_volt AS DECIMAL(10,2)) <= ait.alert_set_val THEN 1

            WHEN CAST(eliei.li_volt AS DECIMAL(10,2)) >= ait.alert_clear_val THEN 0 

            ELSE NULL

        END AS battery_volt_low_alert_status,

        ROW_NUMBER() OVER (PARTITION BY elii.ref_controller_id ORDER BY elii.s_no) AS RowNum

    FROM [exi_trans].[exi_li_ion_info] elii WITH (NOLOCK)

    JOIN [exi_trans].[exi_li_ion_entry_info] eliei WITH (NOLOCK)

        ON eliei.ref_li_ion = elii.s_no

    LEFT JOIN [ems_shared].[mas].[alert_info] ait WITH(NOLOCK) ON ait.alert_id = 41

) AS Ranked

WHERE RowNum <= 3 AND battery_volt_low_alert_status = 1;

-- Step 5: Update lost status

UPDATE t

SET t.battery_lost_status = 1

FROM #BatteryAlertStatusTemp t

WHERE t.controller_id IN (

    SELECT ref_controller_id FROM #ControllerIDsWithAlert

);

-- Step 6: Final output

SELECT * FROM #BatteryAlertStatusTemp;

-- Clean-up

DROP TABLE IF EXISTS #BatteryAggregate;

DROP TABLE IF EXISTS #ControllerIDsWithAlert;
 
DROP TABLE IF EXISTS #BatteryAlertStatusTemp;
 
 
End

