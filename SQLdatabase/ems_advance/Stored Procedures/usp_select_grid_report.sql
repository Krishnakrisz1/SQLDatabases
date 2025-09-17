-- EXEC [ems_advance].[trans].[usp_select_grid_report] 8,'2020-01-01','2025-08-08'
CREATE PROCEDURE [trans].[usp_select_grid_report]
(
@site_id varchar(10),
@start_date  date = '',
@end_date  date = ''
)
AS
BEGIN
	select site_id, site_code, m_ri, m_yi, m_bi, m_rv, m_yv, m_bv, m_ry_v, m_yb_v, m_br_v, m_tot_kw, m_ri + m_yi + m_bi as m_ryb_i, m_eb_kwh,
	CONCAT(CONVERT(VARCHAR(30), logged_on, 103),' ', CONVERT(VARCHAR(30), logged_on, 108)) as logged_on,received_on
	from [ems_advance].[trans].[meter_data_piu] WITH(NOLOCK)
	where site_id = @site_id AND  
	      CAST(logged_on as Date) between CAST(@start_date as DATE) AND
		  CAST(@end_date as DATE) and modbus_timer in (21,43) and Eb_Dg_running_status = 1
	Order by received_on
END