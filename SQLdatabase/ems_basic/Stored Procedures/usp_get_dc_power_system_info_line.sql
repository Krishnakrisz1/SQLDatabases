-- Exec  [exi_trans].[usp_get_dc_power_system_info_line] 405,78
CREATE Procedure [exi_trans].[usp_get_dc_power_system_info_line]
(
--declare
	@controller_id int = 0,
	@user_id int = 0
)
As

DECLARE @received_on DATE = '';
SELECT top 1 @received_on = tdcps.received_on
FROM exi_trans.exi_dc_power_system AS tdcps WITH (NOLOCK)
WHERE tdcps.ref_controller_id = @controller_id
ORDER BY tdcps.received_on DESC;

Begin

	IF @received_on >= DATEADD(DAY, -1, GETDATE())
	Begin
	
   SELECT 
  CAST(tdcps.sys_voltage AS DECIMAL(10,2)) AS sys_voltage,
    CAST(tdcps.sys_current AS DECIMAL(10,2)) AS sys_current,
	tdcps.site_id,
	tdcps.site_code,
    tdcps.received_on
	FROM exi_trans.exi_dc_power_system AS tdcps WITH (NOLOCK)
	WHERE tdcps.ref_controller_id = @controller_id AND tdcps.received_on >= DATEADD(HOUR, -36, GETDATE())
	End
	
	ELSE
	Begin
	
   SELECT TOP 1000
   CAST(tdcps.sys_voltage AS DECIMAL(10,2)) AS sys_voltage,
    CAST(tdcps.sys_current AS DECIMAL(10,2)) AS sys_current,
	tdcps.site_id,
	tdcps.site_code,
    tdcps.received_on
	FROM exi_trans.exi_dc_power_system AS tdcps WITH (NOLOCK)
	WHERE tdcps.ref_controller_id = @controller_id
	ORDER BY tdcps.received_on DESC;
	End
End