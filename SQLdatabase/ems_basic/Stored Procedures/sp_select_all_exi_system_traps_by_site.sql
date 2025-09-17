
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
-- EXEC [exi_trans].[sp_select_all_exi_system_traps_by_site] 53
CREATE PROCEDURE [exi_trans].[sp_select_all_exi_system_traps_by_site]
(@site_id int)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


SELECT 
si.[site_short_name] as 'site_code',si.[site_name] as 'site_name',
gwi.[gateway_serial_no] as 'gateway_code',
sci.[controller_code] as 'controller_code',sci.[controller_name] as 'controller_name',
st.[alarm_desc] as 'site_id_name',st.[alarm_desc] as 'site_trap',st.[alarm_id] as 'alarm_id',
tst.[trap_status] as 'trap_status',asv.[alert_severity] as 'trap_severity',
--st.[alarm_datetime] as 'alarm_datetime',
st.[received_on] as 'alarm_datetime',
CASE WHEN st.[is_resolved]=1 Then 'Yes' ELSE 'No' END AS 'trap_resolved',
st.[resolved_on] as 'resolved_on',
CASE WHEN st.cabin_type = 'Cabin B' THEN st.cabin_type
ELSE 'Cabin A'
END as cabin_type,

 CASE 
        WHEN ai.ref_device IN (1,4,7,8,9,12) THEN st.alarm_desc
        WHEN st.alarm_id = 67 THEN st.alarm_desc
        ELSE CONCAT(
            CASE 
                WHEN st.cabin_type = 'Cabin B' THEN st.cabin_type
                ELSE 'Cabin A'
            END,
            ' - ',
            st.alarm_desc
        )
    END AS trap_name,
   -- ISNULL(sdt.site_device_name, '') AS device,
     CASE 
            WHEN ai.ref_device = 10 THEN scbi.battery_type
            ELSE  ISNULL(sdt.site_device_name, '') 
        END AS device,
    sdt.site_device_type_id,
	ai.ref_device,
	ai.alert_code,
	st.alarm_status


FROM [exi_trans].[exi_sys_traps_info] st WITH (NOLOCK)
LEFT JOIN [exi_mas].[trap_status] tst WITH (NOLOCK) ON tst.[trap_status_id]=st.[alarm_status] and tst.[is_deleted]=0
LEFT JOIN [ems_shared].[mas].[alert_severity] asv WITH (NOLOCK) ON asv.[alert_severity_id]=st.[alarm_severity] and asv.[is_deleted]=0
lEFT JOIN [ems_shared].[exi_mas].[site_controller_info] sci WITH (NOLOCK) on sci.[controller_id]=st.[ref_controller_id] and sci.[is_deleted]=0
LEFT JOIN [ems_shared].[mas].[gateway_info] gwi WITH (NOLOCK) on gwi.[gateway_serial_no]=st.[ref_gateway_code] and gwi.[is_deleted]=0
LEFT JOIN [ems_shared].[mas].[site_info] si WITH (NOLOCK) on si.[ref_gateway]=gwi.[gateway_id] and si.[is_deleted]=0
LEFT JOIN [ems_shared].[mas].[alert_info] ai WITH (NOLOCK) ON ai.alert_id = st.alarm_id AND ai.is_deleted = 0
   
LEFT JOIN [ems_shared].[mas].[site_device_mapping] sdm WITH (NOLOCK) ON sdm.site_id = @site_id and  sdm.site_device_id = ai.ref_device 
--and sdm.is_available = 1
LEFT JOIN [ems_shared].[mas].[site_device_type] sdt WITH (NOLOCK) on sdt.site_device_id = ai.ref_device
left join [ems_shared].[mas].[site_cabin_battery_info] scbi with(nolock) on   scbi.site_id = si.site_id	
and ai.battery_type_id = scbi.battery_type_id
and scbi.cabin_type = st.cabin_type 
  --                AND scbi.is_deleted = 0 
--INNER JOIN [ems_shared].[mas].[alert_info] as ai with(nolock) on ai.alert_id =st.alarm_id    
WHERE si.site_id = @site_id
  AND st.[alarm_status] = 1 and resolved_on is null
  AND (
        -- Case 1: Type 2/4 and 1 cabin →  'Cabin A' or null
        (si.ref_gateway_type IN (2, 4) AND si.ref_cabin_count = 1 AND (st.cabin_type is null or st.cabin_type = 'Cabin A')  And (scbi.is_deleted = 0 or scbi.is_deleted is null))

        -- Case 2:  Type 1 →  'Cabin A' or null
        OR (si.ref_gateway_type  = 1 AND (st.cabin_type = 'Cabin A' or st.cabin_type is null) )

        -- Case 3: Type 2/4 and >1 cabin → Allow all cabin types
        OR (si.ref_gateway_type IN (2, 4) AND si.ref_cabin_count > 1  And (scbi.is_deleted = 0 or scbi.is_deleted is null))

         -- Case 4:  Type 3 →  'Cabin A' or null
        OR (si.ref_gateway_type  = 3  OR ((scbi.battery_type_id = 3 AND scbi.is_deleted = 0) OR (scbi.battery_type_id = 1)) )
    )
 AND EXISTS ( SELECT 1 FROM STRING_SPLIT(ai.gateway_type_list, ',') s  WHERE TRY_CAST(s.value AS INT) = si.ref_gateway_type )

ORDER BY st.[received_on] DESC;

END

--select * FROM [exi_trans].[exi_sys_traps_info]
