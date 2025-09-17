-- exec [exi_trans].[usp_select_site_wise_alarm_history] 12,'2023-01-03','2025-10-31','60','3'
CREATE PROCEDURE [exi_trans].[usp_select_site_wise_alarm_history]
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
        case when battery_type is not null then  sdt.site_device_name +' - '+ bt.battery_type 
        else sdt.site_device_name
        end as site_device_name,
		esti.alarm_id,  esti.cabin_type,mai.battery_type_id,bt.battery_type,
       -- CASE 
       -- WHEN esti.cabin_type IS NULL AND esti.alarm_desc IS NULL THEN ''
       -- WHEN esti.cabin_type IS NULL THEN ISNULL(esti.alarm_desc, '')
       -- WHEN esti.alarm_desc IS NULL THEN ISNULL(esti.cabin_type, '')
       -- WHEN sdt.site_device_id = 10 and @gateway_type = 1 Then alarm_desc
       --  WHEN sdt.site_device_id = 10 and @gateway_type = 3 Then alarm_desc
       -- ELSE ISNULL(esti.cabin_type, '') + ' - ' + ISNULL(esti.alarm_desc, '')
       --END AS alarm_desc,
        esti.alarm_desc,
       esti.alarm_status,
		Case When Isnull(esti.is_resolved,0) = 1 then 'Resolved' else 'Not Resolved' end as resolved_status,		
		CONCAT(CONVERT(VARCHAR(30), esti.received_on, 103),' ', CONVERT(VARCHAR(30), esti.received_on, 108)) as received_on,
		CASE
        WHEN ISNULL(esti.is_resolved, 0) = 0 THEN ' '
        ELSE CONCAT(CONVERT(VARCHAR(30), esti.received_time_resolved, 103), ' ', CONVERT(VARCHAR(30), esti.received_time_resolved, 108))
		END AS received_time_resolved
		--CONCAT(CONVERT(VARCHAR(30), esti.received_time_resolved, 103),' ', CONVERT(VARCHAR(30), esti.received_time_resolved, 108)) as received_time_resolved
		--esti.received_on,esti.received_time_resolved
		from [ems_basic].[exi_trans].[exi_sys_traps_info] as esti with(nolock) 
		join #alerttable as mai with(nolock) on esti.alarm_id = mai.alert_id
		left join [ems_shared].[mas].[site_device_type] as sdt with(nolock) on mai.ref_device = sdt.site_device_id
        left join [ems_shared].[mas].[battery_type] as bt with(nolock) on bt.battery_type_id = mai.battery_type_id
		where esti.site_id = @site_id AND CAST(esti.received_on as Date) between CAST(@fdate as DATE) AND CAST(@tdate as DATE) 
      --  and  sdt.site_device_id <> 7  and (@cabin_filter = 'all' OR esti.cabin_type = @cabin_filter)
		Order by received_on desc
	end
	ELSE
	begin
		select esti.site_id,
        case when battery_type is not null then  sdt.site_device_name +' - '+ bt.battery_type 
        else sdt.site_device_name
        end as site_device_name,esti.alarm_id,esti.cabin_type,mai.battery_type_id,bt.battery_type,
       -- CASE 
       -- WHEN esti.cabin_type IS NULL AND esti.alarm_desc IS NULL THEN ''
       -- WHEN esti.cabin_type IS NULL THEN ISNULL(esti.alarm_desc, '')
       -- WHEN esti.alarm_desc IS NULL THEN ISNULL(esti.cabin_type, '')
       -- WHEN sdt.site_device_id = 10 and @gateway_type = 1 Then alarm_desc
       --  WHEN sdt.site_device_id = 10 and @gateway_type = 3 Then alarm_desc
       -- ELSE ISNULL(esti.cabin_type, '') + ' - ' + ISNULL(esti.alarm_desc, '')
       --END AS alarm_desc,
       esti.alarm_desc,
       esti.alarm_status,
		Case When Isnull(esti.is_resolved,0) = 1 then 'Resolved' else 'Not Resolved' end as resolved_status,
		CONCAT(CONVERT(VARCHAR(30), esti.received_on, 103),' ', CONVERT(VARCHAR(30), esti.received_on, 108)) as received_on,
		CASE
        WHEN ISNULL(esti.is_resolved, 0) = 0 THEN ' '
        ELSE CONCAT(CONVERT(VARCHAR(30), esti.received_time_resolved, 103), ' ', CONVERT(VARCHAR(30), esti.received_time_resolved, 108))
		END AS received_time_resolved
		--CONCAT(CONVERT(VARCHAR(30), esti.received_time_resolved, 103),' ', CONVERT(VARCHAR(30), esti.received_time_resolved, 108)) as received_time_resolved
		--esti.received_on,esti.received_time_resolved
		from [ems_basic].[exi_trans].[exi_sys_traps_info] as esti with(nolock) 
		join #alerttable as mai with(nolock) on esti.alarm_id = mai.alert_id
		left join [ems_shared].[mas].[site_device_type] as sdt with(nolock) on mai.ref_device = sdt.site_device_id
        left join [ems_shared].[mas].[battery_type] as bt with(nolock) on bt.battery_type_id = mai.battery_type_id
		where esti.site_id = @site_id AND mai.ref_device = @device_id AND CAST(esti.received_on as Date) between CAST(@fdate as DATE) AND CAST(@tdate as DATE)
     --  and (@cabin_filter = 'all' OR esti.cabin_type = @cabin_filter)
		Order by received_on desc
	end
	

END

--sdt.site_device_name,esti.alarm_desc, esti.alarm_desc,count(esti.alarm_desc)