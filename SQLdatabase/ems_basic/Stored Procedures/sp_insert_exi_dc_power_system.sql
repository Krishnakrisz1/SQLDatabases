-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
/* EXEC [exi_trans].[sp_insert_exi_dc_power_system] 'IN-1019558','CTR-000002',N'{
  "SysVoltage": "0.00",
  "SysStatus": "0",
  "SysCurrent": "0.0",
  "PreUnderVoltageThd": "46.0",
  "PreUnderVoltageHys": "0.5",
  "BattLVDVoltThd": "44.4",
  "BattLVDVoltHys": "7.2",
  "SysOverLoadSet": "230",
  "SysOverLoadRestore": "-10",
  "DCHighVoltSet": "58.0",
  "DCHighVoltRestore": "0.5",
  "BattCurrShuntVal": "300",
  "LoadCurrShuntVal": "300",
  "DcPowerLogic":"0",
  "EnableDgDc":"0",
  "EnableEbDc":"0",
  "EBCapacity":"17.00",
  "DGCapacity":"17.00",
  "DCEfficiency":"90"
  }','2023-06-14 20:41:13.000' */
CREATE PROCEDURE [exi_trans].[sp_insert_exi_dc_power_system] 
(
@site_code varchar(10),
@controller_code varchar(15),
@dc_Json NVARCHAR(MAX),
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

	  Declare @controller_id int
	  SELECT @controller_id = controller_id from [ems_shared].[mas].[fn_Get_Controller_ID](@site_code,@controller_code);
	  
	              DECLARE @maxVal INT
				  SELECT @maxVal = ISNULL(max([s_no]),1) from [exi_trans].[exi_dc_power_system] WITH(NOLOCK);
				  
				  DBCC CHECKIDENT('[exi_trans].[exi_dc_power_system]', RESEED, @maxVal)

	     INSERT INTO [exi_trans].[exi_dc_power_system]
		(
		[ref_gateway_code],[controller_code],[ref_gateway],[received_on_utc],[ref_controller_id],[site_id],[site_code],
		[sys_voltage],[sys_status],[sys_current],[pre_uvolt_thd],[pre_uvolt_hys],
		[battery_lvd_thd],[battery_lvd_hys],[sys_overload_set],[sys_overload_restore],[dc_high_volt_set],[dc_high_volt_restore],
		[battery_current_shunt_val],[load_current_shunt_val],[dc_power_logic],[enable_dg_dc],[enable_eb_dc],
		[eb_capacity],[dg_capacity],[dc_efficiency],[received_on])
		SELECT @gateway_code,@controller_code,@gateway_id,@utcdatetime,@controller_id,@site_id,@site_code,
		[SysVoltage],[SysStatus],[SysCurrent],[PreUnderVoltageThd],
		      [PreUnderVoltageHys],[BattLVDVoltThd],[BattLVDVoltHys],[SysOverLoadSet],[SysOverLoadRestore],
			  [DCHighVoltSet],[DCHighVoltRestore],[BattCurrShuntVal],[LoadCurrShuntVal],[DcPowerLogic],
			  [EnableDgDc],[EnableEbDc],[EBCapacity],[DGCapacity],[DCEfficiency],@received_on
		FROM OPENJSON(@dc_Json)
			 WITH ([SysVoltage] varchar(10),[SysStatus] varchar(2), [SysCurrent] varchar(10),
				   [PreUnderVoltageThd] varchar(10), [PreUnderVoltageHys] varchar(10),[BattLVDVoltThd] varchar(10),
				   [BattLVDVoltHys] varchar(10),[SysOverLoadSet] varchar(10),[SysOverLoadRestore] varchar(10),
				   [DCHighVoltSet] varchar(10),[DCHighVoltRestore] varchar(10),[BattCurrShuntVal] varchar(10),[LoadCurrShuntVal] varchar(10),
				   [DcPowerLogic] varchar(10),[EnableDgDc] varchar(10),[EnableEbDc] varchar(10),
				   [EBCapacity] varchar(20),[DGCapacity] varchar(20),[DCEfficiency] varchar(20))        		
		   
  ----UPDATE GATEWAY REF ID  
  --update [exi_trans].[exi_dc_power_system] set [ref_gateway]= @gateway_id,site_code = @site_code, 
  --site_id = @site_id, received_on_utc = @utcdatetime
  --where [ref_gateway] is null and [ref_gateway_code]= @gateway_code

  ----UPDATE CONTROLLER ID  
  --Update [exi_trans].[exi_dc_power_system]  set [ref_controller_id] = @controller_id  
  --where [ref_controller_id] is null and [controller_code]= @controller_code  

  --SELECT @logged_on = MAX(logged_on) FROM [ems_basic].[exi_trans].[exi_dc_power_system] WITH(NOLOCK) WHERE site_code = @site_code;

  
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

	-- step: 2️ Update Standard device (site_device_id = 6) — marks last active device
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
