-- Exec [exi_trans].[usp_get_rectifier_system_Info_line] 186,78
CREATE Procedure [exi_trans].[usp_get_rectifier_system_Info_line]
(
--declare
	@controller_id int = 0,
	@user_id int = 0
)
As
DECLARE @received_on DATE = '';
 
SELECT top 1 @received_on = received_on
FROM [exi_trans].[exi_rectifier_info] AS trfi WITH (NOLOCK)
WHERE trfi.ref_controller_id = @controller_id
 Order by trfi.received_on desc;
Begin
IF @received_on >= DATEADD(DAY, -1, GETDATE())
Begin
 
Declare @s_no int =0;
 
	Select top 1 @s_no = trfi.s_no
	from [exi_trans].[exi_rectifier_info] as trfi with(nolock)
	Where ref_controller_id = @controller_id
	Order by trfi.s_no desc
 
    Select top 1 trfi.s_no,	trfi.ref_gateway,
	trfi.ref_gateway_code,trfi.ref_controller_id,trfi.controller_code,
	trfi.max_rectifier,trfi.active_rectifier,trfi.total_rectifier_current,
	trfi.rec_current_limit,trfi.energy_saving_mode,trfi.rec_over_volt,
	trfi.rec_under_volt,trfi.load_share,trfi.used_rec_capacity,
	trfi.rec_output_power,trfi.rec_output_energy,trfi.faulty_rectifier,
	trfi.rec_share_reset,trfi.installed_rec_count,trfi.rec_count_on_can1,
	trfi.rec_count_on_can2,trfi.can2_status,trfi.received_on,@received_on AS formatdate
	from [exi_trans].[exi_rectifier_info] as trfi with(nolock)
	Where ref_controller_id = @controller_id
	Order by trfi.s_no desc
 
	Select 
	trfey.rec_sno,trfey.rec_index,trfey.rec_serial_no,trfey.rec_type,
	trfey.rec_status,trfey.rec_alarms,trfey.rec_sw_version,
	trfey.rec_l1_input_volt,trfey.rec_l2_input_volt,trfey.rec_l3_input_volt,
	trfey.rec_l1_input_current,trfey.rec_l2_input_current,trfey.rec_l3_input_current,
	trfey.rec_l1_frequency,trfey.rec_l2_frequency,trfey.rec_l3_frequency,
	trfey.rec_output_volt,trfey.rec_output_current,trfey.rec_temp_rise,
	trfey.rec_share_val,rec_status,rectifier_status_id,rectifier_status,trfi.received_on
	from [exi_trans].[exi_rectifier_entry_info] as trfey with(nolock)
	join exi_mas.rectifier_status as mrfs with(nolock) on trfey.rec_status = mrfs.rectifier_status_id
	join exi_mas.rectifier_type as mrft with(nolock) on trfey.rec_type = mrft.rectifier_type_id
	 join [exi_trans].exi_rectifier_info as trfi  with(nolock) on trfey.rec_sno =trfi.s_no  
	where trfey.controller_id = @controller_id  and trfey.received_on_utc >= DATEADD(HOUR, -36, GETDATE())
	
	order by trfey.rec_sno desc
END
 
Else 
     Begin
 
		  Select top 1 trfi.s_no,	trfi.ref_gateway,
		trfi.ref_gateway_code,trfi.ref_controller_id,trfi.controller_code,
		trfi.max_rectifier,trfi.active_rectifier,trfi.total_rectifier_current,
		trfi.rec_current_limit,trfi.energy_saving_mode,trfi.rec_over_volt,
		trfi.rec_under_volt,trfi.load_share,trfi.used_rec_capacity,
		trfi.rec_output_power,trfi.rec_output_energy,trfi.faulty_rectifier,
		trfi.rec_share_reset,trfi.installed_rec_count,trfi.rec_count_on_can1,
		trfi.rec_count_on_can2,trfi.can2_status,trfi.received_on
		from [exi_trans].[exi_rectifier_info] as trfi with(nolock)
		Where ref_controller_id = @controller_id
		Order by trfi.s_no desc
 
		Select top 1000
			trfey.rec_sno,trfey.rec_index,trfey.rec_serial_no,trfey.rec_type,
			trfey.rec_status,trfey.rec_alarms,trfey.rec_sw_version,
			trfey.rec_l1_input_volt,trfey.rec_l2_input_volt,trfey.rec_l3_input_volt,
			trfey.rec_l1_input_current,trfey.rec_l2_input_current,trfey.rec_l3_input_current,
			trfey.rec_l1_frequency,trfey.rec_l2_frequency,trfey.rec_l3_frequency,
			trfey.rec_output_volt,trfey.rec_output_current,trfey.rec_temp_rise,
			trfey.rec_share_val,rec_status,rectifier_status_id,rectifier_status,trfi.received_on
			from [exi_trans].[exi_rectifier_entry_info] as trfey with(nolock)
			join exi_mas.rectifier_status as mrfs with(nolock) on trfey.rec_status = mrfs.rectifier_status_id
			join exi_mas.rectifier_type as mrft with(nolock) on trfey.rec_type = mrft.rectifier_type_id
			join [exi_trans].exi_rectifier_info as trfi  with(nolock) on trfey.rec_sno =trfi.s_no 
				where trfey.controller_id = @controller_id
			order by trfey.rec_sno desc
		end
 
End