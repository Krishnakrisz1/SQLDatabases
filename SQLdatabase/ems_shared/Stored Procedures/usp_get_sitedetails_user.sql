--Exec [usp_get_sitedetails_user] 
CREATE PROCEDURE [dbo].[usp_get_sitedetails_user]
(
	@siteid  int = 0,
	@regionid int = 0,
	@zoneid   int = 0,
	@clusterid int = 0,
	@locationid int = 0,
	@userid int = 0,
	@roleid int = 0
)
AS
BEGIN

Declare @indoor int=0,@outdoor int=0,@others int=0,@ac_counts int=0,@bbcounts int=0,@dgcounts int=0;


select 
@indoor = count(ISNULL(msi.ref_site_mode,0))  
from [mas].[site_info] as msi with(nolock)  WHERE msi.is_deleted=1 and msi.ref_site_mode = 1;

select
@outdoor = count(ISNULL(msi.ref_site_mode,0))  
from [mas].[site_info] as msi with(nolock)  WHERE msi.is_deleted=1 and msi.ref_site_mode = 2;

select
@others = count(ISNULL(msi.ref_site_mode,0))  
from [mas].[site_info] as msi with(nolock)  WHERE msi.is_deleted=1 and msi.ref_site_mode not in (1,2);

---ac count--
select 
@ac_counts = count(ISNULL(msi.ref_site_mode,0))  
from [mas].[site_info] as msi with(nolock)  
inner join mas.site_asset_info as msai with(nolock) on msi.site_id = msai.ref_site 
WHERE msi.is_deleted=1 and  msai.is_deleted=1 and msai.ref_asset_type = 1 ;


----DG----
select
@dgcounts = count(ISNULL(msi.ref_site_mode,0))  
from [mas].[site_info] as msi with(nolock)  
inner join mas.site_asset_info as msai with(nolock) on msi.site_id = msai.ref_site 
WHERE msi.is_deleted=1 and  msai.is_deleted=1 and msai.ref_asset_type = 2 ;


---BB----
select
@bbcounts = count(ISNULL(msi.ref_site_mode,0))  
from [mas].[site_info] as msi with(nolock)  
inner join mas.site_asset_info as msai with(nolock) on msi.site_id = msai.ref_site 
WHERE msi.is_deleted=1 and  msai.is_deleted=1 and msai.ref_asset_type = 3 ;


select 
@indoor as primarysites,@outdoor as secondarysites,@others as othersites,
@ac_counts as ac_counts,@dgcounts as dgcounts,@bbcounts as bbcounts

end;









