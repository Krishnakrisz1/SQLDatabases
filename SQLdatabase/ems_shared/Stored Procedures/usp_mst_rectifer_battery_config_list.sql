-- exec [mas].[usp_mst_rectifer_battery_config_list] 151
CREATE PROCEDURE [mas].[usp_mst_rectifer_battery_config_list]
(
 @site_id int = 0
)
AS
BEGIN

SELECT 
    site_code,cabin_id,cabin_type, battery_type_id,battery_type,battery_brand,battery_model,is_deleted
FROM 
    [mas].[site_cabin_battery_info] 
WHERE  site_id = @site_id;


	select controller_code,controller_name,cabin_type,rectifier_brand,rectifier_product_name,is_deleted from
	[exi_mas].[site_controller_info] where ref_site = @site_id 
END