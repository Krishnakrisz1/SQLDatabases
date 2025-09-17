
-- Exec [mas].[usp_get_site_battery_type] 16
CREATE Procedure [mas].[usp_get_site_battery_type]      
(  
    @site_id int = 0,
	@user_id int = 0
)
As      
Begin 
	 SELECT battery_type_id,battery_type,battery_brand,battery_model,cabin_id,cabin_type,controller_id
	  FROM [mas].[site_cabin_battery_info] WITH(NOLOCK)
	  WHERE site_id = @site_id and is_deleted = 0 
	  ORDER BY cabin_type;
End