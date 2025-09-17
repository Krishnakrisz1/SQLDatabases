-- Exec [exi_trans].[usp_get_rectifier_battary_info] 1,1
CREATE Procedure [exi_trans].[usp_get_rectifier_battary_info]
(
	@controller_id int = 0,
	@user_id int = 0
)
As
Begin

	Declare @s_no int =0;

	Select top 1 @s_no = s_no from exi_trans.exi_battery_info as tbti with(nolock)
	Where tbti.ref_controller_id = @controller_id
	Order by tbti.received_on desc 


	Select top 1
	tbti.batt_count,
	mbty.battery_type,
	mbts.battery_status,
	tbti.vrla_batt_capacity,
	tbti.total_batt_current,
	tbti.batt_temp,
	tbti.vrla_float_volt,
	tbti.vrla_chg_volt,
	tbti.received_on	
	from exi_trans.exi_battery_info as tbti with(nolock)
	join exi_mas.battery_type as mbty with(nolock) on  mbty.battery_type_id =  TRY_CAST(tbti.batt_type as int ) 
	join exi_mas.battery_status as mbts with(nolock) on mbts.battery_status_id  = TRY_CAST(tbti.batt_status as int)  
	Where tbti.ref_controller_id = @controller_id
	Order by tbti.received_on desc


	Select 
	tbtey.batt_index, tbtey.batt_volt, tbtey.batt_curr, tbtey.batt_soc 
	from [exi_trans].[exi_battery_entry_info] as tbtey with(nolock)
	Where tbtey.ref_batt_sno = @s_no 

End
