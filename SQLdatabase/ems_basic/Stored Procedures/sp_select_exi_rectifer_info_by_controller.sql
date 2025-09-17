
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
-- EXEC [exi_trans].[sp_select_exi_rectifer_info_by_controller] 1,1
CREATE PROCEDURE [exi_trans].[sp_select_exi_rectifer_info_by_controller]
(
@site_id int,
@controller_id int
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

SELECT top 1 R.[s_no],[max_rectifier][active_rectifier],[total_rectifier_current],
[rec_current_limit],[load_share],[used_rec_capacity],[rec_output_power],[rec_output_energy],
[faulty_rectifier],[installed_rec_count]
INTO #tmpRec1
FROM [exi_trans].[exi_rectifier_info] R
LEFT JOIN [ems_shared].[mas].[gateway_info] gwi on gwi.[gateway_serial_no]=R.[ref_gateway_code] and gwi.[is_deleted]=0
LEFT JOIN [ems_shared].[mas].[site_info] si on si.[ref_gateway]=gwi.[gateway_id] and si.[is_deleted]=0
WHERE si.site_id=@site_id and R.[ref_controller_id]=@controller_id AND
CAST(R.[received_on] as DATE)=CAST(getdate() as DATE) ORDER BY R.[received_on] DESC

SELECT RE.[rec_sno],RE.rec_serial_no,RT.[rectifier_type] as 'rec_type',RS.[rectifier_status] as 'rec_status',
[rec_l1_input_volt],[rec_l2_input_volt],[rec_l3_input_volt],
[rec_l1_input_current],[rec_l2_input_current],[rec_l3_input_current],
[rec_l1_frequency],[rec_l2_frequency],[rec_l3_frequency],
[rec_output_volt],[rec_output_current],[rec_temp_rise],[rec_share_val]
INTO #tmpRec1nEtry
FROM [exi_trans].[exi_rectifier_entry_info] RE
INNER JOIN #tmpRec1 TR ON TR.[s_no]=RE.[rec_sno]
INNER JOIN [exi_mas].[rectifier_type] RT on RT.[rectifier_type_id]=RE.rec_type
INNER JOIN [exi_mas].[rectifier_status] RS on RS.[rectifier_status_id]=RE.rec_status

DECLARE @recJson VARCHAR(MAX)

SET @recJson=(
SELECT *
FROM #tmpRec1 R
INNER JOIN  #tmpRec1nEtry RE on RE.[rec_sno]=R.[s_no]
for json auto, without_array_wrapper)

DROP TABLE IF EXISTS #tmpRec1
DROP TABLE IF EXISTS #tmpRec1nEtry

SELECT @recJson

END
