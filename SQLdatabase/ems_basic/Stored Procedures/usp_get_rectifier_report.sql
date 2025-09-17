
-- Exec [exi_trans].[usp_get_rectifier_report] 10, '2022-06-14', '2025-06-14'
CREATE PROCEDURE [exi_trans].[usp_get_rectifier_report]
(
	@site_id INT ,
    @start_date DATETIME,
    @end_date DATETIME 
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT
		CONCAT(CONVERT(VARCHAR(30), ri.received_on, 103),' ', CONVERT(VARCHAR(30), ri.received_on, 108)) as received_on,		
		ri.rec_output_power,
		ri.rec_output_energy,
		ri.active_rectifier,
		ri.installed_rec_count,
		--ri.total_rectifier_current,
		li.tot_load_curr,
		dcps.sys_voltage,
		dcps.sys_current,
		si.sys_model,
		ri.site_id,
		ri.site_code,
		ri.controller_code,
		ri.ref_controller_id,
		case when msi.ref_gateway_type = 2 or msi.ref_gateway_type = 4 Then sci.cabin_type
		Else null
		End as cabin_type,
		ri.received_on as data_received
	FROM [exi_trans].[exi_rectifier_info] ri WITH (NOLOCK)
	JOIN [exi_trans].[exi_load_info] li WITH (NOLOCK)
		ON ri.ref_controller_id = li.ref_controller_id
	   AND ri.received_on = li.received_on
	JOIN [exi_trans].[exi_dc_power_system] dcps WITH (NOLOCK)
		ON ri.ref_controller_id = dcps.ref_controller_id
	   AND ri.received_on = dcps.received_on
	JOIN [exi_trans].[exi_sys_info] si WITH (NOLOCK)
		ON ri.ref_controller_id = si.ref_controller_id
	   AND ri.received_on = si.received_on
	LEFT JOIN [ems_shared].[exi_mas].[site_controller_info] sci WITH(NOLOCK) 
		ON  ri.ref_controller_id = sci.controller_id AND sci.is_deleted = 0
	left JOIN [ems_shared].[mas].[site_info] msi on msi.site_id = @site_id 
	WHERE ri.site_id = @site_id
	  --AND CAST(ri.received_on AS date) BETWEEN CAST(@start_date AS DATE) AND CAST(@end_date AS DATE)
	  AND ri.received_on >= @start_date AND ri.received_on < DATEADD(DAY, 1, @end_date)
	ORDER BY ri.received_on DESC;

END

