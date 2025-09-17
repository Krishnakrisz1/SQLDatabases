-- Exec [exi_trans].[usp_get_rectifier_load_info] 1,1
Create Procedure [exi_trans].[usp_get_rectifier_load_info]
(
	@controller_id int = 0,
	@user_id int = 0
)
As
Begin

Declare @s_no int =0;

	Select top 1 @s_no = s_no from [exi_trans].[exi_load_info] as tldi with(nolock)
	Where tldi.ref_controller_id = @controller_id
	Order by tldi.received_on desc;

	Select top 1 
	tldi.tot_load_path_count,
    tldi.tot_load_curr,
    tldi.load_lvd_count,
    tldi.critic_load_curr,
    tldi.non_critic_load_curr,
    tldi.tot_dc_power_output,
    tldi.received_on	
	from [exi_trans].[exi_load_info] as tldi with(nolock)
	Where tldi.ref_controller_id = @controller_id
	Order by tldi.received_on desc 

	Select 
	 tldey.load_idx, mlds.load_status, tldey.load_volt, 
	 tldey.load_curr, tldey.load_operator, tldey.load_kwh
	from [exi_trans].[exi_load_entry_info] as tldey with(nolock)
	join [exi_mas].[load_status] as mlds with(nolock) on tldey.load_status = mlds.load_status_id
	Where tldey.load_sno = @s_no


End
