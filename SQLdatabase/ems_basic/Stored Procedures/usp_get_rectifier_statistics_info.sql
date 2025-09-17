-- Exec [exi_trans].[usp_get_rectifier_statistics_info] 186,1
CREATE Procedure [exi_trans].[usp_get_rectifier_statistics_info]
(
	@controller_id int = 0,
	@user_id int = 0
)
As
Begin

	Select top 1
	ref_gateway,ref_gateway_code,ref_controller_id,controller_code,
	batt_chg_counter,batt_cum_chg_ah,
	case when cast(batt_cum_dischg_ah as Int) > 100 then '100.00'
	ELse batt_cum_dischg_ah end as batt_cum_dischg_ah ,batt_dischg_counter,
	batt_cum_chg_power,batt_cum_chg_time,batt_cum_dischg_power,batt_cum_dischg_time,
	op1_cum_power,op1_current,op2_current,op3_current,op4_current,
	op2_cum_power,op3_cum_power,op4_cum_power,
	eb_cum_kwh,eb_cum_rhrs,dg_cum_kwh,dg_cum_rhrs,
	received_on
	from exi_trans.exi_statistics_info as tsti with(nolock)
	Where tsti.ref_controller_id = @controller_id
	Order by tsti.received_on desc

End
