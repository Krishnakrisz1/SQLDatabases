-- SELECT * from [mas].[fn_Get_Gateway_ID]('IN-1019580');
CREATE FUNCTION [mas].[fn_Get_Gateway_ID](
	@site_code varchar(64)
)
RETURNS TABLE
AS   
RETURN
(
	Select ISNULL(msi.site_id,0) as site_id, Isnull(ref_gateway,0) as gateway_id, ISNULL(gateway_serial_no,'') as gateway_code,
	Isnull(msi.country_utc_offset,'+08:00') as utcoffset
	from [mas].[site_info] as msi with(nolock)
	Left outer join [mas].[gateway_info] as mgi with(nolock) 
	on msi.ref_gateway = mgi.gateway_id
	Where msi.is_deleted = 0 and lower(trim(msi.site_short_name)) = lower(trim(@site_code)) 		
);


