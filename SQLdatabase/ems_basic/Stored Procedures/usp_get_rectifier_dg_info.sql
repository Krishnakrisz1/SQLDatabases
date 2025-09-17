-- Exec [exi_trans].[usp_get_rectifier_dg_info] 1,1
Create Procedure [exi_trans].[usp_get_rectifier_dg_info]
(
	@controller_id int = 0,
	@user_id int = 0
)
As
Begin

	Select top 1
	tdgi.dg_fuel,
    tdgi.dg_energy,
    tdgi.dg_run_hrs,
    tdgi.total_dg_power,
    tdgi.ph1_dg_power,
    tdgi.ph2_dg_power,
    tdgi.ph3_dg_power,
    tdgi.eb_energy,
    tdgi.total_eb_power,
    tdgi.ph1_eb_power,
    tdgi.ph2_eb_power,
    tdgi.ph3_eb_power,
    tdgi.received_on	
	from [exi_trans].[exi_dg_info] as tdgi with(nolock) 
	Where tdgi.ref_controller_id = @controller_id
	Order by tdgi.received_on desc;

End
