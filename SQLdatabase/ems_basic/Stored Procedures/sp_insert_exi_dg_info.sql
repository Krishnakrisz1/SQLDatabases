-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
/* EXEC [exi_trans].[sp_insert_exi_dg_info] 'IN-1019558','CTR-000002',N'{
	"DgFuel": "0",
	"DgEnergy": "0.00",
	"DgRunHrs": "0.00",
	"DgPowerTotal": "0.0",
	"DgPowerPh1": "0.0",
	"DgPowerPh2": "0.0",
	"DgPowerPh3": "0.0",
	"EbEnergy": "0.00",
	"EbPowerTotal": "0.0",
	"EbPowerPh1": "0.0",
	"EbPowerPh2": "0.0",
	"EbPowerPh3": "0.0",
	"DgFuncSOCEnabled": "0",
	"DgFuncStartSOC": "40",
	"DgFuncStopSOC": "95",
	"DgFuncVoltEnabled": "0",
	"DgFuncStartVolt": "47.0",
	"DgFuncStoptVolt": "54.0",
	"DgDriveONDelay": "60",
	"DgDriveOFFDelay": "60",
	"DgRunTimeOut": "4",
	"DgManualStart": "0"
}','2022-06-14 18:36:13.000' */
CREATE PROCEDURE [exi_trans].[sp_insert_exi_dg_info] 
(
@site_code varchar(10),
@controller_code varchar(15),
@dg_Json NVARCHAR(MAX),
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

	  Declare @site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime, @logged_on datetime;
	  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)

	  Declare @controller_id int
	  SELECT @controller_id = controller_id from [ems_shared].[mas].[fn_Get_Controller_ID](@site_code,@controller_code);
	  

	    DECLARE @maxVal INT
		SELECT @maxVal = ISNULL(max([s_no]),1) from [exi_trans].[exi_dg_info]
				  
		DBCC CHECKIDENT('[exi_trans].[exi_dg_info]', RESEED, @maxVal)

	    INSERT INTO [exi_trans].[exi_dg_info]
		(
		[ref_gateway_code],[controller_code],[dg_fuel],[dg_energy],[dg_run_hrs],[total_dg_power],[ph1_dg_power],[ph2_dg_power],[ph3_dg_power],
		[eb_energy],[total_eb_power],[ph1_eb_power],[ph2_eb_power],[ph3_eb_power],[dg_fun_soc_enable],[dg_fun_start_soc],[dg_fun_stop_soc],
		[dg_fun_volt_enable],[dg_fun_start_volt],[dg_fun_stop_volt],[dg_drive_on_delay],[dg_drive_off_delay],[dg_run_time_out],
		[dg_manual_start],[received_on])
		SELECT @gateway_code,@controller_code,[DgFuel],[DgEnergy],[DgRunHrs],[DgPowerTotal],
		       [DgPowerPh1],[DgPowerPh2],[DgPowerPh3],[EbEnergy],[EbPowerTotal],
			   [EbPowerPh1],[EbPowerPh2],[EbPowerPh3],[DgFuncSOCEnabled],[DgFuncStartSOC],[DgFuncStopSOC],
			   [DgFuncVoltEnabled],[DgFuncStartVolt],[DgFuncStoptVolt],
			   [DgDriveONDelay],[DgDriveOFFDelay],[DgRunTimeOut],[DgManualStart],@received_on
		FROM OPENJSON(@dg_Json)
			 WITH ([DgFuel] varchar(20),[DgEnergy] varchar(20),[DgRunHrs] varchar(20),
				   [DgPowerTotal] varchar(20), [DgPowerPh1] varchar(20),[DgPowerPh2] varchar(20),[DgPowerPh3] varchar(20),
				   [EbEnergy] varchar(20),[EbPowerTotal] varchar(20),[EbPowerPh1] varchar(20),[EbPowerPh2] varchar(20),[EbPowerPh3] varchar(20),
				   [DgFuncSOCEnabled] varchar(20),[DgFuncStartSOC] varchar(20),[DgFuncStopSOC] varchar(20),[DgFuncVoltEnabled] varchar(20),
				   [DgFuncStartVolt] varchar(20),[DgFuncStoptVolt] varchar(20),[DgDriveONDelay] varchar(20),[DgDriveOFFDelay] varchar(20),
				   [DgRunTimeOut] varchar(20),[DgManualStart] varchar(20))
        
		  --UPDATE GATEWAY REF ID  
		  update [exi_trans].[exi_dg_info] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		  site_id = @site_id, received_on_utc = @utcdatetime
		  where [ref_gateway] is null and [ref_gateway_code]= @gateway_code

		  --UPDATE CONTROLLER ID  
		  Update [exi_trans].[exi_dg_info]  set [ref_controller_id] = @controller_id  
		  where [ref_controller_id] is null and [controller_code]= @controller_code  
  
  SELECT @logged_on = MAX(logged_on) FROM [ems_basic].[exi_trans].[exi_dg_info] WITH(NOLOCK) WHERE site_code = @site_code;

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
