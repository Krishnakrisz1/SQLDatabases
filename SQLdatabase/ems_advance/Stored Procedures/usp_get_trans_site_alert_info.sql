
-- Exec [trans].[usp_get_trans_site_alert_info] 176,0,'10',0,0,0,''  
CREATE PROCEDURE [trans].[usp_get_trans_site_alert_info]    

(    

--Declare    

@site_id  int =0 ,    

@filter_id int = 0, --//   0 = Total,1 = Resolved ,3= Unresolved    

@device_id varchar(256) = 0,    

@severity_id int = 0, --// 1 =     

@pagenumber int = 0,    

@viewrecords int = 0,  

@serchtext varchar(256)=''  

)    

As    

Begin     


DECLARE @tblTmpAlertdata VARCHAR(50), @ref_gateway int =0,@hasBoth BIT = 0;      


Select @tblTmpAlertdata='tblTmpAlertdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))    

  Select  @ref_gateway=ref_gateway from [ems_shared].[mas].[site_info] where site_id=@site_id;      


    --If(@pagenumber > 0)    

    --   set @pagenumber = @pagenumber - 1;    


IF( @site_id=0)    

BEGIN


    ---===  Get Site Based Device information Start =================    


  Select *, MIN(row_no) OVER() AS minvalue, MAX(row_no) OVER() AS maxvalue, 'sitedevicealert' as tablename FROM(    

  Select ROW_NUMBER() OVER(order by atd.alarm_id) AS row_no,    

  si.site_id,si.site_name,si.site_short_name,     

  si.site_lat,si.site_long,si.site_address,    

  ai.alert_code,    

  asi.alert_severity_id,    
  
  asi.alert_severity,  
  
  ai.ref_device,    

  ai.alert_desc,    

  atd.alarm_status as alert_status_id,    

  case when isnull(atd.alarm_status,0) = 1 then 'Closed' else 'Open' end as alert_status,     

        atd.alarm_datetime,    

  atd.is_resolved,    

  Case When Isnull(atd.is_resolved,0) = 1 then 'Resolved' else 'Not Resolved' end as resolved_status,    

 atd.received_time_resolved as resolved_on,
  sdt.site_device_name,
	CASE WHEN atd.cabin_type = 'Cabin B' THEN atd.cabin_type
	ELSE 'Cabin A'
	END  as cabin_type,	
	CONCAT( CASE WHEN atd.cabin_type = 'Cabin B' THEN atd.cabin_type
	ELSE 'Cabin A'
	END ,' - ', ai.alert_desc)  as trap_name,   

  COUNT(si.site_id) OVER() AS totalcount,atd.received_on

  -- Select *    

        from [ems_basic].[exi_trans].[exi_sys_traps_info] as atd with(nolock)    

  INNER JOIN [ems_shared].[mas].[site_info] as si with(nolock) on atd.ref_gateway=si.ref_gateway       

  --INNER JOIN [ems_shared].[mas].[functional_group] as fg with(nolock) on fg.func_group_id=atd.ref_func_group     

  INNER JOIN [ems_shared].[mas].[alert_info] as ai with(nolock) on ai.alert_id =atd.alarm_id    

  INNER JOIN [ems_shared].[mas].[alert_severity] as asi with(nolock) on ai.ref_alert_severity=asi.alert_severity_id    

 INNER JOIN [ems_shared].[mas].[site_device_type] as sdt with(nolock) on sdt.site_device_id = ai.ref_device  

  --Order by atd.alarm_id      

  --OFFSET @pagenumber * @viewrecords ROWS       

  --FETCH NEXT @viewrecords ROWS ONLY    

   ) As FinalResults    ORDER BY is_resolved, received_on desc


  --=====  Get Site Based Device information End =================          

End    


ELSE 
Begin 

DECLARE @DeviceIDTable TABLE (device_id INT);

INSERT INTO @DeviceIDTable
SELECT value FROM STRING_SPLIT(@device_id, ',');

IF (
    SELECT COUNT(*)
    FROM @DeviceIDTable
    WHERE device_id IN (3, 10)
) = 2
BEGIN
    SET @hasBoth = 1;  -- TRUE
END
ELSE
BEGIN
    SET @hasBoth = 0;  -- FALSE
END
PRINT @hasBoth
;WITH FinalResults AS (
    SELECT 
        si.site_id,
        si.site_name,
        si.site_short_name,
        ai.alert_code,
        asi.alert_severity_id,
        asi.alert_severity, 
        ai.ref_device,
        atd.alarm_desc AS alert_desc,          
        atd.alarm_id,     
        atd.alarm_status,
        atd.alarm_datetime,       
        atd.received_on,
        atd.is_resolved,
		atd.received_time_resolved,
        CASE
            WHEN atd.received_time_resolved IS NULL THEN ''
            ELSE FORMAT(atd.received_time_resolved, 'dd-MM-yyyy HH:mm:ss')
        END AS resolved_on,       
        -- sdt.site_device_name,
        CASE 
            WHEN ai.ref_device = 10 THEN scbi.battery_type
            ELSE sdt.site_device_name
        END AS site_device_name,


        CASE 
            WHEN atd.cabin_type = 'Cabin B' THEN atd.cabin_type
            ELSE 'Cabin A'
        END AS cabin_type,
        CONCAT(
            CASE 
                WHEN atd.cabin_type = 'Cabin B' THEN atd.cabin_type
                ELSE 'Cabin A'
            END, 
            ' - ', 
            atd.alarm_desc
        ) AS trap_name,
        scbi.battery_type_id as battery_type
    FROM [ems_basic].[exi_trans].[exi_sys_traps_info] AS atd WITH (NOLOCK)    
    INNER JOIN [ems_shared].[mas].[site_info] AS si WITH (NOLOCK) 
        ON atd.ref_gateway = si.ref_gateway       
    INNER JOIN [ems_shared].[mas].[alert_info] AS ai WITH (NOLOCK) 
        ON ai.alert_id = atd.alarm_id  
        AND EXISTS ( 
            SELECT 1 
            FROM STRING_SPLIT(ai.gateway_type_list, ',') s  
            WHERE TRY_CAST(s.value AS INT) = si.ref_gateway_type
        )
    INNER JOIN [ems_shared].[mas].[alert_severity] AS asi WITH (NOLOCK) 
        ON ai.ref_alert_severity = asi.alert_severity_id    
    INNER JOIN [ems_shared].[mas].[site_device_type] AS sdt WITH (NOLOCK) 
        ON sdt.site_device_id = ai.ref_device
    LEFT JOIN [ems_shared].[mas].[site_cabin_battery_info] scbi WITH (NOLOCK) 
        ON scbi.site_id = si.site_id	
        AND ai.battery_type_id = scbi.battery_type_id
        AND scbi.cabin_type = atd.cabin_type 
    WHERE 
        si.site_id = @site_id 
        AND sdt.site_device_id IN (SELECT device_id FROM @DeviceIDTable)
        AND (
            ISNULL(@serchtext , '') = '' 
            OR atd.alarm_desc LIKE '%' + @serchtext + '%'
            OR ai.alert_code LIKE '%' + @serchtext + '%'
        )  
        AND (
            -- Case 1: Type 2/4 and 1 cabin → 'Cabin A' or null
            (si.ref_gateway_type IN (2, 4) AND si.ref_cabin_count = 1 AND (atd.cabin_type = 'Cabin A' OR atd.cabin_type IS NULL) AND (scbi.is_deleted = 0 OR scbi.is_deleted IS NULL))
           
            OR (si.ref_gateway_type = 1 AND @hasBoth = 1 AND scbi.battery_type_id = 1 AND (atd.cabin_type = 'Cabin A' OR atd.cabin_type IS NULL))
             -- Case 2: Type 1 →  'Cabin A' or null
            OR (si.ref_gateway_type = 1 AND (atd.cabin_type = 'Cabin A' OR atd.cabin_type IS NULL))

            -- Case 3: Type 2/4 and >1 cabin → Allow all cabin types
            OR (si.ref_gateway_type IN (2, 4) AND (si.ref_cabin_count > 1 OR atd.cabin_type IS NULL) AND (scbi.is_deleted = 0 OR scbi.is_deleted IS NULL)) 
            
            OR (si.ref_gateway_type = 3 and @device_id <> '10' ) -- Mini site - exclude Battery

            -- Mini site - include rectifier & VRLA Battery
            OR (si.ref_gateway_type = 3 AND @hasBoth = 1 AND scbi.battery_type_id = 1  AND (atd.cabin_type = 'Cabin A' OR atd.cabin_type IS NULL))

            -- Mini site - only configured Battery
            OR (si.ref_gateway_type = 3 AND @hasBoth = 0 and @device_id = '10' AND scbi.is_deleted = 0 )
        )
),
-- Apply filters and ordering
FilteredResults AS (
    SELECT 
        *,
        CASE WHEN isnull(resolved_on, '') = '' THEN 'Not Resolved' ELSE 'Resolved' END AS resolved_status,
        ROW_NUMBER() OVER(ORDER BY received_on DESC) AS row_no,
        COUNT(*) OVER() AS totalcount
    FROM FinalResults
    WHERE CAST(received_on AS DATE) <= CAST(GETDATE() AS DATE)
      AND (ISNULL(@filter_id, 0) = 0 OR alarm_status = CASE WHEN @filter_id = 1 THEN 1 ELSE 0 END)
      AND (ISNULL(@severity_id, 0) = 0 OR alert_severity_id = @severity_id)
)
-- Main selection with conditional logic
SELECT 
    *, 
    MIN(row_no) OVER() AS minvalue, 
    MAX(row_no) OVER() AS maxvalue, 
    'sitedevicealertdetails' AS tablename
FROM FilteredResults
WHERE 
    -- If recent data exists, return it
    (EXISTS (SELECT 1 FROM FilteredResults WHERE received_on >= DATEADD(DAY, -7, GETDATE()))
        AND (received_time_resolved IS NULL OR received_on >= DATEADD(DAY, -7, GETDATE()) or received_time_resolved >=  DATEADD(DAY, -7, GETDATE())))
    OR
    -- Else fallback to top 50 resolved + unresolved
    (NOT EXISTS (SELECT 1 FROM FilteredResults WHERE received_on >= DATEADD(DAY, -7, GETDATE()))
        AND (
            (received_time_resolved IS NOT NULL AND row_no <= 50)
            OR received_time_resolved IS NULL
        ))
ORDER BY 
    resolved_on ASC, 
    received_on DESC;


  --Drop Table #tblTmpSiteTrapdata;    

End;    


END;  


