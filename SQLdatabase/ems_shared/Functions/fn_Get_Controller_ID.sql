-- SELECT * from [mas].[fn_Get_Controller_ID]('IN-1019568','IN-1019568_2');
CREATE FUNCTION [mas].[fn_Get_Controller_ID](
	@site_code varchar(64),
	@controller_code varchar(64)
)
RETURNS TABLE
AS   
RETURN
(
	Select Isnull(controller_id,0) as controller_id, ISNULL(controller_code,'') as controller_code
	from [mas].[site_info] as msi with(nolock)
	Left outer join [exi_mas].site_controller_info as msci with(nolock) 
	on msi.site_id = msci.ref_site
	Where msi.is_deleted = 0 and msci.is_deleted = 0 and  lower(trim(msi.site_short_name)) = lower(trim(@site_code))
	and lower(trim(msci.controller_code)) = lower(trim(@controller_code))

);


