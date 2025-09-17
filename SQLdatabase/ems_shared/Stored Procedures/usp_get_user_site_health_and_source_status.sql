
--- exec [mas].[usp_get_user_site_health_and_source_status] 0,0,0,0,116

CREATE Procedure [mas].[usp_get_user_site_health_and_source_status]    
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
       BEGIN TRY
		BEGIN TRANSACTION 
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
  Where msg.ref_user = @user_id   and msi.is_deleted=0   and msg.is_deleted = 0  
  AND (ISNULL(@region_id,0) = 0 OR msi.ref_region =@region_id)          
  AND (ISNULL(@zone_id,0) = 0 OR msi.ref_zone = @zone_id)          
  AND (ISNULL(@cluster_id,0) = 0 OR msi.ref_cluster = @cluster_id)    
        
select      
msi.site_id as siteid,msi.site_short_name as sitecode,msi.site_name as sitename,  
msdm.received_on, msdm.received_on_utc, 0 as diff_minutes,  
[mas].[fn_UtcToStdDatetime](msdm.received_on_utc,msi.country_utc_offset) as stddatetime,  
[mas].[fn_UtcToStdDatetime](GETUTCDATE(),msi.country_utc_offset) as countrydatetime,  
0 As [site_health_status_id], 0 as site_active_status_id,msdm.site_power_device_id  
  
  
/*piu.received_on as EBdate,        
dg.received_on as DGdate,dc.received_on as DCdate,dg.m_fuel_ltrs as FuelAvailable,        
dg.m_batt_volt as DgBatteryVoltage,dc.m_i1 as BBCurrentConsumption,eb.received_on as EBRunTime,        
dg.received_on as DGRunTime,dc.received_on DCRunTime      
       
 CASE WHEN (piu.m_rv > 0 OR piu.m_yv > 0 OR piu.m_bv > 0) AND (DATEDIFF(DAY,piu.received_on,GetDate()) +150) > 0 THEN 'Running' ELSE '' END AS EBRunStatus,        
 CASE WHEN ( dc.m_v1 > 0 AND dc.m_ws_1 = 1 ) AND (DATEDIFF(DAY, dc.received_on,GETDATE())+150) > 0 THEN 'Running' ELSE '' END AS DCRunStatus,        
 CASE WHEN (dg.m_rv > 0 OR dg.m_yv > 0 OR dg.m_bv > 0) AND (DATEDIFF(DAY, dg.received_on, GetDate())+150) > 0 THEN 'Running' ELSE '' END AS DGRunStatus,            
       
    CASE        
   WHEN (((piu.m_rv > 0 OR piu.m_yv > 0 OR piu.m_bv > 0)    
   AND (piu.m_r_ct_rev > 0 OR piu.m_y_ct_rev > 0 OR piu.m_b_ct_rev > 0))AND     
   (DateDiff(MINUTE,piu.received_on,GetDate())+150) < 60)    
   THEN 'EB'    
   WHEN (((dc.m_v1 > 0 OR dc.m_v2 > 0) AND (dc.m_i1 > 0 OR dc.m_i2 > 0 )     
   AND (dc.m_w1 = 1 OR dc.m_w2 = 1) )     
   AND (DateDiff(MINUTE,dc.received_on,GetDate())+150) < 60)    
   THEN 'DC'     
   ELSE (CASE WHEN (((dg.m_rv > 0 OR dg.m_yv > 0 OR dg.m_bv > 0) -- Need to check IsDGAvailable = 1 AND    
   AND (dg.m_avg_ph1_watt > 0 OR dg.m_avg_ph2_watt > 0 OR dg.m_avg_ph3_watt > 0)) AND     
   (DateDiff(MINUTE,dg.received_on,GetDate())+150) < 60 )     
   THEN 'DG'    
   WHEN (DateDiff(MINUTE,dc.received_on,GetDate())+150) <= 30    
   THEN 'NA'    
   ELSE 'InActive' END) END AS SiteRunOn,    
     
  CASE     
 WHEN (DateDiff(MINUTE,piu.received_on,Getdate())+150) < 300  THEN 'Active'  WHEN  DateDiff(MINUTE,dc.received_on,Getdate()) < 300 THEN 'Active'                       
 WHEN  (DateDiff(MINUTE,dg.received_on,Getdate())+150) < 300 THEN 'Active'    
 ELSE 'InActive'    
 END AS SiteStatus    
 */     
  
  Into #@tblTmpSiteHealthAll    
    
  From #@tblTmpSiteHealth as msi with(nolock)          
  Left outer join [mas].[site_device_mapping] as msdm with(nolock) ON msdm.site_id  = msi.site_id   and msdm.is_deleted = 0
  and msdm.site_device_id = 6 -- its standard parameter for site last received on date and device  
    
   --  Select * from #@tblTmpSiteHealth
 /* LEFT JOIN [ems_advance].[trans].[meter_data_piu] piu with(nolock) ON piu.ref_gateway  = msi.ref_gateway        
  LEFT JOIN [ems_advance].[trans].[meter_data_dg] dg with(nolock) ON  dg.ref_gateway  = msi.ref_gateway        
  LEFT JOIN [ems_advance].[trans].[meter_data_dc] dc with(nolock) ON  dc.ref_gateway  = msi.ref_gateway        
  LEFT JOIN [ems_advance].[trans].[meter_data_io] eb with(nolock) ON  eb.ref_gateway  = msi.ref_gateway */  
    
  -- Select * from [mas].[site_device_mapping]  
  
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
    
  Select * , 'sitehealthstatus' As tablename from ( ---- tablename refered in c# don't change it    
  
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
  
   Select *,'sitepowersource' As tablename  from (  ---- tablename refered in c# don't change it    
    
  Select 'Grid' as sitestatus,  COUNT(siteid) as sitecount, 1 as row_no   from #@tblTmpSiteHealthAll Where site_power_device_id = 1 --'Grid'   
  and site_active_status_id = 0  
  Union All                       
  Select 'Genset' as sitestatus, COUNT(siteid) as sitecount, 2 as row_no  from #@tblTmpSiteHealthAll Where site_power_device_id = 4 -- 'DG'   
  and site_active_status_id = 0  
  Union ALL                       
  Select 'Battery' as sitestatus, COUNT(siteid) as sitecount, 3 as row_no from #@tblTmpSiteHealthAll Where site_power_device_id = 7--3 -- 'DC'  'Rectifier'  
  and site_active_status_id = 0  
  Union ALL                       
  Select 'Solar' as sitestatus, COUNT(siteid) as sitecount, 4 as row_no   from #@tblTmpSiteHealthAll Where site_power_device_id = 5 --IN ('DC','DG')    
  and site_active_status_id = 0  
  ) FinalResult   
  
 /*     
Select siteid,sitecode,sitename,latitude,longitude,SiteRunOn,SiteStatus,EBDate,DGDate,DCDate Into #@tblTmpSiteHealthCount    
From #@tblTmpSiteHealthAll Group By siteid,sitecode,sitename,latitude,longitude,SiteRunOn,SiteStatus,EBDate,DGDate,DCDate    
    
  ---====== Site Health Status Start -===========        
      
 Select * , 'sitehealthstatus' As tablename from ( ---- tablename refered in c# don't change it    
     
  Select 'Good' as sitestatus, Count(siteid) as sitecount, 1 as row_no  from #@tblTmpSiteHealthCount Where SiteStatus ='Active'    
  AND ((DateDiff(MINUTE,EBDate,Getdate()) <= 30 OR  DateDiff(MINUTE,DGDate,Getdate()) <= 30)    
     OR (DateDiff(MINUTE,DGDate,Getdate()) <= 30  OR DateDiff(MINUTE,DCDate,Getdate()) <= 30)    
     OR ((DateDiff(MINUTE,EBDate,Getdate()) <= 30 OR  DateDiff(MINUTE,DCDate,Getdate()) <= 30)))      
    
  Union All    
    
  Select 'Moderate' as sitestatus, Count(siteid) as sitecount, 3 as row_no  from #@tblTmpSiteHealthCount Where SiteStatus ='Active'    
  AND (    
    ((DateDiff(MINUTE,EBDate,GetDate())>30 AND DateDiff(MINUTE,EBDate,GetDate()) <= 120)    
          OR (DateDiff(MINUTE,DGDate,GetDate()) >30  AND DateDiff(MINUTE,DGDate,GetDate()) <= 120))    
          OR ( (DateDiff(MINUTE,DGDate,GetDate()) >30  OR DateDiff(MINUTE,DGDate,GetDate()) <= 120)     
          AND (DateDiff(MINUTE,DCDate,GetDate()) >30 AND DateDiff(MINUTE,DCDate,GetDate()) <= 120))    
          OR ((DateDiff(MINUTE,EBDate,GetDate())>30 AND DateDiff(MINUTE,EBDate,GetDate()) <= 120)    
    AND (DateDiff(MINUTE,DCDate,GetDate()) >30 AND DateDiff(MINUTE,DCDate,GetDate()) <= 120))    
        
  )      
     
 Union All    
      
 Select 'Poor' as sitestatus, Count(siteid) as sitecount, 4 as row_no  from #@tblTmpSiteHealthCount Where SiteStatus ='Active'    
  AND ((DateDiff(MINUTE,EBDate,GetDate()) > 120 AND  DateDiff(MINUTE,DGDate,GetDate()) >120) OR    
 (DateDiff(MINUTE,DGDate,GetDate()) >120 AND DateDiff(MINUTE,DCDate,GetDate()) >120) OR    
 (DateDiff(MINUTE,EBDate,GetDate()) > 120 AND DateDiff(MINUTE,DCDate,GetDate()) >120 ))    
    
 Union All    
      
  Select 'Down' as sitestatus, Count(siteid) as sitecount, 2 as row_no  from #@tblTmpSiteHealthCount Where SiteStatus ='InActive'    
    
  ) As FinalResult    
  --Group By siteid    
    
  ---====== Site Health Status  End -============        
    
  ---====== Site Power Source  Start -===========      
    
  Select *,'sitepowersource' As tablename  from (  ---- tablename refered in c# don't change it    
    
  Select 'Grid' as sitestatus,  COUNT(siteid) as sitecount, 1 as row_no from #@tblTmpSiteHealthCount Where SiteRunOn = 'EB'    
  Union All    
  Select 'Genset' as sitestatus, COUNT(siteid) as sitecount, 2 as row_no from #@tblTmpSiteHealthCount Where SiteRunOn = 'DG'    
  Union ALL    
  Select 'Battery' as sitestatus, COUNT(siteid) as sitecount, 3 as row_no from #@tblTmpSiteHealthCount Where SiteRunOn = 'DC'    
  Union ALL    
  Select 'Solar' as sitestatus, COUNT(siteid) as sitecount, 4 as row_no from #@tblTmpSiteHealthCount Where SiteRunOn IN ('DC','DG')    
  ) FinalResult    
    
  ---====== Site Power Source  End -============       
  */  
  
  Drop Table #@tblTmpSiteHealth;    
  Drop Table #@tblTmpSiteHealthAll;    
    --select *from #@tblTmpSiteHealthAll;
	COMMIT TRANSACTION
		END TRY
     BEGIN CATCH
        IF (XACT_STATE() <> 0)
            BEGIN
                ROLLBACK TRANSACTION
            END
		declare @MsgId int, @Msg varchar(255);
        SET @MsgId= -1 --ERROR_NUMBER()
		SET @Msg=ERROR_MESSAGE()	
   SELECT @MsgId [MsgId],@Msg [Msg]
     END CATCH
End 