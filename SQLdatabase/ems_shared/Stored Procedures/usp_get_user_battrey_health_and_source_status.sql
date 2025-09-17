-- Exec [mas].[usp_get_user_battrey_health_and_source_status]  0,0,0,0,18  
  
CREATE Procedure [mas].[usp_get_user_battrey_health_and_source_status]    
(    
--Declare    
 @region_id int = 0,          
 @zone_id   int = 0,          
 @cluster_id int = 0,           
 @site_id  int = 0,          
 @user_id int = 0   
)    
As    
Begin    
        
    DECLARE @tblTmpSiteHealth VARCHAR(50), @tblTmpSiteHealthCount  VARCHAR(50),@tblTmpSiteHealthAll varchar(50)    
 Select @tblTmpSiteHealth='tblTmpSiteHealth' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))     
 Select @tblTmpSiteHealthCount='tblTmpSite'+CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))     
 Select @tblTmpSiteHealthAll='tblTmpSite'+CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))     
     
     
 DROP TABLE IF EXISTS #@tblTmpSiteHealth;    
 DROP TABLE IF EXISTS #@tblTmpSiteHealthAll;    
 DROP TABLE IF EXISTS #@tblTmpSiteHealthCount;    
    
Select msi.*    
INTO #@tblTmpSiteHealth    
 from [mas].[site_info] as msi with(nolock)        
  Inner join [mas].[group_site_map_info] as msg on msi.site_id = msg.ref_site            
  Where msg.ref_user = @user_id   and msi.is_deleted=0     
  AND (ISNULL(@region_id,0) = 0 OR msi.ref_region =@region_id)          
  AND (ISNULL(@zone_id,0) = 0 OR msi.ref_zone = @zone_id)          
  AND (ISNULL(@cluster_id,0) = 0 OR msi.ref_cluster = @cluster_id)    
        
select      
msi.site_id as siteid,msi.site_short_name as sitecode,msi.site_name as sitename,  
msdm.received_on, msdm.received_on_utc, 0 as diff_minutes,  
[mas].[fn_UtcToStdDatetime](msdm.received_on_utc,msi.country_utc_offset) as stddatetime,  
[mas].[fn_UtcToStdDatetime](GETUTCDATE(),msi.country_utc_offset) as countrydatetime,  
0 As [site_health_status_id], 0 as site_active_status_id,msdm.site_power_device_id  
  

  Into #@tblTmpSiteHealthAll    
    
  From #@tblTmpSiteHealth as msi with(nolock)          
  Left outer join [mas].[site_device_mapping] as msdm with(nolock) ON msdm.site_id  = msi.site_id   
  where msdm.site_device_id = 10 and  msdm.is_available=1-- its standard parameter for site last received on date and device  
    

  
  Update tmp set tmp.diff_minutes = DateDiff(MINUTE,tmp.stddatetime,tmp.countrydatetime)  
  from #@tblTmpSiteHealthAll as tmp with(nolock)  
  Where tmp.received_on_utc Is Not Null;  
  
  --Select * from [mas].[site_device_health_status]    
    
 Update tmp Set tmp.site_health_status_id = (  
  Select top 1 matched_site_device_health_id from (SELECT       
  CASE   
   WHEN site_down_minuts_min <= tmp.diff_minutes AND (site_down_minuts_max >= tmp.diff_minutes OR ISNULL(site_down_minuts_max,0) = 0) THEN site_device_health_id  
        ELSE NULL  END AS matched_site_device_health_id  
  FROM [mas].[site_device_health_status]) as Final Where matched_site_device_health_id IS NOT NULL)  
  from #@tblTmpSiteHealthAll as tmp with(nolock)  
  Where received_on_utc Is Not Null;  
  
   --[mas].[site_device_health_status]

    Update tmp set [site_health_status_id] = 4, site_active_status_id = Case when site_health_status_id = 4 Then 1 else 1 end -- 4 = Down , 1 = Inactive Status  
  from #@tblTmpSiteHealthAll as tmp with(nolock)  
  Where tmp.received_on_utc Is Null Or site_health_status_id = 4;  
  
  --Select * from #@tblTmpSiteHealthAll   
    
  Select * , 'battteryhealthstatus' As tablename from ( ---- tablename refered in c# don't change it    
  
  Select 'Good' as sitestatus, Count(siteid) as sitecount, 1 as row_no  from #@tblTmpSiteHealthAll Where site_active_status_id = 0  
  And [site_health_status_id] = 1  
  
  Union All  
    
  Select 'Moderate' as sitestatus, Count(siteid) as sitecount, 3 as row_no  from #@tblTmpSiteHealthAll Where site_active_status_id = 0  
  And [site_health_status_id] = 2  
  
  Union All    
  
  Select 'Poor' as sitestatus, Count(siteid) as sitecount, 4 as row_no  from #@tblTmpSiteHealthAll Where site_active_status_id = 0  
  And [site_health_status_id] = 3  
  
  Union All    
  
  Select 'Down' as sitestatus, Count(siteid) as sitecount, 2 as row_no  from #@tblTmpSiteHealthAll Where site_active_status_id = 1  
  And [site_health_status_id] = 4  
   ) As FinalResult    
  
   

  --select * from #@tblTmpSiteHealthAll;
  Drop Table #@tblTmpSiteHealth;    
  Drop Table #@tblTmpSiteHealthAll;    
    
End 



   
  --select * From mas.site_info as msi with(nolock)          
  --Left outer join [mas].[site_device_mapping] as msdm with(nolock) ON msdm.site_id  = msi.site_id  
  --where msdm.site_device_id = 7 and  msdm.is_available=1 


 --select * from  [mas].[site_device_mapping] where site_device_id=7 and  is_available=1