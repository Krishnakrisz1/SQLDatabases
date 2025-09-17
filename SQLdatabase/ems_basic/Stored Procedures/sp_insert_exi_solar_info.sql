-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
/* EXEC [exi_trans].[sp_insert_exi_solar_info] 'IN-1019558','CTR-000002',N'{
	"ChargerCount": "Solar not Configured",
	"ActiveRectifer": "Solar not Configured",
	"TotRecCurrent": "Solar not Configured",
	"CummPower": "Solar not Configured",
	"CummRhrs": "Solar not Configured",
	"SolarEntry": [{
			"RecIndex": "1",
			"RecSerialNo": "Solar not Configured",
			"RecStatus": "0",
			"RecInputVolt": "Solar not Configured",
			"RecInputCurrent": "Solar not Configured",
			"RecInputPower": "Solar not Configured",
			"Kwh": "Solar not Configured",
			"RecRuntime": "Solar not Configured",
			"RecOutputVolt": "Solar not Configured",
			"RecOutputCurrent": "Solar not Configured",
			"RecTempRise": "Solar not Configured"
		},
		{
			"RecIndex": "2",
			"RecSerialNo": "Solar not Configured",
			"RecStatus": "0",
			"RecInputVolt": "Solar not Configured",
			"RecInputCurrent": "Solar not Configured",
			"RecInputPower": "Solar not Configured",
			"Kwh": "Solar not Configured",
			"RecRuntime": "Solar not Configured",
			"RecOutputVolt": "Solar not Configured",
			"RecOutputCurrent": "Solar not Configured",
			"RecTempRise": "Solar not Configured"
		}
	],
	"RecCurrentLimit": "Solar not Configured",
	"OverVolt": "Solar not Configured",
	"UnderVolt": "Solar not Configured",
	"HighCutOffThd": "Solar not Configured",
	"HighCutOffHys": "Solar not Configured",
	"LowCutOffThd": "Solar not Configured",
	"LowCutOffHys": "Solar not Configured",
	"LowCurrentThd": "Solar not Configured",
	"LowCurrentAlarmTime": "Solar not Configured",
	"ConfigSolar": "Solar not Configured",
	"FaultySolarCount": "Solar not Configured",
	"SolarCummOutPower": "Solar not Configured",
	"SolarToRecDiffVoltage": "Solar not Configured"
}','2022-05-05 19:36:24.000' */
CREATE PROCEDURE [exi_trans].[sp_insert_exi_solar_info] 
(
@site_code varchar(10),
@controller_code varchar(15),
@solar_Json NVARCHAR(MAX),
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

	  Declare @site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime,@logged_on datetime;
	  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)

	  Declare @controller_id int
	  SELECT @controller_id = controller_id from [ems_shared].[mas].[fn_Get_Controller_ID](@site_code,@controller_code);
	  
	    DECLARE @maxVal INT
		SELECT @maxVal = ISNULL(max([s_no]),1) from [exi_trans].[exi_solar_info]
				  
		DBCC CHECKIDENT('[exi_trans].[exi_solar_info]', RESEED, @maxVal)

	    INSERT INTO [exi_trans].[exi_solar_info]
		(
		[ref_gateway_code],[controller_code],[charger_count],[active_rectifier],[total_rec_curr],[cum_power],[cum_rhrs],[rec_curr_limit],
		[over_volt],[under_volt],[high_cutoff_thd],[high_cutoff_hys],[low_cutoff_thd],[low_cutoff_hys],
		[low_curr_thd],[low_curr_alarm_time],[config_solar],[faulty_solar_count],[cumm_out_power],[diff_volt],[received_on]
		)
		SELECT @gateway_code, @controller_code,[ChargerCount],[ActiveRectifer],[TotRecCurrent],
		       [CummPower],[CummRhrs],[RecCurrentLimit],[OverVolt],[UnderVolt],
			   [HighCutOffThd],[HighCutOffHys],[LowCutOffThd],[LowCutOffHys],[LowCurrentThd],
			   [LowCurrentAlarmTime],[ConfigSolar],[FaultySolarCount],[SolarCummOutPower],[SolarToRecDiffVoltage],@received_on
		FROM OPENJSON(@solar_Json)
			 WITH ([ChargerCount] varchar(20),[ActiveRectifer] varchar(20),[TotRecCurrent] varchar(20),
			       [CummPower] varchar(20),[CummRhrs] varchar(20),[RecCurrentLimit] varchar(20),
			       [OverVolt] varchar(20),[UnderVolt] varchar(20),
				   [HighCutOffThd] varchar(20),[HighCutOffHys] varchar(20),[LowCutOffThd] varchar(20),
				   [LowCutOffHys] varchar(20),[LowCurrentThd] varchar(20),
				   [LowCurrentAlarmTime] varchar(20),[ConfigSolar] varchar(20),
				   [FaultySolarCount] varchar(20),[SolarCummOutPower] varchar(20),[SolarToRecDiffVoltage] varchar(20))
		

		DECLARE @solarId INT = SCOPE_IDENTITY();

		INSERT INTO [exi_trans].[exi_solar_entry_info]
		(
		[solar_sno],[rec_index],[rec_serial_no],[rec_status],[rec_input_volt],[rec_input_curr],[rec_input_power],
		[rec_kwh],[rec_run_time],[rec_output_volt],[rec_output_curr],[rec_temp_rise]
		)
		SELECT @solarId,[RecIndex],[RecSerialNo],[RecStatus],[RecInputVolt],[RecInputCurrent],[RecInputPower],[Kwh],[RecRuntime],
		       [RecOutputVolt],[RecOutputCurrent],[RecTempRise]
		FROM OPENJSON(@solar_Json,'$.SolarEntry')
		WITH (
			[RecIndex] VARCHAR(10),
			[RecSerialNo] VARCHAR(20),
			[RecStatus] VARCHAR(20),
			[RecInputVolt] VARCHAR(20),
			[RecInputCurrent] VARCHAR(20),
			[RecInputPower] VARCHAR(20),
			[Kwh] VARCHAR(20),
			[RecRuntime] VARCHAR(20),
			[RecOutputVolt] VARCHAR(20),
			[RecOutputCurrent] VARCHAR(20),
			[RecTempRise] VARCHAR(20)
		);

		  --UPDATE GATEWAY REF ID  
		  update [exi_trans].[exi_solar_info] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		  site_id = @site_id, received_on_utc = @utcdatetime
		  where [ref_gateway] is null and [ref_gateway_code]= @gateway_code

		  --UPDATE CONTROLLER ID  
		  Update [exi_trans].[exi_solar_info]  set [ref_controller_id] = @controller_id  
		  where [ref_controller_id] is null and [controller_code]= @controller_code    
  
  SELECT @logged_on = MAX(logged_on) FROM [ems_basic].[exi_trans].[exi_solar_info] WITH(NOLOCK) WHERE site_code = @site_code;


		  --  Update Device Information site_device_id = 3 is Rectifier
		  Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,@controller_code,3,@logged_on

		SET @MsgId = 1
		SET @Msg = 'Successfully Inserted'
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
