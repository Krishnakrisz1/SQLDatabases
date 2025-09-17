-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
/* EXEC [trans].[sp_insert_periodic_bb_data_test] 'SPE-000001','CTR-000001',N'{
	"Cell1_V": 0.00,
	"Cell2_V": 0.00,
	"Cell3_V": 0.00,
	"Cell4_V": 0.00,
	"Cell5_V": 0.00,
	"Cell6_V": 0.00,
	"Cell7_V": 0.00,
	"Cell8_V": 0.00,
	"Cell9_V": 0.00,
	"Cell10_V": 0.00,
	"Cell11_V": 0.00,
	"Cell12_V": 0.00,
	"Cell13_V": 0.00,
	"Cell14_V": 0.00,
	"Cell15_V": 0.00,
	"Cell16_V": 0.00,
	"Cell_Temp1": 0.00,
	"Cell_Temp2": 0.00,
	"Cell_Temp3": 0.00,
	"Cell_Temp4": 0.00,
	"Tot_Bat_Pressure": 0.00,
	"ccurrent": 0.00,
	"Nominal_Capacity": 0.00,
	"Act_Tot_Bat_Capacity": 0.00,
	"Soc": 0.00,
	"Soh": 0.00,
	"Cell_Max_V": 0.00,
	"Cell_Min_V": 0.00,
	"Cell_Max_Temp": 0.00,
	"Cell_Min_Temp": 0.00,
	"Bat_Cycles": 0.00,
	"Ambient_Temp": 0.00,
	"Pcb_Temp": 0.00,
	"Bat_Status": 0.00,
	"Alarm_Status": 0.00,
	"Protection_Status": 0.00,
	"Fault_Status": 0.00,
	"Cell_Bal_State": 0.00,
	"Cum_Chrg_Capacity_High": 0.00,
	"Cum_Chrg_Capacity_Low": 0.00,
	"Cum_Dchrg_Capacity_High": 0.00,
	"Cum_Dchrg_Capacity_Low": 0.00,
	"Remain_Capacity": 0.00,
	"Component_Status": 0.00
}','2022-06-14 20:41:13.000' */

CREATE PROCEDURE [trans].[sp_insert_periodic_bb_data_test] 
(
@site_code varchar(10),
@controller_code varchar(10),
@data_json NVARCHAR(MAX),
@received_on varchar(30)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @MsgId INT, @Msg VARCHAR(250)
	BEGIN TRANSACTION
    BEGIN TRY
		Declare @ref_columns varchar(30),@site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime;
	  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);
	  SELECT @ref_columns= CAST(@gateway_id AS NVARCHAR)+REPLACE(REPLACE(REPLACE(REPLACE(@received_on, '-', ''),' ',''),':',''),'.','');

	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)

	  Declare @controller_id int
	  SELECT @controller_id = controller_id from [ems_shared].[mas].[fn_Get_Controller_ID](@site_code,@controller_code);
	  
	    DECLARE @maxVal INT
		SELECT @maxVal = ISNULL(max([s_no]),1) from [trans].[meter_data_bb_test]
				  
		DBCC CHECKIDENT('[trans].[meter_data_bb_test]', RESEED, @maxVal)

		if ISJSON(@data_json) = 1
				begin
	    INSERT INTO [trans].[meter_data_bb_test]
		(
			[ref_columns],[ref_gateway_code], [site_code], [controller_code], [cell1_v], [cell2_v], [cell3_v], [cell4_v], [cell5_v], [cell6_v], [cell7_v], 
			[cell8_v], [cell9_v], [cell10_v], [cell11_v], [cell12_v], [cell13_v], [cell14_v], [cell15_v], [cell16_v], 
			[cell_temp1], [cell_temp2], [cell_temp3], [cell_temp4], [tot_bat_pressure], [ccurrent], [nominal_capacity], 
			[act_tot_bat_capacity], [soc], [soh], [cell_max_v], [cell_min_v], [cell_max_temp], [cell_min_temp], 
			[bat_cycles], [ambient_temp], [pcb_temp], [bat_status], [alarm_status], [protection_status], [fault_status], 
			[cell_bal_state], [cum_chrg_capacity_high], [cum_chrg_capacity_low], [cum_dchrg_capacity_high], 
			[cum_dchrg_capacity_low], [remain_capacity], [component_status], [received_on])
		SELECT @ref_columns,@gateway_code,@site_code,@controller_code,[Cell1_V], [Cell2_V], [Cell3_V], [Cell4_V], [Cell5_V], [Cell6_V], [Cell7_V], 
				[Cell8_V], [Cell9_V], [Cell10_V], [Cell11_V], [Cell12_V], [Cell13_V], [Cell14_V], [Cell15_V], [Cell16_V], 
				[Cell_Temp1], [Cell_Temp2], [Cell_Temp3], [Cell_Temp4], [Tot_Bat_Pressure], [Current], [Nominal_Capacity], 
				[Act_Tot_Bat_Capacity], [Soc], [Soh], [Cell_Max_V], [Cell_Min_V], [Cell_Max_Temp], [Cell_Min_Temp], 
				[Bat_Cycles], [Ambient_Temp], [Pcb_Temp], [Bat_Status], [Alarm_Status], [Protection_Status], [Fault_Status], 
				[Cell_Bal_State], [Cum_Chrg_Capacity_High], [Cum_Chrg_Capacity_Low], [Cum_Dchrg_Capacity_High], 
				[Cum_Dchrg_Capacity_Low], [Remain_Capacity], [Component_Status],@received_on
		FROM OPENJSON(@data_json)
			 WITH ([Cell1_V] FLOAT, [Cell2_V] FLOAT, [Cell3_V] FLOAT, [Cell4_V] FLOAT, [Cell5_V] FLOAT, [Cell6_V] FLOAT, [Cell7_V] FLOAT, 
					[Cell8_V] FLOAT, [Cell9_V] FLOAT, [Cell10_V] FLOAT, [Cell11_V] FLOAT, [Cell12_V] FLOAT, [Cell13_V] FLOAT, [Cell14_V] FLOAT, 
					[Cell15_V] FLOAT, [Cell16_V] FLOAT, [Cell_Temp1] FLOAT, [Cell_Temp2] FLOAT, [Cell_Temp3] FLOAT, [Cell_Temp4] FLOAT, 
					[Tot_Bat_Pressure] FLOAT, [Current] FLOAT, [Nominal_Capacity] FLOAT, [Act_Tot_Bat_Capacity] FLOAT, [Soc] FLOAT, 
					[Soh] FLOAT, [Cell_Max_V] FLOAT, [Cell_Min_V] FLOAT, [Cell_Max_Temp] FLOAT, [Cell_Min_Temp] FLOAT, [Bat_Cycles] FLOAT, 
					[Ambient_Temp] FLOAT, [Pcb_Temp] FLOAT, [Bat_Status] FLOAT, [Alarm_Status] nvarchar(MAX) '$.Alarm_Status' AS JSON, [Protection_Status] nvarchar(MAX) '$.Protection_Status' AS JSON, 
					[Fault_Status] nvarchar(MAX) '$.Fault_Status' AS JSON, [Cell_Bal_State] nvarchar(MAX) '$.Cell_Bal_State' AS JSON, [Cum_Chrg_Capacity_High] FLOAT, [Cum_Chrg_Capacity_Low] FLOAT, 
					[Cum_Dchrg_Capacity_High] FLOAT, [Cum_Dchrg_Capacity_Low] FLOAT, [Remain_Capacity] FLOAT, [Component_Status] nvarchar(MAX) '$.Protection_Status' AS JSON)

		--UPDATE GATEWAY REF ID  
		  update [trans].[meter_data_bb_test] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		  site_id = @site_id, received_on_utc = @utcdatetime
		  where [ref_gateway] is null and [ref_gateway_code]= @gateway_code

		  --UPDATE CONTROLLER ID  
		  --Update [trans].[meter_data_bb_test]  set [ref_controller_id] = @controller_id  
		  --where [ref_controller_id] is null and [controller_code]= @controller_code  
  
		  --  Update Device Information site_device_id = 7 is bb_test
		  Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,@controller_code,7,@received_on

		SET @MsgId = 1
		SET @Msg = 'Successfully Inserted'
				end 
		else 
		begin	
		SET @MsgId = 2
		SET @Msg = 'Invalid Json Received'
	end
		    COMMIT TRANSACTION
	END TRY
     BEGIN CATCH
        IF (XACT_STATE() <> 0)
            BEGIN
                ROLLBACK TRANSACTION
            END

        SET @MsgId=ERROR_NUMBER()
		SET @Msg=ERROR_MESSAGE()
		-- SELECT @MsgId [Column1],@Msg [Column2]
     END CATCH

	 SELECT @MsgId [MsgId],@Msg [Msg]

END
