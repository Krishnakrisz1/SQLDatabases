-- exec [exi_trans].[usp_select_site_wise_alarm_report] 12,'2023-01-01','2025-12-08','60','all'
CREATE PROCEDURE [exi_trans].[usp_select_site_wise_alarm_report]
(
@site_id varchar(30),
@fdate  date = '',
@tdate  date = '',
@site_alam_id VARCHAR(5) ,

--@cabin_filter varchar(10),
@device_id varchar(10)
)
AS
BEGIN

DECLARE 
    @gateway_type VARCHAR(5) ;

-- Drop the temp table if it already exists
IF OBJECT_ID('tempdb..#alerttable') IS NOT NULL
    DROP TABLE #alerttable;

-- Get the gateway type
SELECT @gateway_type = ref_gateway_type 
FROM ems_shared.mas.site_info WITH (NOLOCK)
WHERE site_id = @site_id;

SELECT *
INTO #alerttable
FROM [ems_shared].[mas].[alert_info] WITH (NOLOCK)
WHERE
    @gateway_type IN (
        SELECT value FROM STRING_SPLIT(gateway_type_list, ',')
    )
    AND (
        @site_alam_id = 'all'
        OR CAST(alert_id AS VARCHAR(20)) IN (@site_alam_id)
    );


 
	IF(@device_id = 'all')
	begin
		select esti.site_id,
        case when bt.battery_type is not null then  sdt.site_device_name +' - '+ bt.battery_type 
        else sdt.site_device_name
        end as site_device_name,sdt.site_device_id,esti.alarm_id, esti.cabin_type,
      --CASE 
      --  WHEN esti.cabin_type IS NULL AND esti.alarm_desc IS NULL THEN ''
      --  WHEN esti.cabin_type IS NULL THEN ISNULL(esti.alarm_desc, '')
      --  WHEN esti.alarm_desc IS NULL THEN ISNULL(esti.cabin_type, '')
      --  WHEN sdt.site_device_id = 10 and @gateway_type = 1 Then alarm_desc
      --   WHEN sdt.site_device_id = 10 and @gateway_type = 3 Then alarm_desc
      --  ELSE ISNULL(esti.cabin_type, '') + ' - ' + ISNULL(esti.alarm_desc, '')
      -- END AS alarm_desc,
        esti.alarm_desc,
		Case When esti.alarm_severity = 3 then 'Critical'
		When esti.alarm_severity = 2 then 'Major'
		else 'Minor' end as alarm_severity,
		count(esti.alarm_desc) as occurance,

		 ISNULL(SUM(CONVERT(INT, DATEDIFF(MINUTE, esti.received_on, esti.received_time_resolved))) ,0) AS received_time_mints

		from [ems_basic].[exi_trans].[exi_sys_traps_info] as esti with(nolock) 
		left join #alerttable as mai with(nolock) on esti.alarm_id = mai.alert_id
		left join [ems_shared].[mas].[site_device_type] as sdt with(nolock) on mai.ref_device = sdt.site_device_id
         left join [ems_shared].[mas].[battery_type] as bt with(nolock) on bt.battery_type_id = mai.battery_type_id
		where esti.site_id = @site_id AND CAST(esti.received_on as Date) between CAST(@fdate as DATE) AND CAST(@tdate as DATE) and sdt.site_device_id <> 7
        --and (@cabin_filter = 'all' OR esti.cabin_type = @cabin_filter)
		group by esti.cabin_type,esti.alarm_desc,sdt.site_device_name,sdt.site_device_id,
        esti.site_id,esti.alarm_severity,esti.alarm_id,bt.battery_type
	end
	ELSE
	begin
		select esti.site_id,
        case when bt.battery_type is not null then  sdt.site_device_name +' - '+ bt.battery_type 
        else sdt.site_device_name
        end as site_device_name,sdt.site_device_id,esti.alarm_id,esti.cabin_type, 
       -- CASE 
       -- WHEN esti.cabin_type IS NULL AND esti.alarm_desc IS NULL THEN ''
       -- WHEN esti.cabin_type IS NULL THEN ISNULL(esti.alarm_desc, '')
       -- WHEN esti.alarm_desc IS NULL THEN ISNULL(esti.cabin_type, '')
       -- WHEN sdt.site_device_id = 10 and @gateway_type = 1 Then alarm_desc
       --  WHEN sdt.site_device_id = 10 and @gateway_type = 3 Then alarm_desc
       -- ELSE ISNULL(esti.cabin_type, '') + ' - ' + ISNULL(esti.alarm_desc, '')
       --END AS alarm_desc,
        esti.alarm_desc,
		Case When esti.alarm_severity = 3 then 'Critical'
		When esti.alarm_severity = 2 then 'Major'
		else 'Minor' end as alarm_severity,
		count(esti.alarm_desc) as occurance,

		
		 ISNULL(SUM(CONVERT(INT, DATEDIFF(MINUTE, esti.received_on, esti.received_time_resolved))) ,0) AS received_time_mints
		from [ems_basic].[exi_trans].[exi_sys_traps_info] as esti with(nolock) 
		left join #alerttable as mai with(nolock) on esti.alarm_id = mai.alert_id
		left join [ems_shared].[mas].[site_device_type] as sdt with(nolock) on mai.ref_device = sdt.site_device_id
        left join [ems_shared].[mas].[battery_type] as bt with(nolock) on bt.battery_type_id = mai.battery_type_id
		where esti.site_id = @site_id AND mai.ref_device = @device_id AND CAST(esti.received_on as Date) between CAST(@fdate as DATE) AND CAST(@tdate as DATE)
        -- and (@cabin_filter = 'all' OR esti.cabin_type = @cabin_filter)
		group by  esti.cabin_type,esti.alarm_desc,sdt.site_device_name,sdt.site_device_id,
        esti.site_id,esti.alarm_severity,esti.alarm_id,bt.battery_type
		--Order by site_id asc,received_on desc
	end


-- Cleanup
DROP TABLE #alerttable;
END

--sdt.site_device_name,esti.alarm_desc, esti.alarm_desc,count(esti.alarm_desc)