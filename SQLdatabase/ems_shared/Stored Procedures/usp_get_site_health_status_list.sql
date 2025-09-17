-- Exec [mas].[usp_get_site_health_status_list]  0,0,0,0,1,0,0,'',1,10        
CREATE Procedure [mas].[usp_get_site_health_status_list]        
(         
-- Declare      
 @region_id int = 0,              
 @zone_id   int = 0,              
 @cluster_id int = 0,               
 @site_id  int = 0,              
 @user_id int = 1,        
 @is_sitestatus_id int = 0,   -- 0= All, 1 = Active, 2 = InActive        
 @site_health_status_id int = 0, -- 0 = All, 1 = Good, 2- Modurate, 3- Poor, 4 - Down         
 @searchtext varchar(256)='',        
 @pagenumber int = 0,            
 @viewrecords int = 10        
 --@flt_site_id varchar = '',        
)        
As        
Begin        
    BEGIN TRY
	 BEGIN TRANSACTION      
  If(@pagenumber > 0)        
       set @pagenumber = @pagenumber - 1;        
        
 DECLARE @tblTmpSiteHealth VARCHAR(50), @tblTmpSiteHealthCount  VARCHAR(50), @tblTmpSiteHealthAll VARCHAR(50)       
 Select @tblTmpSiteHealth='tbltmpsiteHthSts' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))         
 Select @tblTmpSiteHealthCount='tblTmpSiteFinal'+CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))         
 Select @tblTmpSiteHealthAll='tblTmpSiteAll'+CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))         
      
 DROP TABLE IF EXISTS #tblTmpSiteHealth;        
 DROP TABLE IF EXISTS #tblTmpSiteHealthAll;        
 DROP TABLE IF EXISTS #tblTmpSiteHealthCount;        
        
Select msi.*        
INTO #tblTmpSiteHealth        
 from [mas].[site_info] as msi with(nolock)            
  Inner join [mas].[group_site_map_info] as msg with (nolock) on msi.site_id = msg.ref_site                
  Where msg.ref_user = @user_id   and msi.is_deleted=0 and msg.is_deleted=0             
  AND (ISNULL(@region_id,0) = 0 OR msi.ref_region =@region_id)              
  AND (ISNULL(@zone_id,0) = 0 OR msi.ref_zone = @zone_id)              
  AND (ISNULL(@cluster_id,0) = 0 OR msi.ref_cluster = @cluster_id)        
  -- And(Isnull(@flt_site_id,'') ='' Or msi.site_id in (SELECT value FROM STRING_SPLIT(@flt_site_id, ',')))        
  And(ISNULL(@searchtext,'') = '' Or msi.site_short_name like '%' + @searchtext +'%')        
  Order by msi.ref_site_mode ;        
        
   --Select * from #tblTmpSiteHealth;        
        
select            
msi.site_id ,msi.site_short_name,msi.site_name,msi.site_address, isnull(msi.ref_site_mode,0) As ref_site_mode,msi.ref_gateway_type,        
msi.site_lat as latitude, msi.site_long as longitude,  
msdm.received_on, msdm.received_on_utc, 0 as diff_minutes,  
[mas].[fn_UtcToStdDatetime](msdm.received_on_utc,msi.country_utc_offset) as stddatetime,  
[mas].[fn_UtcToStdDatetime](GETUTCDATE(),msi.country_utc_offset) as countrydatetime,  
0 As [site_health_status_id], 0 as site_active_status_id,msdm.site_power_device_id  
  
/*msi.created_date as DateOfDeployment,piu.received_on as EBDate,            
dg.received_on as DGDate,dc.received_on as DCDate,dg.m_fuel_ltrs as FuelAvailable,            
dg.m_batt_volt as DgBatteryVoltage,dc.m_i1 as BBCurrentConsumption,eb.received_on as EBRunTime,            
dg.received_on as DGRunTime,dc.received_on DCRunTime,          
            
 CASE WHEN (piu.m_rv > 0 OR piu.m_yv > 0 OR piu.m_bv > 0) AND (DATEDIFF(DAY,piu.received_on,GetDate()) +150) > 0 THEN 'Running' ELSE '' END AS EBRunStatus,            
 CASE WHEN ( dc.m_v1 > 0 AND dc.m_ws_1 = 1 ) AND (DATEDIFF(DAY, dc.received_on,GETDATE())+150) > 0 THEN 'Running' ELSE '' END AS DCRunStatus,            
 CASE WHEN (dg.m_rv > 0 OR dg.m_yv > 0 OR dg.m_bv > 0) AND (DATEDIFF(DAY, dg.received_on, GetDate())+150) > 0 THEN 'Running' ELSE '' END AS DGRunStatus,                
           
 CASE WHEN (((piu.m_rv > 0 OR piu.m_yv > 0 OR piu.m_bv > 0)         
 AND (piu.m_r_ct_rev > 0 OR piu.m_y_ct_rev > 0 OR piu.m_b_ct_rev > 0))      
 AND     (DateDiff(MINUTE,piu.received_on,GetDate())+150) < 60)    THEN 'EB'         
 WHEN (((dc.m_v1 > 0 OR dc.m_v2 > 0) AND (dc.m_i1 > 0 OR dc.m_i2 > 0 ) AND (dc.m_w1 = 1 OR dc.m_w2 = 1) )       
 AND (DateDiff(MINUTE,dc.received_on,GetDate())+150) < 60)    THEN 'DC'        
 ELSE (CASE WHEN (((dg.m_rv > 0 OR dg.m_yv > 0 OR dg.m_bv > 0) -- Need to check IsDGAvailable = 1 AND       
 AND (dg.m_avg_ph1_watt > 0 OR dg.m_avg_ph2_watt > 0 OR dg.m_avg_ph3_watt > 0))       
 AND (DateDiff(MINUTE,dg.received_on,GetDate())+150) < 60 )     THEN 'DG'         
 WHEN (DateDiff(MINUTE,dc.received_on,GetDate())+150) <= 30    THEN 'NA'        
 ELSE 'InActive' END) END AS SiteRunOn,          
 CASE   WHEN (DateDiff(MINUTE,piu.received_on,Getdate())+150) < 300  THEN 'Active'        
 WHEN  DateDiff(MINUTE,dc.received_on,Getdate()) < 300 THEN 'Active'        
 WHEN  (DateDiff(MINUTE,dg.received_on,Getdate())+150) < 300 THEN 'Active'      
 ELSE 'InActive'  END AS SiteStatus,        
  CASE   WHEN (DateDiff(MINUTE,piu.received_on,Getdate())+150) < 300  THEN 1      
  WHEN  DateDiff(MINUTE,dc.received_on,Getdate()) < 300 THEN 1      
  WHEN  (DateDiff(MINUTE,dg.received_on,Getdate())+150) < 300 THEN 1       
  ELSE 2  END AS is_sitestatus_id         
   */    
   -- Update [trans].[meter_data_piu] Set received_on = GetDate()        
  
  Into #tblTmpSiteHealthAll      
    
  From #tblTmpSiteHealth as msi with(nolock)          
  Left outer join [mas].[site_device_mapping] as msdm with(nolock) ON msdm.site_id  = msi.site_id   
  and msdm.site_device_id = 6 and msdm.is_deleted = 0 
      --  Select * from #tblTmpSiteHealthAll; 
  /*From #@tblTmpSiteHealth as msi with(nolock)              
  LEFT JOIN [ems_advance].[trans].[meter_data_piu] piu with(nolock) ON piu.ref_gateway  = msi.ref_gateway            
  LEFT JOIN [ems_advance].[trans].[meter_data_dg] dg with(nolock) ON  dg.ref_gateway  = msi.ref_gateway            
  LEFT JOIN [ems_advance].[trans].[meter_data_dc] dc with(nolock) ON  dc.ref_gateway  = msi.ref_gateway            
  LEFT JOIN [ems_advance].[trans].[meter_data_io] eb with(nolock) ON  eb.ref_gateway  = msi.ref_gateway            
    */      
   --Select * from #tblTmpSiteHealthAll;    
  
 Update tmp set tmp.diff_minutes = DateDiff(MINUTE,tmp.stddatetime,tmp.countrydatetime)  
 from #tblTmpSiteHealthAll as tmp with(nolock)  
 Where tmp.received_on_utc Is Not Null;  
  

 Update tmp Set tmp.site_health_status_id = (  
  Select top 1 Isnull(matched_site_device_health_id,0) from (SELECT       
  CASE   
   WHEN site_down_minuts_min <= tmp.diff_minutes AND (site_down_minuts_max >= tmp.diff_minutes OR Isnull(site_down_minuts_max,0) = 0) THEN site_device_health_id  
        ELSE NULL  END AS matched_site_device_health_id  
  FROM [mas].[site_device_health_status]) as Final Where matched_site_device_health_id IS NOT NULL)  
 from #tblTmpSiteHealthAll as tmp with(nolock)  
 Where received_on_utc Is Not Null; 
 
  -- Select * from #tblTmpSiteHealthAll;
  
    Update tmp set [site_health_status_id] = 4, site_active_status_id = Case when site_health_status_id = 4 Then 1 else 1 end -- 4 = Down , 1 = Inactive Status  
 from #tblTmpSiteHealthAll as tmp with(nolock)  
 Where tmp.received_on_utc Is Null Or site_health_status_id = 4;  
   
  SELECT *, MIN(row_no) OVER() AS minvalue, MAX(row_no) OVER() AS maxvalue FROM(        
 Select Row_Number() Over(Order by site_health_status_id)  as row_no, *,        
 COUNT(ResultData.site_id) OVER() AS totalcount  from (  
  Select msdh.site_health_status,msdh.site_health_status_id,        
  site_id,site_short_name,site_name,latitude,longitude,        
  site_address,Case  When site_active_status_id = 1 and received_on is null then 'Not Connected'
  When  site_active_status_id = 1 and received_on is not null then 'InActive' else 'Active' end as SiteStatus,  
    Case When site_active_status_id = 1 and received_on is null then 3 
	   When site_active_status_id = 1 and received_on is not null then 2
	   else 1 end as is_sitestatus_id,ref_site_mode,ref_gateway_type  
  
  from #tblTmpSiteHealthAll as tmpsh with(nolock)     
  left join [mas].[site_device_health_status] as msdh with(nolock)   
  on tmpsh.site_health_status_id = msdh.site_health_status_id) As ResultData          
 Where (Isnull(@is_sitestatus_id,0) = 0 Or ResultData.is_sitestatus_id = @is_sitestatus_id)        
 And (Isnull(@site_health_status_id,0) = 0 Or ResultData.site_health_status_id = @site_health_status_id)  
 ) As FinalResults     
  Order by site_health_status_id  
    

          
  ---====== Site Health Status  End -============                       
        
  Drop Table #tblTmpSiteHealth;        
  Drop Table #tblTmpSiteHealthAll;  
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
    SELECT 
        @MsgId AS MsgId,
        @Msg AS Msg,
        CASE 
            WHEN @MsgId > 0 THEN CAST(1 AS BIT) 
            ELSE CAST(0 AS BIT) 
        END AS status,
        CASE 
            WHEN @MsgId > 0 THEN 'Success' 
            ELSE 'Failure' 
        END AS message;
     END CATCH      
End    
      