-- Exec [exi_trans].[usp_get_dc_power_system_info] 58,12
CREATE Procedure [exi_trans].[usp_get_dc_power_system_info]
(
	@controller_id int = 0,
	@user_id int = 0
)
As
Begin

   SELECT TOP 1
    msys.system_status,
    tdcps.sys_voltage,
    tdcps.sys_current,
    tdcps.battery_current_shunt_val,
    tdcps.load_current_shunt_val,
    tdcps.eb_capacity,
    tdcps.dg_capacity,
    tdcps.dc_efficiency,
    tdcps.received_on
FROM exi_trans.exi_dc_power_system AS tdcps WITH (NOLOCK)
INNER JOIN exi_mas.system_status AS msys WITH (NOLOCK)
    ON COALESCE(TRY_CAST(tdcps.sys_status AS INT), 1) = msys.system_status_id
WHERE tdcps.ref_controller_id = @controller_id
ORDER BY tdcps.received_on DESC;


End
