
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
-- EXEC [exi_trans].[sp_select_all_exi_system_traps_info]
CREATE PROCEDURE [exi_trans].[sp_select_all_exi_system_traps_info]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

SELECT 
si.[site_short_name] as 'site_code',si.[site_name] as 'site_name',
gwi.[gateway_serial_no] as 'gateway_code',
sci.[controller_code] as 'controller_code',sci.[controller_name] as 'controller_name',
st.[site_id_name] as 'site_id_name',st.[alarm_desc] as 'site_trap',
tst.[trap_status] as 'trap_status',tsv.[trap_severity] as 'trap_severity',
st.[alarm_datetime] as 'alarm_datetime',
CASE WHEN st.[is_resolved]=1 Then 'Yes' ELSE 'No' END AS 'trap_resolved',
st.[resolved_on] as 'resolved_on'
FROM [exi_trans].[exi_sys_traps_info] st
LEFT JOIN [exi_mas].[trap_status] tst ON tst.[trap_status_id]=st.[alarm_status] and tst.[is_deleted]=0
LEFT JOIN [exi_mas].[trap_severity] tsv ON tsv.[trap_severity_id]=st.[alarm_severity] and tsv.[is_deleted]=0
lEFT JOIN [ems_shared].[exi_mas].[site_controller_info] sci on sci.[controller_id]=st.[ref_controller_id] and sci.[is_deleted]=0
LEFT JOIN [ems_shared].[mas].[gateway_info] gwi on gwi.[gateway_serial_no]=st.[ref_gateway_code] and gwi.[is_deleted]=0
LEFT JOIN [ems_shared].[mas].[site_info] si on si.[ref_gateway]=gwi.[gateway_id] and si.[is_deleted]=0
WHERE st.[alarm_status]=1
ORDER BY st.[received_on] DESC

END
