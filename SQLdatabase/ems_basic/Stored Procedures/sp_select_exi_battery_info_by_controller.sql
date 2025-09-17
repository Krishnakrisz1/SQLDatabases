
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
-- EXEC [exi_trans].[sp_select_exi_battery_info_by_controller] 1,1
CREATE PROCEDURE [exi_trans].[sp_select_exi_battery_info_by_controller]
(
@site_id int,
@controller_id int
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

SELECT TOP 1 bi.[s_no],bi.[batt_count],bi.[total_batt_current],bi.batt_temp,bi.vrla_batt_capacity,
bi.[vrla_float_volt],bi.[vrla_chg_volt],bt.[battery_type],bs.battery_status
INTO #tmpRec1
FROM [exi_trans].[exi_battery_info] bi
LEFT JOIN [exi_mas].[battery_type] bt on bt.[battery_type_id]=bi.[batt_type] and bt.[is_deleted]=0
LEFT JOIN [exi_mas].[battery_status] bs on bs.[battery_status_id]=bi.[batt_status] and bs.[is_deleted]=0
LEFT JOIN [ems_shared].[mas].[gateway_info] gwi on gwi.[gateway_serial_no]=bi.[ref_gateway_code] and gwi.[is_deleted]=0
LEFT JOIN [ems_shared].[mas].[site_info] si on si.[ref_gateway]=gwi.[gateway_id] and si.[is_deleted]=0
WHERE si.site_id=@site_id and bi.[ref_controller_id]=@controller_id and
CAST(bi.[received_on] as DATE)=CAST(getdate() as DATE)
ORDER BY bi.[received_on] DESC


SELECT bei.[ref_batt_sno],bei.[batt_volt],bei.[batt_curr],bei.[batt_soc],
CASE WHEN bei.[batt_test_enable]='1' THEN 'Yes' ELSE 'No' END AS 'batt_test_enable',
bei.[batt_test_start_hr],bei.[batt_test_start_min],bei.[batt_test_start_date],bei.[batt_test_period],
bei.[batt_test_status],bei.[batt_test_volt_res],bei.[batt_end_dischg_time],bei.[batt_end_dischg_volt]
INTO #tmpRec1nEtry
FROM [exi_trans].[exi_battery_entry_info] bei
INNER JOIN #tmpRec1 TR ON TR.[s_no]=bei.[ref_batt_sno]


DECLARE @recJson VARCHAR(MAX)

SET @recJson=(
SELECT *
FROM #tmpRec1 R
INNER JOIN  #tmpRec1nEtry RE on RE.[ref_batt_sno]=R.[s_no]
for json auto, without_array_wrapper)

DROP TABLE IF EXISTS #tmpRec1
DROP TABLE IF EXISTS #tmpRec1nEtry

SELECT @recJson

END
