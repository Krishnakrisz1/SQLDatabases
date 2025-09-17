
--   select * from [ems_basic_dev].[exi_trans].[exi_sys_traps_info] 
-- Exec [mas].[usp_get_trans_site_alert_count] 0,0,0,0,1,0,10        
CREATE PROCEDURE [mas].[usp_get_trans_site_alert_count]    
(        
  @region_id int = 0,          
  @zone_id   int = 0,          
  @cluster_id int = 0,                 
  @site_id  int = 0,          
  @user_id int = 0,     
  @searchtext varchar(256)='',    
  @pagenumber int = 0,        
  @viewrecords int = 10              
)        
AS        
BEGIN     
    
  If(@pagenumber > 0)    
       set @pagenumber = @pagenumber - 1;    
    
---===  Get Site Device Based Information Start =================    
SELECT 
    *,
    MIN(row_no) OVER() AS minvalue,
    MAX(row_no) OVER() AS maxvalue
FROM (
    SELECT
        ROW_NUMBER() OVER(ORDER BY si.site_id) AS row_no,
        si.site_id,
        si.site_name,
        si.site_short_name,
        si.site_lat,
        si.site_long,
        si.site_address,
        si.ref_gateway_type,
        COUNT(si.site_id) AS totalalertcount,
        COUNT(CASE WHEN ISNULL(asi.alert_severity_id, 0) IN (0, 1) THEN 1 END) AS minoralertcount,
        COUNT(CASE WHEN ISNULL(asi.alert_severity_id, 0) = 2 THEN 1 END) AS majoralertcount,
        COUNT(CASE WHEN ISNULL(asi.alert_severity_id, 0) = 3 THEN 1 END) AS criticalalertcount,
        COUNT(si.site_id) OVER() AS totalcount
    FROM
        [ems_basic].[exi_trans].[exi_sys_traps_info] AS atd WITH(NOLOCK)
        LEFT JOIN [ems_basic].[exi_mas].[trap_status] AS ts WITH(NOLOCK) ON ts.trap_status_id = atd.alarm_status
        LEFT JOIN [mas].[alert_severity] AS asi WITH(NOLOCK) ON asi.alert_severity_id = atd.alarm_severity
        INNER JOIN [mas].[site_info] AS si WITH(NOLOCK) ON atd.site_id = si.site_id
        INNER JOIN [mas].[group_site_map_info] AS msg WITH(NOLOCK) ON si.site_id = msg.ref_site
        LEFT JOIN [ems_shared].[mas].[alert_info] ai  WITH (NOLOCK)  ON ai.alert_id = atd.alarm_id AND ai.is_deleted = 0
        LEFT JOIN [ems_shared].[mas].[site_device_mapping] sdm  WITH (NOLOCK)  ON sdm.site_id = si.site_id AND sdm.site_device_id = ai.ref_device
		--AND sdm.is_available = 1
        LEFT JOIN [ems_shared].[mas].[site_device_type] sdt  WITH (NOLOCK)  ON sdt.site_device_id = sdm.site_device_id
        left join [ems_shared].[mas].[site_cabin_battery_info] scbi with(nolock) on   scbi.site_id = si.site_id	
		and ai.battery_type_id = scbi.battery_type_id
		and scbi.cabin_type = atd.cabin_type 
    WHERE
        msg.ref_user = @user_id
        AND atd.alarm_status = 1 and atd.received_time_resolved is null
        AND msg.is_deleted = 0
        AND (ISNULL(@region_id, 0) = 0 OR si.ref_region = @region_id)
        AND (ISNULL(@zone_id, 0) = 0 OR si.ref_zone = @zone_id)
        AND (ISNULL(@cluster_id, 0) = 0 OR si.ref_cluster = @cluster_id)
		 AND (
        -- Case 1: Type 2/4 and 1 cabin →  'Cabin A' or null
        (si.ref_gateway_type IN (2, 4) AND si.ref_cabin_count = 1 AND (atd.cabin_type is null or atd.cabin_type = 'Cabin A')  And (scbi.is_deleted = 0 or scbi.is_deleted is null))

        -- Case 2:  Type 1/3 → 'Cabin A' or null
        OR (si.ref_gateway_type  = 1 AND (atd.cabin_type = 'Cabin A' OR atd.cabin_type IS NULL))

        -- Case 3: Type 2/4 and >1 cabin → Allow all cabin types
        OR (si.ref_gateway_type IN (2, 4) AND si.ref_cabin_count > 1 And (scbi.is_deleted = 0 or scbi.is_deleted is null))
        
         -- Case 4:  Type 3 →  'Cabin A' or null
        OR (si.ref_gateway_type  = 3  OR ((scbi.battery_type_id = 3 AND scbi.is_deleted = 0) OR (scbi.battery_type_id = 1)) )
    )
	  AND EXISTS ( SELECT 1 FROM STRING_SPLIT(ai.gateway_type_list, ',') s  WHERE TRY_CAST(s.value AS INT) = si.ref_gateway_type )
    GROUP BY
        si.site_id,
        si.site_name,
        si.site_short_name,
        si.site_lat,
        si.site_long,
        si.site_address,
        si.ref_gateway_type
) AS FinalResults
ORDER BY site_id;

End;  


