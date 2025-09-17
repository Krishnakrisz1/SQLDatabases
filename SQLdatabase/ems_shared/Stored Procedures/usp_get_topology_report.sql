-- Exec [mas].[usp_get_topology_report] 12,1
 
--- select * from  mas.site_device_mapping where site_id=31
 
CREATE  PROCEDURE [mas].[usp_get_topology_report]        
(        
 --Declare      
 @site_id int = 0,   
 @user_id int = 0   
)        
AS          
BEGIN      
declare  @ref_gateway int = 0;        
Select  @ref_gateway=ref_gateway from [ems_shared].[mas].[site_info] where site_id=@site_id;    
    
DECLARE @tblTmpSiteDtls VARCHAR(50),@Installed_date Datetime,@received_on Datetime;    
 Select @tblTmpSiteDtls ='tbltmpsitedtls' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))         
    
 DROP TABLE IF EXISTS #@tblTmpSiteDtls;    
 DROP TABLE IF EXISTS #@tblTmpSiteconfigDtls;    


select * into #site_device_mapping
from [mas].[site_device_mapping] where site_id = @site_id

select * into #security_device_mapping
from [mas].[security_device_mapping] where site_id = @site_id



select msi.site_name, msi.site_lat,msi.site_long,
CONCAT(ui.user_first_name, ' ', ui.user_last_name) AS site_incharge,rgi.region_name,msi.site_location,
zi.zone_name,ci.cluster_name,ctzi.country_time_zone_name,st.site_type,gt.gateway_type,sm.site_mode
,  CONVERT(varchar, ui.last_login_datetime, 105) + ' ' + 
    CONVERT(varchar, ui.last_login_datetime, 108) as last_user_login,msdm.received_on_utc, CONVERT(varchar, msdm.received_on, 105) + ' ' + 
    CONVERT(varchar, msdm.received_on, 108) AS last_data_received,msdm.received_on,
[mas].[fn_UtcToStdDatetime](msdm.received_on_utc,msi.country_utc_offset) as stddatetime,
[mas].[fn_UtcToStdDatetime](GETUTCDATE(),msi.country_utc_offset) as countrydatetime,
sdpt.data_frequency, CONVERT(varchar, sdpt.installed_date, 105) + ' ' + 
    CONVERT(varchar, sdpt.installed_date, 108) as installed_date , CONVERT(varchar, sdpt.last_check_at_utc, 105) + ' ' + 
    CONVERT(varchar,sdpt.last_check_at_utc, 108) as modified_date,
0 As [site_health_status_id], 0 as site_active_status_id,0 as diff_minutes,'' as site_status 
into #@tblTmpSiteconfigDtls
from ems_shared.mas.site_info msi
left join [mas].[region_info] as rgi with(nolock) on rgi.region_id = msi.ref_region
left join [mas].[zone_info] as zi with(nolock) on zi.zone_id = msi.ref_zone
left join [mas].[cluster_info] as ci with(nolock) on ci.cluster_id = msi.ref_cluster
left join [mas].[country_time_zone_info] as ctzi with(nolock) on ctzi.country_time_zone_id = msi.country_time_zone_id
left join [mas].[site_type] as st with(nolock) on st.site_type_id = msi.ref_site_type
left join #site_device_mapping as msdm with(nolock)  on msdm.site_id = msi.site_id and msdm.site_device_id = 6
left join [mas].[gateway_type] as gt with(nolock) on gt.gateway_type_id = msi.ref_gateway_type
left join [mas].[site_mode] as sm with(nolock) on sm.site_mode_id = msi.ref_site_mode
left outer join mas.user_info as ui with(nolock) on ui.s_no = msi.site_incharge
left outer join mas.group_site_map_info as gsmi with(nolock) on gsmi.ref_user = ui.s_no and gsmi.ref_site = @site_id
Left join #security_device_mapping as sdpt with(nolock) on sdpt.site_id = msi.site_id 
where msi.site_id = @site_id


    

Select msdt.site_device_id,msdt.site_device_name, sdpt.data_frequency,

Isnull(msdt.ref_module_id,0) as ref_module_id,msdm.received_on,msdm.received_on_utc,msdm.is_available,    
[mas].[fn_UtcToStdDatetime](msdm.received_on_utc,msi.country_utc_offset) as stddatetime,
[mas].[fn_UtcToStdDatetime](GETUTCDATE(),msi.country_utc_offset) as countrydatetime,
0 As [site_health_status_id], 0 as site_active_status_id, convert(varchar(64),'') as site_active_status,    
0 as diff_minutes,0 as alertcount ,0 as online_duration

Into #@tblTmpSiteDtls     
from [mas].[site_device_type] as msdt with(nolock)    
left join #site_device_mapping as msdm with(nolock) 
left join [mas].[site_info] as msi with(nolock) on msdm.site_id = msi.site_id    
on msdt.site_device_id = msdm.site_device_id and msdm.site_id = @site_id  
Left join #security_device_mapping as sdpt with(nolock) on sdpt.site_id = msi.site_id 
 Where msdt.is_deleted = 0 and msdm.is_available=1 ;



DECLARE @controller_id INT
DECLARE @battery_type_id INT
DECLARE @controller_id_b INT
DECLARE @battery_type_id_b INT

SELECT
    @controller_id = controller_id,
    @battery_type_id = battery_type_id
FROM [ems_shared].[mas].[site_cabin_battery_info]
WHERE site_id = @site_id AND is_deleted = 0 AND cabin_id = 1



-- Calculate diff in minutes
UPDATE tmp 
SET diff_minutes = DATEDIFF(MINUTE, tmp.stddatetime, tmp.countrydatetime)
FROM #@tblTmpSiteconfigDtls tmp WITH(NOLOCK)
WHERE tmp.received_on_utc IS NOT NULL;

-- Set health status based on matching thresholds
UPDATE tmp
SET site_health_status_id = (
    SELECT TOP 1 site_device_health_id
    FROM [mas].[site_device_health_status] sds
    WHERE (sds.site_down_minuts_min <= tmp.diff_minutes)
      AND (sds.site_down_minuts_max >= tmp.diff_minutes OR sds.site_down_minuts_max IS NULL OR sds.site_down_minuts_max = 0)
)
FROM #@tblTmpSiteconfigDtls tmp WITH(NOLOCK)
WHERE received_on_utc IS NOT NULL;

-- Mark as Down (4) if no recent data or matched health status is Down
UPDATE tmp
SET 
    site_health_status_id = 4,
    site_active_status_id = CASE WHEN site_health_status_id = 4 THEN 1 ELSE 0 END -- 4 = Down, 1 = Inactive
FROM #@tblTmpSiteconfigDtls tmp
WHERE received_on_utc IS NULL OR site_health_status_id = 4;

ALTER TABLE #@tblTmpSiteconfigDtls 
ALTER COLUMN site_status VARCHAR(10); -- Use sufficient length (e.g., 10)

UPDATE #@tblTmpSiteconfigDtls
SET site_status = CASE 
                    WHEN site_health_status_id = 4 THEN 'Down' 
                    WHEN site_health_status_id = 3 THEN 'Poor' 
                    WHEN site_health_status_id = 2 THEN 'Moderate' 
                    WHEN site_health_status_id = 1 THEN 'Good' 
                    ELSE '' 
                 END;

 Update tmp set tmp.diff_minutes = DateDiff(day,tmp.stddatetime,tmp.countrydatetime)    
 from #@tblTmpSiteDtls as tmp with(nolock)    
 Where tmp.received_on_utc Is Not Null; 
 
 Update tmp set tmp.online_duration = DATEDIFF(DAY, COALESCE(received_on, '1900-01-01'), GETDATE()) 
 from #@tblTmpSiteDtls as tmp with(nolock)    
 Where tmp.received_on_utc Is Not Null;
 


   
 Update tmp Set tmp.site_health_status_id = (
  Select top 1 matched_site_device_health_id from (SELECT         
  CASE     
   WHEN site_down_minuts_min <= tmp.diff_minutes AND (site_down_minuts_max >= tmp.diff_minutes OR ISNUll(site_down_minuts_max,0) = 0) THEN site_device_health_id    
        ELSE Null END AS matched_site_device_health_id    
  FROM [mas].[site_device_health_status]) as Final Where matched_site_device_health_id IS NOT NULL)    
 from #@tblTmpSiteDtls as tmp with(nolock)    
 Where received_on_utc Is Not Null;    
    
    Update tmp set site_active_status_id = Case when  DateDiff(MINUTE,tmp.stddatetime,tmp.countrydatetime) <= tmp.data_frequency  Then 0 else 1 end -- 4 = Down , 1 = Inactive Status    
 -- [site_health_status_id] = 4,     
 from #@tblTmpSiteDtls as tmp with(nolock)    
    
    
 Update tmp set site_active_status_id = 1 -- 2 = Not Available Status     
 from #@tblTmpSiteDtls as tmp with(nolock)    
 Where received_on Is Null;    

   
    
 Update tmp set site_active_status = case when site_active_status_id = 0 then 'Connected' when site_active_status_id = 1 then 'Not Connected'       
 Else 'Not Available' end     
 from #@tblTmpSiteDtls as tmp with(nolock);    
    
 update tmp set alertcount =      
      (Select Isnull(count(*),0) from ems_advance.trans.instant_data_alert as trnalrt    
     where tmp.ref_module_id = trnalrt.ref_module_id and trnalrt.site_id = @site_id     
  and trnalrt.is_resolved = 0)    
   from #@tblTmpSiteDtls as tmp with(nolock)          
      Where tmp.received_on_utc Is Not Null;     
     
	  Select * from #@tblTmpSiteconfigDtls 
 Select * from #@tblTmpSiteDtls Order by received_on desc    

      
 Drop Table #@tblTmpSiteDtls;      
      
end        