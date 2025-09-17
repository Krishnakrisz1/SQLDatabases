-- Exec [exi_trans].[usp_get_rectifier_solar_info] 1,1
Create Procedure [exi_trans].[usp_get_rectifier_solar_info]
(
	@controller_id int = 0,
	@user_id int = 0
)
As
Begin

	Declare @s_no int =0;

	Select top 1 @s_no = s_no from [exi_trans].[exi_solar_info] as tsli with(nolock)
	Where tsli.ref_controller_id = @controller_id
	Order by tsli.received_on desc;

	Select top 1 
	tsli.charger_count,
    tsli.active_rectifier,
    tsli.faulty_solar_count,
    tsli.total_rec_curr,
    tsli.rec_curr_limit,
    tsli.cum_power,
    tsli.cum_rhrs,
    tsli.cumm_out_power,
    tsli.diff_volt,
    tsli.received_on	
	from [exi_trans].[exi_solar_info] as tsli with(nolock)
	Where tsli.ref_controller_id = @controller_id
	Order by tsli.received_on desc 
	
	Select 
	tsley.rec_index,
    tsley.rec_serial_no,
    mrfs.rectifier_status,
    tsley.rec_input_volt,
    tsley.rec_input_curr,
    tsley.rec_input_power,
    tsley.rec_kwh,
    tsley.rec_run_time,
    tsley.rec_output_volt,
    tsley.rec_output_curr,
    tsley.rec_temp_rise
	from [exi_trans].[exi_solar_entry_info] as tsley with(nolock)
	join [exi_mas].[rectifier_status] as mrfs with(nolock) on tsley.rec_status = mrfs.rectifier_status_id
	Where tsley.solar_sno = @s_no

End
