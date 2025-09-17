
-- Exec [mas].[usp_get_region_master_list] 0,0,0,0,1,null,1,10   
-- Exec [mas].[usp_get_region_master_list] 1,'',0
CREATE PROCEDURE [mas].[usp_get_region_master_list] 
(    
  @user_id int = 0,             
  @searchtext varchar(256)='',
  @active_status int = 0  -- 0 = All,  1 = Active , 2= inactive 
)    
AS    
BEGIN	

	select ri.region_id,ri.region_code,ri.region_name,zi.zone_id,zi.zone_code,zi.zone_name,
	ci.cluster_id,ci.cluster_code,cluster_name,zi.ref_region as z_ref_region,ci.ref_region as c_ref_region,
	ci.ref_zone as c_ref_zone,ri.is_deleted as r_active_status, zi.is_deleted as z_active_status, ci.is_deleted as c_active_status
	from [mas].[region_info] as ri with(nolock)
	left outer join [mas].[zone_info] as zi   with(nolock) on ri.region_id=zi.ref_region  
	left outer join [mas].[cluster_info] as ci  with(nolock) on zi.ref_region=ci.ref_region and ci.ref_zone = zi.zone_id
	where  (ISNULL(@searchtext,'') = '' 
	Or (ri.region_name  like '%' + @searchtext + '%'
	Or zi.zone_name  like '%' + @searchtext + '%'
	Or ci.cluster_name  like '%' + @searchtext + '%'
	)
	) 

	And(ISNULL(@active_status,0) = 0 Or ri.is_deleted = Case When @active_status = 1 Then 1 else 0 End)
	And(ISNULL(@active_status,0) = 0 Or zi.is_deleted = Case When @active_status = 1 Then 1 else 0 End)
	And(ISNULL(@active_status,0) = 0 Or ci.is_deleted = Case When @active_status = 1 Then 1 else 0 End)
	--And ri.is_deleted = 0
	--And zi.is_deleted = 0
	--And ci .is_deleted = 0
	--Order by ri.is_deleted asc

	

End









