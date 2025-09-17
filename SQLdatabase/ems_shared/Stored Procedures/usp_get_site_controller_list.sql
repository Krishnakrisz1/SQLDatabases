-- Exec [mas].[usp_get_site_controller_list] 8
CREATE procedure [mas].[usp_get_site_controller_list]
(
	@site_id int = 0,
	@user_id int = 0
)
As
Begin

   Select  
    msc.controller_id,
    msc.controller_code,
    msc.controller_name,
    msc.controller_type
   from exi_mas.site_controller_info as msc with(nolock) 
   Where msc.is_deleted = 0 and msc.ref_site = @site_id
   
End
