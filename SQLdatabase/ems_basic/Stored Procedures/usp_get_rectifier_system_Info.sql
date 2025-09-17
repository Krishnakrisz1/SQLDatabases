-- Exec [exi_trans].[usp_get_rectifier_system_Info] 188,1
CREATE Procedure [exi_trans].[usp_get_rectifier_system_Info]
(	
	@controller_id int = 0,
	@user_id int = 0
)
As
Begin

Declare @s_no int =0,@rectifier_count int,@rec_total_module_watts int ,@maximum_current int,@total_current decimal,@rec_current_limit decimal(5,1)
,@threshold_current decimal,@load_share decimal,@ref_gateway int;

	Select top 1 @s_no = trfi.s_no
	from [exi_trans].[exi_rectifier_info] as trfi
	Where ref_controller_id = @controller_id
	Order by trfi.s_no desc
	Select top 1 @ref_gateway  = trfi.ref_gateway
	from [exi_trans].[exi_rectifier_info] as trfi
	Where ref_controller_id = @controller_id
	Order by trfi.s_no desc
	  select @load_share = load_share  FROM [ems_shared].[mas].[site_info] where ref_gateway = @ref_gateway
		select @rectifier_count = count( distinct (rec_index)) from [exi_trans].[exi_rectifier_entry_info] where rec_sno = @s_no
	set @rec_total_module_watts = 3000 * @rectifier_count ;		--1 Rectifier module = 3000 Watts
	set @maximum_current = @rec_total_module_watts / 48;         -- Input Voltage = 48V
	set @total_current = @maximum_current - 62.5;  
	set @threshold_current = (@load_share/100 )* @total_current;
		

    Select top 1 trfi.s_no,	trfi.ref_gateway,
	trfi.ref_gateway_code,trfi.ref_controller_id,trfi.controller_code,
	trfi.max_rectifier,trfi.active_rectifier,trfi.total_rectifier_current,
	trfi.rec_current_limit,trfi.energy_saving_mode,trfi.rec_over_volt,
	trfi.rec_under_volt,trfi.load_share,trfi.used_rec_capacity,
	trfi.rec_output_power,trfi.rec_output_energy,trfi.faulty_rectifier,
	trfi.rec_share_reset,trfi.installed_rec_count,trfi.rec_count_on_can1,
	trfi.rec_count_on_can2,trfi.can2_status,@total_current AS total_current,
	@threshold_current as threshold_current,CAST(@load_share AS INT) AS rec_load_share ,trfi.received_on
	from [exi_trans].[exi_rectifier_info] as trfi
	Where ref_controller_id = @controller_id
	Order by trfi.s_no desc





	Select  		
	trfey.rec_sno,trfey.rec_index,trfey.rec_serial_no,trfey.rec_type,
	trfey.rec_status,trfey.rec_alarms,trfey.rec_sw_version,
	trfey.rec_l1_input_volt,trfey.rec_l2_input_volt,trfey.rec_l3_input_volt,
	trfey.rec_l1_input_current,trfey.rec_l2_input_current,trfey.rec_l3_input_current,
	trfey.rec_l1_frequency,trfey.rec_l2_frequency,trfey.rec_l3_frequency,
	trfey.rec_output_volt,trfey.rec_output_current,trfey.rec_temp_rise,
	trfey.rec_share_val,rec_status,rectifier_status_id,rectifier_status
	from [exi_trans].[exi_rectifier_entry_info] as trfey with(nolock)
	join exi_mas.rectifier_status as mrfs with(nolock) on trfey.rec_status = mrfs.rectifier_status_id
	join exi_mas.rectifier_type as mrft with(nolock) on trfey.rec_type = mrft.rectifier_type_id
	where trfey.rec_sno = @s_no 
	  
	--SELECT @total_current
	--select  top 1 @rec_current_limit = rec_current_limit from [exi_trans].[exi_rectifier_info]  
	--Where ref_controller_id = @controller_id Order by s_no desc
	           -- Current Limit per Module = 62.5
	


End
