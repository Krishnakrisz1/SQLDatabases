
--EXEC [ems_advance].[trans].[Cron_job_getdata_DGdata]

-- select * from [ems_advance].[trans].[meter_data_dg] ORDER BY received_on DESC 



CREATE PROCEDURE [trans].[Cron_job_getdata_DGdata]
AS
BEGIN
--select *  FROM [ems_shared].[mas].[alert_info]

 DECLARE
 @gu_min INT,
 @gu_max INT,

 @m_avg_curr_min INT,
 @m_avg_curr_max INT,
 @ph_min INT,
 @ph_max INT,
 @m_tot_pf_min INT,
 @m_tot_pf_max INT,

 @gFreq_min INT,
 @gFreq_max INT,

 @colt_pressure_min INT,
 @colt_pressure_max INT,

 @m_hwt_min INT,
 @m_hwt_max INT,

 @m_dg_rpm_min INT,
 @m_dg_rpm_max INT,

 @earth_curr_min INT,
 @earth_curr_max INT,

 @m_batt_volt_min INT,
 @m_batt_volt_max INT,

 @m_batt_lost_min INT,
 @m_batt_lost_max INT,
 @ls_val_min INT,
 @ls_val_max INT;

SELECT  @gu_min=alert_min_val
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 269;

SELECT  @gu_max=alert_max_val
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 270;
						
SELECT  @m_avg_curr_min=alert_min_val, @m_avg_curr_max=alert_max_val
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 271;
						
SELECT  @m_tot_pf_min=alert_min_val, @m_tot_pf_max=alert_max_val
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 272;

SELECT  @gFreq_min=alert_min_val
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 273;

SELECT  @gFreq_max=alert_max_val
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 274;

SELECT  @colt_pressure_min=alert_min_val, @colt_pressure_max=alert_max_val
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 276;

SELECT  @m_hwt_min=alert_min_val, @m_hwt_max=alert_max_val
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 277;

SELECT  @m_dg_rpm_min=alert_min_val, @m_dg_rpm_max=alert_max_val
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 278;


SELECT  @earth_curr_min=alert_min_val, @earth_curr_max=alert_max_val
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 280;

SELECT  @m_batt_volt_min=alert_min_val, @m_batt_volt_max=alert_max_val
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 282;

SELECT  @m_batt_lost_min=alert_min_val, @m_batt_lost_max=alert_max_val
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 283;


SELECT  @ls_val_min=alert_min_val, @ls_val_max=alert_max_val
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 284;


   WITH RankedData AS (
    SELECT
        [guA],
        [guB],
        [guC],
        [ph_A_curr],
        [ph_B_curr],
        [ph_c_curr],
		[gFreq],
		[m_dg_rpm],
		[colt_pressure],
        [m_hwt],
		[earth_curr],
        [m_batt_volt],
        [ls_val],
        m_tot_pf,
        site_code,
        CASE
            WHEN [guA] < @gu_min OR [guB] < @gu_min OR [guC] < @gu_min THEN 1
            WHEN [guA] > @gu_max OR [guB] > @gu_max OR [guC] > @gu_max THEN 2
            WHEN ([guA] >= @gu_min AND [guA] <= @gu_max) OR ([guB] >= @gu_min AND [guB] <= @gu_max) OR ([guC] >= @gu_min AND [guC] <= @gu_max) THEN 0
        END AS gu_status,
        CASE
            WHEN [ph_A_curr] < @m_avg_curr_max OR [ph_B_curr] < @m_avg_curr_max OR [ph_c_curr] < @m_avg_curr_max THEN 0
            WHEN [ph_A_curr] > @m_avg_curr_max OR [ph_B_curr] > @m_avg_curr_max OR [ph_c_curr] > @m_avg_curr_max THEN 1
        END AS m_avg_curr_status,
        CASE
            WHEN m_tot_pf > @m_tot_pf_max THEN 0
            WHEN m_tot_pf < @m_tot_pf_max THEN 1
        END AS m_tot_pf_status,
		CASE
                WHEN [gFreq] < @gFreq_min THEN 1
                WHEN [gFreq] > @gFreq_max THEN 2
                WHEN [gFreq] >= @gFreq_min AND [gFreq] <= @gFreq_max THEN 0
        END AS gFreq_status,
		CASE
                WHEN [colt_pressure] > @colt_pressure_max THEN 0
                WHEN [colt_pressure] < @colt_pressure_max THEN 1
              
        END AS colt_pressure_status,

			CASE
                WHEN [m_hwt] < @m_hwt_max THEN 0
                WHEN [m_hwt] > @m_hwt_max THEN 1
              
        END AS m_hwt_status,

		
		CASE
                WHEN [m_dg_rpm] < @m_dg_rpm_max THEN 0
                WHEN [m_dg_rpm] > @m_dg_rpm_max THEN 1
              
        END AS m_dg_rpm_status,

	    CASE
                WHEN [earth_curr] < @earth_curr_max THEN 0
                WHEN [earth_curr] > @earth_curr_max THEN 1
              
        END AS earth_curr_status,

		 CASE
                WHEN [m_batt_volt] > @m_batt_volt_max THEN 0
                WHEN [m_batt_volt] < @m_batt_volt_max THEN 1
               
        END AS m_batt_volt_status,
		 CASE
                 WHEN [m_batt_volt] != @m_batt_lost_max THEN 0
                 WHEN [m_batt_volt] = @m_batt_lost_max THEN 1
               
        END AS m_batt_lost_status,
		 CASE
                WHEN [ls_val] < @ls_val_min THEN 0
                WHEN [ls_val] > @ls_val_min THEN 1
              
        END AS ls_val_status,

        ROW_NUMBER() OVER (PARTITION BY site_code ORDER BY received_on DESC) AS RowNum
    FROM
        [ems_advance].[trans].[meter_data_dg]
    WHERE
        received_on >= DATEADD(MINUTE, -10, GETDATE())
)
SELECT
        [guA],
        [guB],
        [guC],
        [ph_A_curr],
        [ph_B_curr],
        [ph_c_curr],
		[gFreq],
		[m_dg_rpm],
		[colt_pressure],
        [m_hwt],
		[earth_curr],
        [m_batt_volt],
        [ls_val],
        [m_tot_pf],

		gu_status,
		m_avg_curr_status,
		m_tot_pf_status,
		gFreq_status,
		colt_pressure_status,
		m_hwt_status,
		m_dg_rpm_status,
		earth_curr_status,
		m_batt_volt_status,
		m_batt_lost_status,
		ls_val_status,

        site_code
FROM
    RankedData
WHERE
    RowNum = 1;

END
