
---- Exec [mas].[usp_get_user_site_access_details] 0,0,0,0,1,'',0,10    
CREATE PROCEDURE [mas].[usp_get_user_site_access_details]    
(
	--Declare 
  @region_id int = 0,      
  @zone_id   int = 0,      
  @cluster_id int = 0,             
  @site_id  int = 0,      
  @user_id int = 1, 
  @searchtext varchar(256)='',
  @pagenumber int = 0,    
  @viewrecords int = 10          
)    
AS    
BEGIN    
         
 ---====== Site Details Start ============---- 

   If(@pagenumber > 0)
       set @pagenumber = @pagenumber - 1;

   DECLARE @tblTmpSiteStatus VARCHAR(50);
   Select @tblTmpSiteStatus='tblTmpSiteStatus' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))
   
 SELECT *, MIN(row_no) OVER() AS minvalue, MAX(row_no) OVER() AS maxvalue INTO #@tblTmpSiteStatus FROM(
  Select Row_Number() Over(Order by msi.ref_site_mode, msi.is_deleted desc) as row_no, msi.*,
  COUNT(msi.site_id) OVER() AS totalcount
  from [mas].[site_info] as msi with(nolock)    
  Inner join [mas].[group_site_map_info] as msg on msi.site_id = msg.ref_site        
  Where msg.ref_user = @user_id    
  AND (ISNULL(@region_id,0) = 0 OR msi.ref_region =@region_id)      
  AND (ISNULL(@zone_id,0) = 0 OR msi.ref_zone = @zone_id)      
  AND (ISNULL(@cluster_id,0) = 0 OR msi.ref_cluster = @cluster_id)
  Order by msi.ref_site_mode, msi.is_deleted desc
  OFFSET @pagenumber * @viewrecords ROWS   
  FETCH NEXT @viewrecords ROWS ONLY
  ) As FinalResults


    
select row_no,   
msi.site_id as siteid,msi.site_short_name as sitecode,msi.site_name as sitename, msi.site_address as siteaddress,    
msi.site_lat as latitude,msi.site_long as longitude,msi.created_date as dateofdeployment,
piu.received_on as ebdate, dg.received_on as dgdate,dc.received_on as dcdate,
dg.m_fuel_ltrs as fuelavailable,dg.m_batt_volt as dgbatteryvoltage,dc.m_i1 as bbcurrentconsumption,
eb.received_on as ebruntime,dg.received_on as dgruntime,dc.received_on dcruntime,  
    
 CASE WHEN (piu.m_rv > 0 OR piu.m_yv > 0 OR piu.m_bv > 0) AND (DATEDIFF(DAY,piu.received_on,GetDate()) +150) > 0 THEN 'Running' ELSE '' END AS ebrunstatus,    
 CASE WHEN ( dc.m_v1 > 0 AND dc.m_ws_1 = 1 ) AND (DATEDIFF(DAY, dc.received_on,GETDATE())+150) > 0 THEN 'Running' ELSE '' END AS dcrunstatus,    
 CASE WHEN (dg.m_rv > 0 OR dg.m_yv > 0 OR dg.m_bv > 0) AND (DATEDIFF(DAY, dg.received_on, GetDate())+150) > 0 THEN 'Running' ELSE '' END AS dgrunstatus,        
   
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
   ELSE 'Grid' END) END AS siterunon,

    CASE 
	WHEN (DateDiff(MINUTE,piu.received_on,Getdate())+150) < 300  THEN 'Active'  WHEN  DateDiff(MINUTE,dc.received_on,Getdate()) < 300 THEN 'Active'                   
	WHEN  (DateDiff(MINUTE,dg.received_on,Getdate())+150) < 300 THEN 'Active'
	ELSE 'Inactive'
	END AS sitestatus,  

   dg.m_dg_run_hr as dgforecastrunhour,
--rtms_shared_trans.fn_Get_Dg_Forecast_runHour(info.SiteId) as 'DgForeCastRunHour',
CASE WHEN dc.m_v1 > 0 THEN dc.m_v1 ELSE dc.m_v2 END as smpsvoltage,
--dcfcrh.RunningMin as DCForeCastRunHour,
dc.m_rhr_1 as dcforecastrunhour,
CASE WHEN dc.m_ws_1 = 1 OR dc.m_ws_2 = 1 THEN 'DisCharging' ELSE 'Charging' End AS dcstatus,
piu.m_rv as piurv,piu.m_yv as piuyv,piu.m_bv as piubv,ISNUll(piu.m_ri,0) as piurcur,ISNULL(piu.m_yi,0) as piuycur,ISNULL(piu.m_bi,0) as piubcur,
dg.m_rv as dgrv,dg.m_yv as dgyv,dg.m_bv as dgbv,CAST(ISNULL((dg.m_avg_ph1_watt /(dg.m_rv * dg.m_rpf)),0) AS DECIMAL(18,2))dgrcur
,CAST(ISNULL((dg.m_avg_ph2_watt/(dg.m_yv * dg.m_ypf)),0)AS DECIMAL(18,2))dgycur
,CAST(ISNULL((dg.m_avg_ph3_watt/(dg.m_bv * dg.m_bpf)),0)AS DECIMAL(18,2))dgbcur, 
--,Img1ReceivedDate,Img1Available,Img2ReceivedDate,Img2Available,
dg.m_pressure as dgpressure,dg.m_hwt as dghwt,
msi.totalcount,msi.minvalue,msi.maxvalue into #tbltempfinaldata
      
  from #@tblTmpSiteStatus as msi with(nolock)     
  LEFT JOIN [ems_advance].[trans].[meter_data_piu] piu with(nolock) ON piu.ref_gateway  = msi.ref_gateway    
  LEFT JOIN [ems_advance].[trans].[meter_data_dg] dg with(nolock) ON  dg.ref_gateway  = msi.ref_gateway    
  LEFT JOIN [ems_advance].[trans].[meter_data_dc] dc with(nolock) ON  dc.ref_gateway  = msi.ref_gateway    
  LEFT JOIN [ems_advance].[trans].[meter_data_io] eb with(nolock) ON  eb.ref_gateway  = msi.ref_gateway 
  
    
 
 --======= Site Details End ============-----    

 Select top 3
 row_no,
siteid,
sitecode,
sitename,
siteaddress,
latitude,
longitude,
dateofdeployment,
ebdate,
dgdate,
dcdate,
fuelavailable,
dgbatteryvoltage,
bbcurrentconsumption,
ebruntime,
dgruntime,
dcruntime,
ebrunstatus,
dcrunstatus,
dgrunstatus,
siterunon,
sitestatus,
dgforecastrunhour,
smpsvoltage,
dcforecastrunhour,
dcstatus,
piurv,
piuyv,
piubv,
piurcur,
piuycur,
piubcur,
dgrv,
dgyv,
dgbv,
dgrcur,
dgycur,
dgbcur,
dgpressure,
dghwt,
totalcount,
minvalue,
maxvalue
 from #tbltempfinaldata
 order by row_no 



 Drop Table #@tblTmpSiteStatus
 Drop Table #tbltempfinaldata


 END
