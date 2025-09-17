-- Exec [mas].[usp_get_site_rectifier_controller_list] 15,1
CREATE procedure [mas].[usp_get_site_rectifier_controller_list]
(
	@site_id int = 0,
	@user_id int = 0
)
As
Begin

   Select      
    --for hiding second controller temporarily
    msc.controller_id,
    msc.controller_code,
    msc.controller_name,
	msc.rectifier_brand,
	msc.rectifier_product_name,
    msc.controller_type,
	msc.cabin_type
   from exi_mas.site_controller_info as msc with(nolock) 
   Where msc.is_deleted = 0 and msc.ref_site = @site_id
   
End
