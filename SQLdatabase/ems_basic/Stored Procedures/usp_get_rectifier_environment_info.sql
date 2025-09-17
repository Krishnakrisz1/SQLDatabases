-- Exec [exi_trans].[usp_get_rectifier_environment_info]
Create Procedure [exi_trans].[usp_get_rectifier_environment_info]
(
	@controller_id int = 0,
	@user_id int = 0
)
As
Begin

	Select top 1
	tevi.rack_temp1, tevi.rack_temp2, tevi.active_fan_count, tevi.received_on	
	from exi_trans.exi_environment_info as tevi with(nolock) 
	Where tevi.ref_controller_id = @controller_id
	Order by tevi.received_on desc;

End
