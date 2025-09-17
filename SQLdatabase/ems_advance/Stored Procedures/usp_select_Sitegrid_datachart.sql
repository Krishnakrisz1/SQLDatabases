
CREATE PROCEDURE [trans].[usp_select_Sitegrid_datachart]
(
  @siteid  int = 0  
  
)
AS
BEGIN
select

CASE WHEN module_status = 1 THEN 'Connected'	
    ELSE ''
    END AS DeviceStatus,
piu.received_on as AsOn ,piu.m_rv as RVoltage, piu.m_yv as YVoltage,piu.m_bv as BVoltage, piu.m_ry_v as RYVoltage,piu.m_yb_v as YBVoltage,piu.m_br_v as BRVoltage,piu.m_r_ct_rev as RCurrent,
piu.m_b_ct_rev as BCurrent,piu.m_y_ct_rev as YCurrent,piu.m_tower_curr as PowerConsumption,piu.m_tot_pf as Frequency,piu.m_eb_run_hr as EBRunhours,piu.m_eb_down_hr as EBDownhours,piu.module_status as 
DeviceStatusid

from ems_shared.[mas].[site_info]  as si with(nolock)
	 LEFT JOIN [ems_advance].[trans].[meter_data_piu] piu  with(nolock)  ON si.ref_gateway=piu.ref_gateway  WHERE si.site_id=@siteid
	 
end;
