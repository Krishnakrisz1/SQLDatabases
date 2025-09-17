
--exec [mas].[usp_mst_site_dropdown_list] 1,1,1,1,1,1
CREATE Procedure [mas].[usp_mst_site_dropdown_list]
(    
--Declare
  @user_id int = 0,    
  @mode_id int  = 0,    
  @region_id int = 0,    
  @zone_id int = 0 ,  
  @isactive int = 0,
  @is_record_frm int = 0-- 0 = All record, 1= Add, Edit, View
)    
As
Begin 
IF @is_record_frm =1 --Edit site--
  BEGIN           
		 If(@mode_id = 1) --// Get Region Data    
		 Begin    
		   select * from mas.region_info as ri with(nolock)    
		   Where (ISNULL(@isactive,0) = 0 Or ISNULL(ri.is_deleted,0) = case When @isactive= 2 Then 1 else 0 end)

		 End    
    
		 If(@mode_id = 2) --// Get Zone Data    
		 Begin    
		   select * from  mas.zone_info  as zi with(nolock)    
		   Where zi.is_deleted = 0 and zi.ref_region = @region_id 
		   and(ISNULL(@isactive,0) = 0 Or ISNULL(zi.is_deleted,0) = case When @isactive= 2 Then 1 else 0 end)
		 End    
    
		 If(@mode_id = 3) --// Get Cluster Data    
		 Begin    
		   select * from  mas.cluster_info as ci with(nolock)    
		   Where ci.is_deleted = 0 and ci.ref_region = @region_id  
		   and ci.ref_zone = @zone_id
		   and(ISNULL(@isactive,0) = 0 Or ISNULL(ci.is_deleted,0) = case When @isactive= 2 Then 1 else 0 end)
		 End  
  End  
 IF @is_record_frm =0 
	BEGIN
		 
		If(@mode_id = 1)  --// Get Region Data  
		 Begin  
		   select * from mas.region_info as ri with(nolock)  
		   Where (ISNULL(@isactive,0) = 0 Or ISNULL(ri.is_deleted,0) = case When @isactive= 2 Then 1 else 0 end)
		 End  
  
		 If(@mode_id = 2) --// Get Zone Data  
		 Begin  
		   select * from  mas.zone_info  as zi with(nolock)  
		   Where zi.is_deleted = 0  
		   and (isnull(@region_id,0) = 0 or zi.ref_region = @region_id) and
		   (ISNULL(@isactive,0) = 0 Or ISNULL(zi.is_deleted,0) = case When @isactive= 2 Then 1 else 0 end)
		 End  
  
		 If(@mode_id = 3) --// Get Cluster Data  
		 Begin  
		   select * from  mas.cluster_info as ci with(nolock)  
		   Where ci.is_deleted = 0  
		   and (isnull(@region_id,0) = 0 or ci.ref_region = @region_id)
		   and (isnull(@zone_id,0)=0 or ci.ref_zone = @zone_id)and
		   (ISNULL(@isactive,0) = 0 Or ISNULL(ci.is_deleted,0) = case When @isactive= 2 Then 1 else 0 end)
		 End   
      
    END
End  

