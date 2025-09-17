-- Exec [exi_trans].[usp_get_rectifier_Controller_info] 187,1
CREATE Procedure [exi_trans].[usp_get_rectifier_Controller_info]
(
   @controller_id int = 0,
   @user_id int = 0
)
As
Begin
     
	 Select controller_id,controller_code,controller_name,controller_type,'controller_info' as tablename 
	 From [ems_shared].[exi_mas].[site_controller_info] as msci with(nolock) Where controller_id = @controller_id;

	 Select top 1 ct.ref_gateway,ct.ref_gateway_code,ct.ref_controller_id,ct.controller_code, 
	 ct.sys_model, ct.sys_code, ct.sys_sw_version, ct.sys_base_version,
	 ct.sys_boot_version, ct.sys_config_version, ct.received_on, 'system_info' as tablename
	 from [exi_trans].[exi_sys_info] as ct with(nolock)
	 Where ref_controller_id = @controller_id
	 Order by ct.s_no desc

End
