

-- EXEC [ems_advance].[trans].[Cron_job_getdata_battery_vrla]

CREATE PROCEDURE [trans].[Cron_job_getdata_battery_vrla]
AS
DECLARE 
@btvhighcurr int,
@btvhighv int,
@btvlowv int,
@btvlowsoc int,
@btvhighsoc int,
@btvhightemp int,
@btvlowtemp int;
begin
----- get min val and max val from alert master -----
SELECT  @btvhighcurr=alert_max_val -- high current
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 233;

SELECT  @btvhighv=alert_max_val -- high volt
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 235;

SELECT  @btvlowv=alert_min_val -- low volt
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 236;

SELECT  @btvlowsoc=alert_min_val -- low soc
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 613;

SELECT  @btvhighsoc=alert_max_val -- high soc
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 617;

SELECT  @btvhightemp=alert_max_val -- high temp (PCB)
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 240;

SELECT  @btvlowtemp=alert_min_val -- low temp (PCB)
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 621;

WITH RankedData AS (
    SELECT
        bi.site_code,
        CASE
            WHEN bi.total_batt_current >= CAST(@btvhighcurr AS varchar) THEN 1
            ELSE 0
        END AS bt_high_curr,
        CASE
            WHEN bi.vrla_float_volt >= CAST(@btvhighv AS varchar) THEN 1
            WHEN bi.vrla_float_volt <= CAST(@btvlowv AS varchar) THEN 2
            ELSE 0
        END AS bt_high_low_volt,
        CASE
            WHEN bi.batt_temp >= CAST(@btvhightemp AS varchar) THEN 1
            WHEN bi.batt_temp <= CAST(@btvlowtemp AS varchar) THEN 2
            ELSE 0
        END AS bt_high_low_temp,
        CASE
            WHEN bi.s_no = bei.ref_batt_sno AND bei.batt_index = 1 and bei.batt_soc <= CAST(@btvlowsoc AS varchar) THEN 1
            WHEN bi.s_no = bei.ref_batt_sno AND bei.batt_index = 1 and bei.batt_soc >= CAST(@btvhighsoc AS varchar) THEN 2
            ELSE 0
        END AS bt_soc_1, 
        CASE
            WHEN bi.s_no = bei.ref_batt_sno AND bei.batt_index = 2 and bei.batt_soc <= CAST(@btvlowsoc AS varchar) THEN 1
            WHEN bi.s_no = bei.ref_batt_sno AND bei.batt_index = 2 and bei.batt_soc >= CAST(@btvhighsoc AS varchar) THEN 2
            ELSE 0
        END AS bt_soc_2, 
        CASE
            WHEN bi.s_no = bei.ref_batt_sno AND bei.batt_index = 3 and bei.batt_soc <= CAST(@btvlowsoc AS varchar) THEN 1
            WHEN bi.s_no = bei.ref_batt_sno AND bei.batt_index = 3 and bei.batt_soc >= CAST(@btvhighsoc AS varchar) THEN 2
            ELSE 0
        END AS bt_soc_3, 
        CASE
            WHEN bi.s_no = bei.ref_batt_sno and bei.batt_index = 4 and bei.batt_soc <= CAST(@btvlowsoc AS varchar) THEN 1
            WHEN bi.s_no = bei.ref_batt_sno and bei.batt_index = 4 and bei.batt_soc >= CAST(@btvhighsoc AS varchar) THEN 2
            ELSE 0
        END AS bt_soc_4, 
        bi.received_on,
        ROW_NUMBER() OVER (PARTITION BY bi.site_code ORDER BY bi.received_on DESC) AS RowNum
    FROM
        [ems_basic].[exi_trans].[exi_battery_info] bi
        INNER JOIN [ems_basic].[exi_trans].[exi_battery_entry_info] bei ON bi.s_no = bei.ref_batt_sno
    WHERE
        bi.received_on >= DATEADD(MINUTE, -10, GETDATE()) AND bi.site_code IS NOT NULL
)


SELECT
    bt_high_curr,
    bt_high_low_volt,
    bt_high_low_temp,
    bt_soc_1,
	bt_soc_2,
	bt_soc_3,
	bt_soc_4,
    site_code
FROM
    RankedData
WHERE
    RowNum between 1 and 4;
end

