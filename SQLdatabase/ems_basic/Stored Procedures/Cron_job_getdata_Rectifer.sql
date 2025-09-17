-- Exec [exi_trans].[Cron_job_getdata_Rectifer]
CREATE PROCEDURE [exi_trans].[Cron_job_getdata_Rectifer]
AS
BEGIN
	Declare @TMPRESULT varchar(255);
	DROP TABLE IF EXISTS #TMPRESULT;
	WITH 
	-- Latest timestamps
	LatestRectifier AS (
		SELECT controller_code, MAX(received_on) AS MaxReceivedOn
		FROM  [exi_trans].[exi_rectifier_info] WITH(NOLOCK)
		WHERE received_on >= DATEADD(MINUTE, -10, GETDATE())
		GROUP BY controller_code
	),
	LatestDCSystem AS (
		SELECT controller_code, MAX(received_on) AS MaxReceivedOn
		FROM  [exi_trans].[exi_dc_power_system] WITH(NOLOCK)
		WHERE received_on >= DATEADD(MINUTE, -10, GETDATE())
		GROUP BY controller_code
	),
	LatestLoadInfo AS (
		SELECT controller_code, MAX(received_on) AS MaxReceivedOn
		FROM  [exi_trans].[exi_load_info] WITH(NOLOCK)
		WHERE received_on >= DATEADD(MINUTE, -10, GETDATE())
		GROUP BY controller_code
	),
	LatestPSInputInfo AS (
		SELECT controller_code, MAX(received_on) AS MaxReceivedOn
		FROM  [exi_trans].[exi_ps_input_info] WITH(NOLOCK)
		WHERE received_on >= DATEADD(MINUTE, -10, GETDATE())
		GROUP BY controller_code
	),
	-- Thresholds
	AlertThresholds AS (
		SELECT 
			MAX(CASE WHEN alert_id = 4 THEN CAST(alert_set_val AS FLOAT) END) AS rectifier_fail,
			MAX(CASE WHEN alert_id = 3 THEN CAST(alert_set_val AS FLOAT) END) AS under_voltage,
			MAX(CASE WHEN alert_id = 2 THEN CAST(alert_set_val AS FLOAT) END) AS high_voltage,
			MAX(CASE WHEN alert_id = 12 THEN CAST(alert_set_val AS FLOAT) END) AS incoming_voltage_low_set,
			MAX(CASE WHEN alert_id = 12 THEN CAST(alert_clear_val AS FLOAT) END) AS incoming_voltage_low_clear,
			MAX(CASE WHEN alert_id = 13 THEN CAST(alert_set_val AS FLOAT) END) AS incoming_voltage_high_set,
			MAX(CASE WHEN alert_id = 13 THEN CAST(alert_clear_val AS FLOAT) END) AS incoming_voltage_high_clear,
			MAX(CASE WHEN alert_id = 14 THEN CAST(alert_set_val AS FLOAT) END) AS phase_fail_set,
			MAX(CASE WHEN alert_id = 15 THEN CAST(alert_set_val AS FLOAT) END) AS main_fail_set,
			MAX(CASE WHEN alert_id = 16 THEN CAST(alert_set_val AS FLOAT) END) AS imbalance_set
		FROM ems_shared.mas.alert_info
		WHERE alert_id IN (2, 3, 4, 12, 13, 14, 15, 16)
	),
	-- Rectifier logic
	AllRectifierData AS (
		SELECT
			rei.rec_index,
			rei.rec_output_volt,
			rei.rec_output_current,
			CASE
				WHEN TRY_CAST(rei.rec_output_volt AS FLOAT) = at.rectifier_fail THEN 3
				WHEN TRY_CAST(rei.rec_output_volt AS FLOAT) < at.under_voltage THEN 2
				WHEN TRY_CAST(rei.rec_output_volt AS FLOAT) > at.high_voltage THEN 1
				ELSE 0
			END AS rec_output_status,
			MAX(TRY_CAST(rei.rec_output_current AS FLOAT)) OVER (PARTITION BY ri.controller_code) AS high_output_current,
			MIN(TRY_CAST(rei.rec_output_current AS FLOAT)) OVER (PARTITION BY ri.controller_code) AS low_output_current,
			 CASE 
				WHEN MIN(TRY_CAST(rei.rec_output_current AS FLOAT)) OVER (PARTITION BY ri.controller_code)
					 < MAX(TRY_CAST(rei.rec_output_current AS FLOAT)) OVER (PARTITION BY ri.controller_code) 
					   * ISNULL(at.imbalance_set, 0.5) -- Use the configured threshold
				THEN 1
				ELSE 0
			END AS imbalance_status,
			ri.installed_rec_count,
			ri.active_rectifier,
			ri.received_on,
			ri.controller_code,
			ri.site_code
		FROM  [exi_trans].[exi_rectifier_info] ri WITH(NOLOCK)
		INNER JOIN  [exi_trans].[exi_rectifier_entry_info] rei WITH(NOLOCK)
			ON ri.s_no = rei.rec_sno
		INNER JOIN LatestRectifier lr 
			ON ri.controller_code = lr.controller_code AND ri.received_on = lr.MaxReceivedOn
		CROSS JOIN AlertThresholds at
	),
	-- Priority per controller
	Prioritized AS (
		SELECT * ,
			ROW_NUMBER() OVER (
				PARTITION BY controller_code
				ORDER BY 
					CASE WHEN rec_output_status IN (0, 1, 2) THEN 0 ELSE 1 END,
					rec_index
			) AS rn
		FROM AllRectifierData
	),
	AllRectifierDataWithPhase AS (
		SELECT *,
			CASE 
				WHEN ROW_NUMBER() OVER (PARTITION BY controller_code ORDER BY rec_index) % 3 = 1 THEN 'phase1'
				WHEN ROW_NUMBER() OVER (PARTITION BY controller_code ORDER BY rec_index) % 3 = 2 THEN 'phase2'
				ELSE 'phase3'
			END AS assigned_phase
		FROM AllRectifierData
	),

	PhaseWiseCurrentSummary AS (
		SELECT 
			controller_code,
			assigned_phase,
			COUNT(*) AS rect_count,
			SUM(TRY_CAST(rec_output_current AS FLOAT)) AS total_phase_current,
			COUNT(*) * 16.0 AS max_allowed_current,
			CASE 
				WHEN SUM(TRY_CAST(rec_output_current AS FLOAT)) > COUNT(*) * 16.0 THEN 1
				ELSE 0
			END AS overload_flag
		FROM AllRectifierDataWithPhase
		GROUP BY controller_code, assigned_phase
	),

	PhaseWiseCurrentPivot AS (
		SELECT
			controller_code,
			MAX(CASE WHEN assigned_phase = 'phase1' THEN overload_flag END) AS phase1_overload,
			MAX(CASE WHEN assigned_phase = 'phase2' THEN overload_flag END) AS phase2_overload,
			MAX(CASE WHEN assigned_phase = 'phase3' THEN overload_flag END) AS phase3_overload
		FROM PhaseWiseCurrentSummary
		GROUP BY controller_code
	),

	OverallPhaseLoadCheck AS (
		SELECT 
			controller_code,
			SUM(TRY_CAST(total_phase_current AS FLOAT)) AS total_current_all_phases,
			SUM(rect_count * 16.0) AS total_max_current,
			CASE 
				WHEN SUM(TRY_CAST(total_phase_current AS FLOAT)) > SUM(rect_count * 16.0) THEN 1
				ELSE 0
			END AS overall_overload
		FROM PhaseWiseCurrentSummary
		GROUP BY controller_code
	),
	 ImbalanceData AS (
		SELECT
			controller_code,
			MAX(TRY_CAST(rec_output_current AS FLOAT)) AS high_output_current,
			MIN(TRY_CAST(rec_output_current AS FLOAT)) AS low_output_current,
			CASE 
				WHEN MIN(TRY_CAST(rec_output_current AS FLOAT)) 
					 < MAX(TRY_CAST(rec_output_current AS FLOAT)) * ISNULL(at.imbalance_set, 0.5)
				THEN 1 ELSE 0
			END AS imbalance_status
		FROM AllRectifierData ard
		CROSS JOIN AlertThresholds at
		GROUP BY controller_code, at.imbalance_set
	),


	-- DC system
	LatestDCData AS (
		SELECT dps.controller_code, sys_voltage, sys_current
		FROM  [exi_trans].[exi_dc_power_system] dps WITH(NOLOCK)
		INNER JOIN LatestDCSystem ldps 
			ON dps.controller_code = ldps.controller_code AND dps.received_on = ldps.MaxReceivedOn
	),
	-- Load
	LatestLoadData AS (
		SELECT li.controller_code, tot_load_curr
		FROM  [exi_trans].[exi_load_info] li WITH(NOLOCK)
		INNER JOIN LatestLoadInfo lli 
			ON li.controller_code = lli.controller_code AND li.received_on = lli.MaxReceivedOn
	),
	-- PS Input
	LatestPSInputData AS (
		SELECT 
			ps.controller_code,
			ps.phase1_volt, ps.phase2_volt, ps.phase3_volt,
			ps.phase1_curr, ps.phase2_curr, ps.phase3_curr,
			CASE 
				WHEN (ps.phase1_volt >= at.incoming_voltage_low_set AND ps.phase1_volt < at.incoming_voltage_low_clear)
				  OR (ps.phase2_volt >= at.incoming_voltage_low_set AND ps.phase2_volt < at.incoming_voltage_low_clear)
				  OR (ps.phase3_volt >= at.incoming_voltage_low_set AND ps.phase3_volt < at.incoming_voltage_low_clear)
				THEN 1 ELSE 0 
			END AS incoming_voltage_low_alarm,
			CASE 
				WHEN (ps.phase1_volt >= at.incoming_voltage_high_clear AND ps.phase1_volt < at.incoming_voltage_high_set)
				  OR (ps.phase2_volt >= at.incoming_voltage_high_clear AND ps.phase2_volt < at.incoming_voltage_high_set)
				  OR (ps.phase3_volt >= at.incoming_voltage_high_clear AND ps.phase3_volt < at.incoming_voltage_high_set)
				THEN 1 ELSE 0 
			END AS incoming_voltage_high_alarm,
			CASE 
				WHEN ps.phase1_volt < at.phase_fail_set OR ps.phase2_volt < at.phase_fail_set OR ps.phase3_volt < at.phase_fail_set 
				THEN 1 ELSE 0 
			END AS phase_fail_alarm,
			CASE 
				WHEN ps.phase1_volt < at.main_fail_set AND ps.phase2_volt < at.main_fail_set AND ps.phase3_volt < at.main_fail_set 
				THEN 1 ELSE 0 
			END AS main_fail_alarm
		FROM  [exi_trans].[exi_ps_input_info] ps WITH(NOLOCK)
		INNER JOIN LatestPSInputInfo lps 
			ON ps.controller_code = lps.controller_code AND ps.received_on = lps.MaxReceivedOn
		CROSS JOIN AlertThresholds at
	)

	SELECT 
		p.rec_output_volt,
		p.rec_output_current,
		p.installed_rec_count AS rec_count,
		p.active_rectifier AS active_rec_count,
		d.sys_voltage AS dc_output_voltage,
		d.sys_current AS dc_output_current,
		l.tot_load_curr AS load_current,
		ps.phase1_volt,
		ps.phase2_volt,
		ps.phase3_volt,
		ps.phase1_curr,
		ps.phase2_curr,
		ps.phase3_curr,
		i.high_output_current,
		i.low_output_current,
		p.rec_output_status,

		-- Derived Calculations
		--CAST(ROUND((CAST(d.sys_voltage AS FLOAT) * CAST(d.sys_current AS FLOAT)) / 1000.0, 2) AS FLOAT) AS actual_output_power,
		--CAST((CAST(p.installed_rec_count AS FLOAT) - 1) * 3.0 AS FLOAT) AS rec_count_capacity,
		--ROUND(CAST(((CAST(p.installed_rec_count AS FLOAT) - 1) * 3.0 * 1000) / 54.0 AS FLOAT), 1) AS output_current_threshold,

		CASE 
			WHEN (TRY_CAST(d.sys_voltage AS FLOAT) * TRY_CAST(d.sys_current AS FLOAT)) / 1000.0 > ((TRY_CAST(p.installed_rec_count AS FLOAT) - 1) * 3.0)
			THEN 1 ELSE 0 
		END AS high_power_status,

		CASE 
			WHEN TRY_CAST(d.sys_current AS FLOAT) > ROUND(TRY_CAST(((TRY_CAST(p.installed_rec_count AS FLOAT) - 1) * 3.0 * 1000) / 54.0 AS FLOAT), 1)
			THEN 1 ELSE 0 
		END AS high_current_status,

		CASE 
			WHEN TRY_CAST(l.tot_load_curr AS FLOAT) > ROUND(TRY_CAST(((TRY_CAST(p.installed_rec_count AS FLOAT) - 1) * 3.0 * 1000) / 54.0 AS FLOAT), 1)
			THEN 1 ELSE 0 
		END AS high_load_status,

		CASE 
			WHEN p.active_rectifier = 0 THEN 2
			WHEN p.active_rectifier < p.installed_rec_count THEN 1
			ELSE 0 
		END AS rectifier_comm_status,
		ps.incoming_voltage_low_alarm,
		ps.incoming_voltage_high_alarm,
		ps.phase_fail_alarm,
		ps.main_fail_alarm,
		pwcp.phase1_overload,
		pwcp.phase2_overload,
		pwcp.phase3_overload,
		CASE WHEN (pwcp.phase1_overload = 1 OR pwcp.phase2_overload = 1 OR pwcp.phase3_overload = 1) THEN 1
		ELSE 0 
		END AS incoming_current_high_alarm,	
		opc.overall_overload,
		i.imbalance_status,
		p.received_on,
		p.controller_code,
		p.site_code

		INTO #TMPRESULT
	FROM Prioritized p
	LEFT JOIN LatestDCData d ON p.controller_code = d.controller_code
	LEFT JOIN LatestLoadData l ON p.controller_code = l.controller_code
	LEFT JOIN LatestPSInputData ps ON p.controller_code = ps.controller_code
	LEFT JOIN PhaseWiseCurrentPivot pwcp ON p.controller_code = pwcp.controller_code
	LEFT JOIN OverallPhaseLoadCheck opc ON p.controller_code = opc.controller_code
	LEFT JOIN ImbalanceData i ON p.controller_code = i.controller_code
	WHERE p.rn = 1;

	SELECT 
		rec_output_status,					--- 0 - Normal, 1 - High Voltage, 2 - Under Voltage, 3 - Rectifier Fail
		high_power_status,					--- 0 - Normal, 1 - High Power
		high_current_status,				--- 0 - Normal, 1 - High Current
		high_load_status,					--- 0 - Normal, 1 - High Load
		rectifier_comm_status,				--- 0 - Normal, 1 - Rectifier lost/ Communcation fail, 2 - All Rectifier fail
		incoming_voltage_low_alarm,			--- 0 - Normal, 1 - Incoming Voltage Low
		incoming_voltage_high_alarm,		--- 0 - Normal, 1 - Incoming Voltage High
		phase_fail_alarm,					--- 0 - Normal, 1 - Phase Fail
		main_fail_alarm,					--- 0 - Normal, 1 - Main Fail
		incoming_current_high_alarm,		--- 0 - Normal, 1 - Incoming Current High 
		overall_overload,					--- 0 - Normal, 1 - Incoming Current High 
		imbalance_status,					--- 0 - Normal, 1 - Current Load Sharing Imbalance
		received_on,
		controller_code,
		site_code
	FROM #TMPRESULT;
END