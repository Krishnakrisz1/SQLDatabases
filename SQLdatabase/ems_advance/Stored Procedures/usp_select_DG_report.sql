-- exec [trans].[usp_select_DG_report] 56,'2023-01-01','2023-11-28'
CREATE PROCEDURE [trans].[usp_select_DG_report]
(
@site_id varchar(10),
@fdate  date = '',
@tdate  date = ''
)
AS
BEGIN
	select site_id,site_code,ph_A_curr,m_tot_watt, ls_val,fuel_consume,m_fuel_per, m_dg_run_hr,
	CONCAT(CONVERT(VARCHAR(30), received_on, 103),' ', CONVERT(VARCHAR(30), received_on, 108)) as received_on1 ,received_on
	--received_on as received_on1
	from [ems_advance].[trans].[meter_data_dg] where site_id = @site_id AND  CAST(received_on as Date) between CAST(@fdate as DATE) AND CAST(@tdate as DATE)

	Order by received_on desc

END

--select * from [ems_advance].[trans].[meter_data_dg] order by received_on desc

