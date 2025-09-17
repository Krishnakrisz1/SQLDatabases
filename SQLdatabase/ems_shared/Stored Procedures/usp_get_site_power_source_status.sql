CREATE PROCEDURE [mas].[usp_get_site_power_source_status]
(
@siteid int = 0,
@sitename varchar(64),
@name varchar(64),
@latitude varchar(64),
@longitude varchar(64),
@dateofdeployment varchar (64),
@EBdate varchar(64),
@DGdate varchar(64),
@DCdate varchar(64),
@EBRunStatus varchar(64),
@DCRunstatus varchar(64)
)
AS
BEGIN
select
msi.site_id as siteid,msi.site_short_name as sitecode,msi.site_name as sitename,msi.site_lat as latitude,
msi.site_long as longitude,msi.created_date as DateOfDeployment,piu.received_on as EBdate,
dg.received_on as DGdate,dc.received_on as DCdate,dg.m_fuel_ltrs as FuelAvailable,
dg.m_batt_volt as DgBatteryVoltage,dc.m_i1 as BBCurrentConsumption,eb.received_on as EBRunTime,
dg.received_on as DGRunTime,dc.received_on DCRunTime,
/*
 CASE WHEN (piu.m_rv > 0 OR piu.m_yv > 0 OR piu.m_bv > 0) AND (DATEDIFF(GETDATE(), piu.received_on) +150) > 0 THEN 'Running' ELSE '' END AS EBRunStatus,
 CASE WHEN ( dc.m_v1 > 0 AND dc.m_ws_1 = 1 ) AND (DATEDIFF(now(), dc.received_on)+150) > 0 THEN 'Running' ELSE '' END AS DCRunStatus,
 CASE WHEN (dg.m_rv > 0 OR dg.m_yv > 0 OR dg.m_bv > 0) AND (DATEDIFF(now(), dg.received_on)+150) > 0 THEN 'Running' ELSE '' END AS DGRunStatus,
*/

	'Running' AS EBRunStatus,
	'Running' As DCRunStatus,
	'Running' As DGRunStatus,
	'Active' As SiteRunon,
	'0.00'   As DgForeCastRunHour,
	'0.0'    As SMPSVoltage,
	'393'       As DCForeCastRunHour,
	'Charging'  As   DCStatus,
	'Running'    As  DGForecastStatus,
  'Running'    As  DCForecastStatus


	  from [mas].[site_info] as msi with(nolock)
	 LEFT JOIN [ems_advance].[trans].[meter_data_piu] piu with(nolock) ON piu.ref_gateway  = msi.ref_gateway
	 LEFT JOIN [ems_advance].[trans].[meter_data_dg] dg with(nolock) ON  dg.ref_gateway  = msi.ref_gateway
	 LEFT JOIN [ems_advance].[trans].[meter_data_dc] dc with(nolock) ON  dc.ref_gateway  = msi.ref_gateway
	 LEFT JOIN [ems_advance].[trans].[meter_data_io] eb with(nolock) ON  eb.ref_gateway  = msi.ref_gateway

end;
  


