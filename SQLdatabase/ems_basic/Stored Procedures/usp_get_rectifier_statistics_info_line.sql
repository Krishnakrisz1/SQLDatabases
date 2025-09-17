-- Exec [exi_trans].[usp_get_rectifier_statistics_info_line] 405,78
CREATE Procedure [exi_trans].[usp_get_rectifier_statistics_info_line]
(
	@controller_id int = 0,
	@user_id int = 0
)
As

DECLARE @received_on DATE = '';

SELECT top 1 @received_on = received_on
FROM exi_trans.exi_ps_input_info AS tsti WITH (NOLOCK)
WHERE tsti.ref_controller_id = @controller_id
Order by tsti.received_on desc;


IF @received_on >= DATEADD(HOUR, -24, GETDATE())
BEGIN
    SELECT 
	ref_gateway,ref_gateway_code,ref_controller_id,controller_code,
	batt_chg_counter,batt_cum_chg_ah,batt_cum_dischg_ah,batt_dischg_counter,
	batt_cum_chg_power,batt_cum_chg_time,batt_cum_dischg_power,batt_cum_dischg_time,
	op1_cum_power,op1_current,op2_current,op3_current,op4_current,
	op2_cum_power,op3_cum_power,op4_cum_power,
	eb_cum_kwh,eb_cum_rhrs,dg_cum_kwh,dg_cum_rhrs,
	received_on
	from exi_trans.exi_statistics_info as tsti with(nolock)
	Where tsti.ref_controller_id = @controller_id AND tsti.received_on >= DATEADD(HOUR, -36, GETDATE())
	Order by tsti.received_on desc
END
Else 
Begin
 SELECT TOP 1000
	ref_gateway,ref_gateway_code,ref_controller_id,controller_code,
	batt_chg_counter,batt_cum_chg_ah,batt_cum_dischg_ah,batt_dischg_counter,
	batt_cum_chg_power,batt_cum_chg_time,batt_cum_dischg_power,batt_cum_dischg_time,
	op1_cum_power,op1_current,op2_current,op3_current,op4_current,
	op2_cum_power,op3_cum_power,op4_cum_power,
	eb_cum_kwh,eb_cum_rhrs,dg_cum_kwh,dg_cum_rhrs,
	received_on
	from exi_trans.exi_statistics_info as tsti with(nolock)
	Where tsti.ref_controller_id = @controller_id 
	Order by tsti.received_on desc
End
