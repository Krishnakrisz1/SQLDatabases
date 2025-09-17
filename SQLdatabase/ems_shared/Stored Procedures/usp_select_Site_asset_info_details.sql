--exec [mas].[usp_select_Site_asset_info_details]6
CREATE  PROCEDURE  [mas].[usp_select_Site_asset_info_details]
(
@siteid int = 0
)

AS
BEGIN
select
sai.site_asset_name as siteassetname ,si.site_name as sitename, sai.site_asset_id as device_id



from [ems_shared].[mas].[site_info]  as si with(nolock)
	 LEFT JOIN[ems_shared].[mas].[site_asset_info] sai with(nolock)  
	 ON si.site_id=sai.ref_site WHERE sai.ref_site=@siteid
end;
