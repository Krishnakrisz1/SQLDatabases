-- EXEC [ems_advance].[trans].[usp_select_genset_report] 12,'2023-01-01','2025-07-09'
CREATE PROCEDURE [trans].[usp_select_genset_report]
(
    @site_id VARCHAR(10),
    @start_date DATE,
    @end_date DATE
)
AS
BEGIN
    SET NOCOUNT ON;
	SELECT 
		mdp.site_id,
		mdp.site_code,
		mdp.m_dg_run_hr AS dg_runhrs,
		mdp.m_tot_kw as output_power,
		mdp. m_ri + m_yi + m_bi as output_current,
		--mdp.m_fuel,
		--si.fuel_tank_capacity,
		--sfti.height,	
		--mdp.m_dg_kwh,
		fuel_level = CAST(mdp.m_fuel * (si.fuel_tank_capacity / NULLIF(sfti.height, 0)) AS DECIMAL(18, 1)),
		--carbon_emission =  CAST((CAST(mdp.m_dg_kwh AS DECIMAL(18,1)) / 1000) * 0.78 AS DECIMAL(18,2)),
		CONCAT(CONVERT(VARCHAR(30), mdp.logged_on, 103),' ', CONVERT(VARCHAR(30), mdp.logged_on, 108)) as received_on,
		mdp.received_on AS received_on1
	FROM [ems_advance].[trans].[meter_data_piu] mdp WITH(NOLOCK)
	LEFT JOIN 
    [ems_shared].[mas].[site_info] si WITH(NOLOCK) ON si.site_id = mdp.site_id
	LEFT JOIN 
    [ems_shared].[mas].[site_fuel_tank_measurement_info] sfti WITH(NOLOCK) ON sfti.ref_site_id = mdp.site_id

	WHERE mdp.site_id = @site_id  
	AND (((mdp.slave_ID in (21,43) AND mdp.Eb_Dg_running_status = 2) OR (mdp.modbus_timer in (21,43) AND mdp.Eb_Dg_running_status = 2)) OR (mdp.slave_ID in (20,42) OR mdp.modbus_timer in (20,42))) 
	AND CAST(mdp.received_on as Date) between CAST(@start_date AS DATE) AND CAST(@end_date AS date)
	ORDER BY mdp.received_on DESC

END