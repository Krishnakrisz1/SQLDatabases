
-- Exec [mas].[usp_bulk_user_import_master_data]

CREATE Procedure [mas].[usp_bulk_user_import_master_data]  
AS  
BEGIN  

DECLARE @tblGender TABLE (
    ID INT identity(1,1),
	GendorShortName VARCHAR(5),
    GenderName VARCHAR(50)    
);

INSERT INTO @tblGender (GendorShortName, GenderName)
VALUES ('M', 'Male'),('F', 'Female'),('O', 'Others');

Select role_id As [Role ID] ,role_name as [Role Name],role_description as [Description],'Roles' as [SheetName]
from [mas].[user_role] Where is_deleted = 0;

Select ID, GenderName As [Gender], 'Gender' as [SheetName] from @tblGender;

Select site_id as [Site ID], mri.region_name As [Region Name],mzi.zone_name as [Zone Name], mci.cluster_name as [Cluster Name],
site_short_name as [Site Code],	site_name as [Site Name], site_address as [Address],'Site_Details' as [SheetName]
from [mas].[site_info] as msi
left join mas.region_info as mri on msi.ref_region = mri.region_id
left join mas.zone_info as mzi on msi.ref_zone = mzi.zone_id
left join mas.cluster_info as mci on msi.ref_cluster = mci.cluster_id
where msi.is_deleted = 0;
END  
