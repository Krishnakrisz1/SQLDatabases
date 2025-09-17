
-- exec  [mas].[usp_select_Sitedetails] 16

CREATE PROCEDURE  [mas].[usp_select_Sitedetails]
(
@siteid int = 0
)
AS
BEGIN
select
msi.site_name as sitename,msi.site_short_name as siteshortname,zi.zone_name as zonename,ci.cluster_name as clustername,ri.region_name as regionname,
sm.site_mode as sitemode,msi.ref_gateway_type,ISNULL(msi.ref_cabin_count, 0) AS ref_cabin_count, ISNULL(msi.site_location,'') as site_location, ISNUlL(msi.site_lat,'') as site_lat,ISNULL(msi.site_long,'') as site_long

	 from [mas].[site_info] as msi with(nolock)
	
    inner JOIN [mas].[region_info] ri with(nolock) ON ri.region_id  = msi.ref_region  
	inner JOIN [mas].[zone_info] zi with(nolock) ON  zi.zone_id = msi.ref_zone
	inner JOIN  [mas].[cluster_info] ci with(nolock) ON  ci.cluster_id = msi.ref_cluster
	
	 inner JOIN [mas].[site_mode] sm with(nolock) ON  sm.site_mode_id  = msi.ref_site_mode
	 WHERE msi.site_id=@siteid

end;


--select * from [mas].[region_info]
--select * from [mas].[zone_info] 
--select * from [mas].[site_info] 


--1
