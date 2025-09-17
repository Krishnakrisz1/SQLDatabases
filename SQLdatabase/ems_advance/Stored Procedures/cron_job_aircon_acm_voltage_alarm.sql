-- Exec [ems_advance].[trans].[cron_job_aircon_acm_voltage_alarm]
CREATE PROCEDURE [trans].[cron_job_aircon_acm_voltage_alarm]
AS
BEGIN
SET NOCOUNT ON;
-- Drop temp table if already exists
IF OBJECT_ID('tempdb..#TempFilteredPrimaryGPIO') IS NOT NULL
    DROP TABLE #TempFilteredPrimaryGPIO;

-- Step 1: Get top 3 most recent records per site_code
SELECT 
    gdp.*,
    si.ref_gateway_type,
    ROW_NUMBER() OVER (PARTITION BY gdp.site_code ORDER BY gdp.received_on DESC) AS rn
INTO #TempFilteredPrimaryGPIO
FROM [ems_gpio].[trans].[gpio_data_primary] gdp  WITH (NOLOCK)
LEFT JOIN [ems_shared].[mas].[site_info] si 
    ON si.site_short_name = gdp.site_code  
WHERE gdp.received_on >= DATEADD(minute, -17, GETDATE()) and si.ref_gateway_type = 4;

-- Now filter only top 3 rows per site_code
DELETE FROM #TempFilteredPrimaryGPIO
WHERE rn > 3;

-- Step 2: Check consistency across all 3 rows for each field
-- and insert into #PrimaryGPIO temp table
SELECT 
    t1.site_code,
    t1.ref_gateway_type,
   CASE WHEN t1.m_r1 = t2.m_r1 AND t1.m_r1 = t3.m_r1 THEN t1.m_r1 END AS m_r1,
    CASE WHEN t1.m_r2 = t2.m_r2 AND t1.m_r2 = t3.m_r2 THEN t1.m_r2 END AS m_r2,
    CASE WHEN t1.m_r3 = t2.m_r3 AND t1.m_r3 = t3.m_r3 THEN t1.m_r3 END AS m_r3,
    CASE WHEN t1.m_r4 = t2.m_r4 AND t1.m_r4 = t3.m_r4 THEN t1.m_r4 END AS m_r4
INTO #PrimaryGPIO
FROM 
    #TempFilteredPrimaryGPIO t1
JOIN 
    #TempFilteredPrimaryGPIO t2 ON t1.site_code = t2.site_code AND t2.rn = 2
JOIN 
    #TempFilteredPrimaryGPIO t3 ON t1.site_code = t3.site_code AND t3.rn = 3
WHERE t1.rn = 1;




-- Drop temp table if already exists
IF OBJECT_ID('tempdb..#TempFilteredSecondaryGPIO') IS NOT NULL
    DROP TABLE #TempFilteredSecondaryGPIO;
-- Step 1: Get top 3 most recent records per site_code
SELECT 
   *
INTO #TempFilteredSecondaryGPIO
FROM (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY site_code ORDER BY received_on DESC) AS rn
    FROM [ems_gpio].[trans].[gpio_data_secondary]  WITH (NOLOCK)
    WHERE received_on >= DATEADD(minute, -17, GETDATE())
) t
WHERE rn <= 3;
-- Step 2: Check consistency across all 3 rows for each field
-- and insert into #SecondaryGPIO temp table

SELECT 
    t1.site_code,
    CASE WHEN t1.m_r1 = t2.m_r1 AND t1.m_r1 = t3.m_r1 THEN t1.m_r1 END AS m_r1,
    CASE WHEN t1.m_r2 = t2.m_r2 AND t1.m_r2 = t3.m_r2 THEN t1.m_r2 END AS m_r2,
    CASE WHEN t1.m_r3 = t2.m_r3 AND t1.m_r3 = t3.m_r3 THEN t1.m_r3 END AS m_r3,
    CASE WHEN t1.m_r4 = t2.m_r4 AND t1.m_r4 = t3.m_r4 THEN t1.m_r4 END AS m_r4
INTO #SecondaryGPIO
FROM 
    #TempFilteredSecondaryGPIO t1
JOIN 
    #TempFilteredSecondaryGPIO t2 ON t1.site_code = t2.site_code AND t2.rn = 2
JOIN 
    #TempFilteredSecondaryGPIO t3 ON t1.site_code = t3.site_code AND t3.rn = 3
WHERE t1.rn = 1;
-- Final Select

WITH VoltageThresholdMap AS (
    SELECT *
    FROM (VALUES(22.0, 26, 22), (23.0, 27, 23), (24.0, 28, 24), (25.0, 29, 25), (26.0, 26, 22), (27.0, 27, 23), (28.0, 28, 24), (29.0, 29, 25), (44.0, 26, 22), (45.0, 27, 23),
        (46.0, 28, 24), (47.0, 29, 25), (48.0, 26, 22), (49.0, 27, 23), (50.0, 28, 24), (51.0, 29, 25)) AS map(acm_id, low_alert_id, high_alert_id)
),
Thresholds AS (
    SELECT 
        alert_id,
        alert_set_val,
        alert_clear_val
    FROM ems_shared.mas.alert_info
	Where alert_id in (22,23,24,25,26,27,28,29,42,43)
),
LatestACMeterData AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY site_id, slave_id
               ORDER BY received_on DESC
           ) AS rn
    FROM trans.meter_data_piu  WITH (NOLOCK)
    WHERE 
        ((slave_id BETWEEN 22.0 AND 29.0 OR slave_id BETWEEN 44.0 AND 51.0) OR (modbus_timer BETWEEN 22.0 AND 29.0 OR modbus_timer BETWEEN 44.0 AND 51.0)) AND 
		  received_on >= DATEADD(minute, -10, GETDATE())
),


EvaluatedData AS (
    SELECT 
        m.m_rv,
        m.m_yv,
        m.m_bv,
		m.m_ri,
		m.m_yi,
		m.m_bi,
        CASE 
		WHEN (ISNULL(m.m_rv, 0.0) = 0.0 AND   ISNULL(m.m_yv, 0.0) > 0.0) AND ISNULL(m.m_bv, 0.0) = 0.0  /*AND 
			(slave_id BETWEEN 22.0 AND 29.0 OR slave_id BETWEEN 44.0 AND 51.0)*/ THEN '1PH'
		WHEN (ISNULL(m.m_rv, 0.0) > 0.0 OR ISNULL(m.m_yv, 0.0) > 0.0 OR ISNULL(m.m_bv, 0.0) > 0.0) /*AND 
			(modbus_timer BETWEEN 22.0 AND 29.0 OR modbus_timer BETWEEN 44.0 AND 51.0)*/ THEN '3PH'
		ELSE 'NA'
        END AS phase_type,
        lt.alert_clear_val AS low_volt_threshold,
        ht.alert_set_val   AS high_volt_threshold,
		-- High Voltage Alarms
        CASE 
            WHEN
                ((m.modbus_timer BETWEEN 22.0 AND 29.0 OR m.modbus_timer BETWEEN 44.0 AND 51.0) AND 
                    (ISNULL(m.m_rv, 0) > ht.alert_set_val OR 
                     ISNULL(m.m_yv, 0) > ht.alert_set_val OR 
                     ISNULL(m.m_bv, 0) > ht.alert_set_val)) OR
                ((m.slave_id BETWEEN 22.0 AND 29.0 OR m.slave_id BETWEEN 44.0 AND 51.0) AND 
                    ISNULL(m.m_yv, 0) > ht.alert_set_val)
            THEN 1 ELSE 0
        END AS h_vol_alarm,
		-- Low Voltage Alarms
        CASE 
            WHEN
                ((m.modbus_timer BETWEEN 22.0 AND 29.0 OR m.modbus_timer BETWEEN 44.0 AND 51.0) AND 
                    ((m.m_rv > 0 AND m.m_rv < lt.alert_clear_val) OR 
                     (m.m_yv > 0 AND m.m_yv < lt.alert_clear_val) OR 
                     (m.m_bv > 0 AND m.m_bv < lt.alert_clear_val))) OR
                ((m.slave_id BETWEEN 22.0 AND 29.0 OR m.slave_id BETWEEN 44.0 AND 51.0) AND 
                    (m.m_yv > 0 AND m.m_yv < lt.alert_clear_val))
            THEN 1 ELSE 0
        END AS l_vol_alarm,
		CASE 
			-- Primary GPIO relay mappings
			WHEN m.slave_id IN (22, 44) OR m.modbus_timer IN (22, 44) THEN gp.m_r1
			WHEN m.slave_id IN (23, 45) OR m.modbus_timer IN (23, 45) THEN gp.m_r2
			WHEN m.slave_id IN (24, 46) OR m.modbus_timer IN (24, 46) THEN gp.m_r3
			WHEN m.slave_id IN (25, 47) OR m.modbus_timer IN (25, 47) THEN gp.m_r4
			-- Secondary GPIO relay mappings
			WHEN m.slave_id IN (26, 48) OR m.modbus_timer IN (26, 48) THEN gs.m_r1
			WHEN m.slave_id IN (27, 49) OR m.modbus_timer IN (27, 49) THEN gs.m_r2
			WHEN m.slave_id IN (28, 50) OR m.modbus_timer IN (28, 50) THEN gs.m_r3
			WHEN m.slave_id IN (29, 51) OR m.modbus_timer IN (29, 51) THEN gs.m_r4
			ELSE NULL
		END AS relay_status,	  
           m.site_id,
    CASE 
        WHEN (m.slave_id BETWEEN 22.0 AND 29.0) OR (m.slave_id BETWEEN 44.0 AND 51.0) THEN m.slave_id
        WHEN (m.modbus_timer BETWEEN 22.0 AND 29.0) OR (m.modbus_timer BETWEEN 44.0 AND 51.0) THEN m.modbus_timer
        ELSE NULL
    END AS slave_id,
    m.site_code,
    m.received_on
    FROM LatestACMeterData m
    CROSS APPLY (
        SELECT TOP 1 acm_id, low_alert_id, high_alert_id 
        FROM VoltageThresholdMap
        WHERE acm_id = 
			CASE 
				WHEN (m.slave_id BETWEEN 22.0 AND 29.0) OR (m.slave_id BETWEEN 44.0 AND 51.0)THEN m.slave_id
				WHEN (m.modbus_timer BETWEEN 22.0 AND 29.0) OR (m.modbus_timer BETWEEN 44.0 AND 51.0) THEN m.modbus_timer
			END) vt
    LEFT JOIN Thresholds lt ON lt.alert_id = vt.low_alert_id
    LEFT JOIN Thresholds ht ON ht.alert_id = vt.high_alert_id
	LEFT JOIN #PrimaryGPIO gp ON gp.site_code  COLLATE SQL_Latin1_General_CP1_CS_AS = m.site_code  COLLATE SQL_Latin1_General_CP1_CS_AS
	LEFT JOIN #SecondaryGPIO gs ON gs.site_code  COLLATE SQL_Latin1_General_CP1_CS_AS = m.site_code  COLLATE SQL_Latin1_General_CP1_CS_AS
	WHERE m.rn = 1
)
SELECT  
    /*m_rv, m_yv, m_bv, phase_type,*/ h_vol_alarm, l_vol_alarm,phase_type,
    /*site_id,*/ 
           CASE 
			 when relay_status is null then 3 --WHEN relay_status IS NULL THEN 3  -- No relay data
			 when phase_type = '1PH' AND relay_status = 1 AND ISNULL(m_yi, 0) > 0  THEN 1  -- Sigle phase and Should be OFF but current exists
			 when phase_type = '1PH' AND relay_status = 0 AND ISNULL(m_yi, 0) = 0  THEN 2 --  Single Phase and Should be ON but no current
            WHEN phase_type = '3PH' AND relay_status = 1 AND
			(ISNULL(m_ri, 0) > 0 OR ISNULL(m_yi, 0) > 0 OR ISNULL(m_bi, 0) > 0) THEN 1 -- Three phase and Should be OFF but current exists
            WHEN phase_type = '3PH' AND relay_status = 0 AND
			(ISNULL(m_ri, 0) = 0 AND ISNULL(m_yi, 0) = 0 AND ISNULL(m_bi, 0) = 0) THEN 2 -- Three phase and Should be ON but no current
			ELSE 0 -- Alarm resolved
        END AS aircon_missing_lost_status,
		  CAST(slave_id AS INT) AS slave_id, site_code, received_on
FROM EvaluatedData
--ORDER BY site_id, slave_id;
END