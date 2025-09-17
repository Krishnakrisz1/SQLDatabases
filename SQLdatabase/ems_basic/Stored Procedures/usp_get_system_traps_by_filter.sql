
-- EXEC [exi_trans].[usp_get_system_traps_by_filter] '1','ALL','ALL','2022-06-29','2022-06-30',18
CREATE PROCEDURE [exi_trans].[usp_get_system_traps_by_filter]
(@company_id varchar(10),
 @site_code varchar(10),
 @controller_code varchar(10),
 @fdate varchar(10),
 @tdate varchar(10),
 @uid int)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	IF (@site_code='ALL') OR (@site_code='ALL' AND @controller_code='ALL')
	 BEGIN
	        SELECT s.[site_id],ct.[controller_code],st.[site_id_name],st.[alarm_desc],
			ast.[trap_status],tsv.[trap_severity],st.[alarm_datetime],
			CASE WHEN st.[is_resolved]=1 THEN 'Yes' ELSE 'No' END AS 'IsResolved',st.[resolved_on]
			FROM [exi_trans].[exi_sys_traps_info] st --[trans].[tblSysTraps] ST
			LEFT JOIN [exi_mas].[trap_status] ast ON ast.[trap_status_id]=st.[alarm_status]
			LEFT JOIN [exi_mas].[trap_severity] tsv ON tsv.[trap_severity_id]=st.[alarm_severity]
			INNER JOIN [ems_shared].[exi_mas].[site_controller_info] ct on ct.[controller_code]=st.[controller_code]
			--INNER JOIN [ems_shared].[mas].[gateway_info] gwi on gwi.[gateway_serial_no]=st.[ref_gateway_code]
			INNER JOIN [ems_shared].[mas].[site_info] s on s.[site_id]=st.[site_id] and s.[is_deleted]=0
			INNER JOIN [ems_shared].[mas].[company_info] C ON C.[company_id]=s.[ref_company_id]
			INNER JOIN [ems_shared].[mas].[group_site_map_info] UM ON UM.ref_user=@uid AND UM.[ref_site]=st.[site_id] AND UM.[is_deleted]=0
			WHERE C.[company_id]=@company_id AND 
			CAST(st.[received_on] as DATE) BETWEEN CAST(@fdate as DATE) AND CAST(@tdate as DATE)
	 END
	ELSE IF @site_code!='ALL' AND @controller_code='ALL'
	  BEGIN
	        SELECT s.[site_id],ct.[controller_code],st.[site_id_name],st.[alarm_desc],
			ast.[trap_status],tsv.[trap_severity],st.[alarm_datetime],
			CASE WHEN st.[is_resolved]=1 THEN 'Yes' ELSE 'No' END AS 'IsResolved',st.[resolved_on]
			FROM [exi_trans].[exi_sys_traps_info] st
			LEFT JOIN [exi_mas].[trap_status] ast ON ast.[trap_status_id]=st.[alarm_status]
			LEFT JOIN [exi_mas].[trap_severity] tsv ON tsv.[trap_severity_id]=st.[alarm_severity]
			INNER JOIN [ems_shared].[exi_mas].[site_controller_info] ct on ct.[controller_code]=st.[controller_code]
			--INNER JOIN [ems_shared].[mas].[gateway_info] gwi on gwi.[gateway_serial_no]=st.[ref_gateway_code]
			INNER JOIN [ems_shared].[mas].[site_info] s on s.[site_id]=st.[site_id] and s.[is_deleted]=0
			INNER JOIN [ems_shared].[mas].[company_info] C ON C.[company_id]=S.[ref_company_id]	
			INNER JOIN [ems_shared].[mas].[group_site_map_info] UM ON UM.ref_user=@uid AND UM.[ref_site]=st.[site_id] AND UM.[is_deleted]=0			
			WHERE C.[company_id]=@company_id AND 
			      s.[site_id]=@site_code AND 
				  CAST(st.[received_on] as DATE) BETWEEN CAST(@fdate as DATE) AND CAST(@tdate as DATE)
	  END
    ELSE 
	  BEGIN

	   SELECT s.[site_id],ct.[controller_code],st.[site_id_name],st.[alarm_desc],
			ast.[trap_status],tsv.[trap_severity],st.[alarm_datetime],
			CASE WHEN st.[is_resolved]=1 THEN 'Yes' ELSE 'No' END AS 'IsResolved',st.[resolved_on]
			FROM [exi_trans].[exi_sys_traps_info] st
			LEFT JOIN [exi_mas].[trap_status] ast ON ast.[trap_status_id]=st.[alarm_status]
			LEFT JOIN [exi_mas].[trap_severity] tsv ON tsv.[trap_severity_id]=st.[alarm_severity]
			INNER JOIN [ems_shared].[exi_mas].[site_controller_info] ct on ct.[controller_code]=st.[controller_code]
			--INNER JOIN [ems_shared].[mas].[gateway_info] gwi on gwi.[gateway_serial_no]=st.[ref_gateway_code]
			INNER JOIN [ems_shared].[mas].[site_info] s on s.[site_id]=st.[site_id] and s.[is_deleted]=0
			INNER JOIN [ems_shared].[mas].[company_info] C ON C.[company_id]=S.[ref_company_id]	
			INNER JOIN [ems_shared].[mas].[group_site_map_info] UM ON UM.ref_user=@uid AND UM.[ref_site]=st.[site_id] AND UM.[is_deleted]=0			
			WHERE C.[company_id]=@company_id AND 
			      s.[site_id]=@site_code AND 
				  ct.[controller_code]=@controller_code AND
				  CAST(st.[received_on] as DATE) BETWEEN CAST(@fdate as DATE) AND CAST(@tdate as DATE)
	  END

END
