-- Exec [exi_trans].[usp_get_rectifier_PowerSource_Info] 1,1
CREATE Procedure [exi_trans].[usp_get_rectifier_PowerSource_Info]
(
	@controller_id int = 0,
	@user_id int = 0
)
As
Begin

		Select top 1
		mgph.phase_type,tpsi.grid_neutral_curr,
		tpsi.phase1_volt,tpsi.phase2_volt,tpsi.phase3_volt,
		tpsi.phase1_curr,tpsi.phase2_curr,tpsi.phase3_curr,
		tpsi.phase1_freq,tpsi.phase2_freq,tpsi.phase3_freq,
		tpsi.received_on
		from exi_trans.exi_ps_input_info as tpsi with(nolock)
		join exi_mas.grid_phase_type as mgph with(nolock) on mgph.phase_type_id = TRY_CAST(tpsi.ac_phase_type AS INT)
		Where tpsi.ref_controller_id = @controller_id
		order by tpsi.received_on desc

End
