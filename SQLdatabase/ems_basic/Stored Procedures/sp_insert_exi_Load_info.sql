
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
/* EXEC [exi_trans].[sp_insert_exi_Load_info] 'IN-1019565','IN-1019565_2',N'{
	"TotalLoadPathCount": "1",
	"TotalLoadCurrent": "57.8",
	"CriticalLoadCurrent": "",
	"NonCriticalLoadCurrent": "",
	"LoadEntry": [{
		"LoadIndex": "1",
		"LoadStatus": "0",
		"LoadVolt": "54.06",
		"LoadCurrent": "57.8",
		"LoadOperator": "57.8",
		"LoadLVDVoltThd": "46.0",
		"LoadLVDVoltRestoreHys": "50.0",
		"LoadKwh": "1868.6"
	}],
	"Load1Status": "0",
	"Load1Current": "57.6",
	"Load1Operator": "",
	"LLVD1VoltThd": "46.0",
	"LLVD1VoltRestoreHys": "4.0",
	"Load1Kwh": "1868.6",
	"Load1Volt": "54.06",
	"Load2Status": "0",
	"Load2Current": "0.0",
	"Load2Operator": "",
	"LLVD2VoltThd": "46.0",
	"LLVD2VoltRestoreHys": "4.0",
	"Load2Kwh": "0.0",
	"Load2Volt": "54.06",
	"Load3Status": "0",
	"Load3Current": "0.0",
	"Load3Operator": "",
	"LLVD3VoltThd": "46.0",
	"LLVD3VoltRestoreHys": "4.0",
	"Load3Kwh": "0.0",
	"Load3Volt": "54.06",
	"Load4Status": "0",
	"Load4Current": "0.0",
	"Load4Operator": "",
	"LLVD4VoltThd": "46.0",
	"LLVD4VoltRestoreHys": "4.0",
	"Load4Kwh": "0.0",
	"Load4Volt": "54.06",
	"LoadLVDCount": "1",
	"TotDCPowerOutput": "3.1",
	"LoadVoltAfterContactor": ""
}','2025-05-28 11:01:24.000' */
CREATE PROCEDURE [exi_trans].[sp_insert_exi_Load_info] 
(
@site_code varchar(10),
@controller_code varchar(15),
@load_Json NVARCHAR(MAX),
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

	  Declare @site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime,
	  @logged_on datetime, @site_device_id int = 3;
	  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)

	  Declare @controller_id int;
	  SELECT @controller_id = controller_id from [ems_shared].[mas].[fn_Get_Controller_ID] (@site_code,@controller_code);
	  
	    DECLARE @maxVal INT;
		SELECT @maxVal = ISNULL(max([s_no]),1) from [exi_trans].[exi_load_info] WITH(NOLOCK);
				  
		DBCC CHECKIDENT('[exi_trans].[exi_load_info]', RESEED, @maxVal)

	    INSERT INTO [exi_trans].[exi_load_info]
		(
		[ref_gateway_code],[controller_code],[ref_gateway],[received_on_utc],[ref_controller_id],[site_id],[site_code],
		[tot_load_path_count],[tot_load_curr],[critic_load_curr],[non_critic_load_curr],
		[load1_status],[load1_curr],[load1_operator],[llvd1_volt_thd],[llvd1_volt_hys],[load1_kwh],[load1_volt],
		[load2_status],[load2_curr],[load2_operator],[llvd2_volt_thd],[llvd2_volt_hys],[load2_kwh],[load2_volt],
		[load3_status],[load3_curr],[load3_operator],[llvd3_volt_thd],[llvd3_volt_hys],[load3_kwh],[load3_volt],
		[load4_status],[load4_curr],[load4_operator],[llvd4_volt_thd],[llvd4_volt_hys],[load4_kwh],[load4_volt],
		[load_lvd_count],[tot_dc_power_output],[load_volt_aft_contact],[received_on]
		)
		SELECT @gateway_code, @controller_code,@gateway_id,@utcdatetime,@controller_id,@site_id,@site_code,
		[TotalLoadPathCount],[TotalLoadCurrent],[CriticalLoadCurrent],[NonCriticalLoadCurrent],
		       [Load1Status],[Load1Current],[Load1Operator],[LLVD1VoltThd],[LLVD1VoltRestoreHys],[Load1Kwh],[Load1Volt],
			   [Load2Status],[Load2Current],[Load2Operator],[LLVD2VoltThd],[LLVD2VoltRestoreHys],[Load2Kwh],[Load2Volt],
			   [Load3Status],[Load3Current],[Load3Operator],[LLVD3VoltThd],[LLVD3VoltRestoreHys],[Load3Kwh],[Load3Volt],
			   [Load4Status],[Load4Current],[Load4Operator],[LLVD4VoltThd],[LLVD4VoltRestoreHys],[Load4Kwh],[Load4Volt],
			   [LoadLVDCount],[TotDCPowerOutput],[LoadVoltAfterContactor],@received_on
		FROM OPENJSON(@load_Json)
			 WITH ([TotalLoadPathCount] varchar(20),[TotalLoadCurrent] varchar(20),[CriticalLoadCurrent] varchar(20),[NonCriticalLoadCurrent] varchar(20),
			       [Load1Status] varchar(20),[Load1Current] varchar(20),[Load1Operator] varchar(20),
				   [LLVD1VoltThd] varchar(20),[LLVD1VoltRestoreHys] varchar(20),[Load1Kwh] varchar(20),[Load1Volt] varchar(20),
			       [Load2Status] varchar(20),[Load2Current] varchar(20),[Load2Operator] varchar(20),
				   [LLVD2VoltThd] varchar(20),[LLVD2VoltRestoreHys] varchar(20),[Load2Kwh] varchar(20),[Load2Volt] varchar(20),
				   [Load3Status] varchar(20),[Load3Current] varchar(20),[Load3Operator] varchar(20),
				   [LLVD3VoltThd] varchar(20),[LLVD3VoltRestoreHys] varchar(20),[Load3Kwh] varchar(20),[Load3Volt] varchar(20),
				   [Load4Status] varchar(20),[Load4Current] varchar(20),[Load4Operator] varchar(20),
				   [LLVD4VoltThd] varchar(20),[LLVD4VoltRestoreHys] varchar(20),[Load4Kwh] varchar(20),[Load4Volt] varchar(20),
				   [LoadLVDCount] varchar(20),[TotDCPowerOutput] varchar(20),[LoadVoltAfterContactor] varchar(20))
		

		DECLARE @loadId INT = SCOPE_IDENTITY();

		INSERT INTO [exi_trans].[exi_load_entry_info] 
		(
		[load_sno],[load_idx],[load_status],[load_volt],[load_curr],[load_operator],[load_lvd_volt_thd],[load_lvd_volt_hys],[load_kwh],[site_code],[site_id],[received_on_utc]
		)
		SELECT @loadId,[LoadIndex],[LoadStatus],[LoadVolt],[LoadCurrent],[LoadOperator],
		       [LoadLVDVoltThd],[LoadLVDVoltRestoreHys],[LoadKwh],@site_code,@site_id,@utcdatetime
		FROM OPENJSON(@load_Json,'$.LoadEntry')
		WITH (
			[LoadIndex] VARCHAR(10),
			[LoadStatus] VARCHAR(20),
			[LoadVolt] VARCHAR(20),
			[LoadCurrent] VARCHAR(20),
			[LoadOperator] VARCHAR(20),
			[LoadLVDVoltThd] VARCHAR(20),
			[LoadLVDVoltRestoreHys] VARCHAR(20),
			[LoadKwh] VARCHAR(20)
		);
			
	  ----UPDATE GATEWAY REF ID  
	  --update [exi_trans].[exi_load_info] set [ref_gateway]= @gateway_id,site_code = @site_code, 
	  --site_id = @site_id, received_on_utc = @utcdatetime
	  --where [ref_gateway] is null and [ref_gateway_code]= @gateway_code

	  ----UPDATE CONTROLLER ID  
	  --Update [exi_trans].[exi_load_info]  set [ref_controller_id] = @controller_id  
	  --where [ref_controller_id] is null and [controller_code]= @controller_code  
  
  	--SELECT @logged_on = MAX(logged_on) FROM [ems_basic].[exi_trans].[exi_load_info] WITH(NOLOCK) WHERE site_code = @site_code;

  
	  ----  Update Device Information site_device_id = 3 is Rectifier
	  --Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,@controller_code,3,@logged_on

	  -- step: 1️ Update Rectifier Device (site_device_id = 3)
		UPDATE msdm
		SET 
			received_on = GETDATE(),
			received_on_utc = GETUTCDATE(),
			site_power_device_id = @site_device_id,
			controller_code = CASE WHEN site_device_id = @site_device_id THEN @controller_code END,
			controller_id = CASE WHEN site_device_id = @site_device_id THEN @controller_id END
		FROM [ems_shared].[mas].[site_device_mapping] AS msdm WITH(NOLOCK)
		WHERE msdm.site_device_id IN (@site_device_id,6)
			AND msdm.site_code = @site_code;

	---- step: 2️ Update Standard device (site_device_id = 6) — marks last active device
	--UPDATE msdm
	--SET 
	--	received_on = GETDATE(),
	--	received_on_utc = @utcdatetime,
	--	site_power_device_id = @site_device_id,
	--	controller_code = @controller_code
	--FROM [ems_shared].[mas].[site_device_mapping] AS msdm WITH(NOLOCK)
	--WHERE msdm.site_device_id = 6
	--	AND msdm.site_code = @site_code;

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
