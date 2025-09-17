-- Exec [mas].[usp_getusermasterdata] 116,1,0,0  
CREATE Procedure [mas].[USP_GetUserMasterData]  
( 
--declare
  @user_id int =0,  
  @mode_id int  = 0,  
  @region_id int = 0,  
  @zone_id int = 0  
)  
As  
Begin   
          
 If(@mode_id = 1)  --// Get Region Data  
 Begin  
   --select * from mas.region_info as ri with(nolock)  
   --Where ri.is_deleted = 0;  
   SELECT * FROM mas.region_info as ri with(nolock)  
   WHERE ri.is_deleted = 0 and region_id IN (
        SELECT ref_region FROM [ems_shared].[mas].[site_info]
        WHERE site_id IN (
            SELECT ref_site FROM [ems_shared].[mas].[group_site_map_info]
            WHERE ref_user = @user_id AND is_deleted = 0));
 End  
  
 If(@mode_id = 2) --// Get Zone Data  
 Begin  
   --select * from  mas.zone_info  as zi with(nolock)  
   --Where zi.is_deleted = 0  
   --and (isnull(@region_id,0) = 0 or zi.ref_region = @region_id);  

   SELECT * FROM mas.zone_info as zi with(nolock)  
   WHERE zi.is_deleted = 0 and zone_id IN (
        SELECT ref_zone FROM [ems_shared].[mas].[site_info] si
        WHERE site_id IN (
            SELECT ref_site FROM [ems_shared].[mas].[group_site_map_info]
            WHERE ref_user = @user_id AND is_deleted = 0) and (isnull(@region_id,0) = 0 or si.ref_region = @region_id));
 End  
  
 If(@mode_id = 3) --// Get Cluster Data  
 Begin  
   --select * from  mas.cluster_info as ci with(nolock)  
   --Where ci.is_deleted = 0  
   --and (isnull(@region_id,0) = 0 or ci.ref_region = @region_id)
   --and (isnull(@zone_id,0)=0 or ci.ref_zone = @zone_id);

   SELECT * FROM mas.cluster_info as ci with(nolock)  
   WHERE ci.is_deleted = 0 and cluster_id IN (
        SELECT ref_cluster FROM [ems_shared].[mas].[site_info] si
        WHERE site_id IN (
            SELECT ref_site FROM [ems_shared].[mas].[group_site_map_info]
            WHERE ref_user = @user_id AND is_deleted = 0) and (isnull(@region_id,0) = 0 or si.ref_region = @region_id) and (isnull(@zone_id,0)=0 or si.ref_zone = @zone_id));
 End    
End

