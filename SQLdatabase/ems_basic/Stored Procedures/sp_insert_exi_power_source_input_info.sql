-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
/* EXEC [exi_trans].[sp_insert_exi_power_source_input_info] 'IN-1019558','CTR-000002',N'{
      "ACPhaseType": "1",
      "Ph1Volt": "231",
      "Ph2Volt": "238",
      "Ph3Volt": "234",
      "Ph1Curr": "6.4",
      "Ph2Curr": "7.4",
      "Ph3Curr": "4.2",
      "GridNeutralCurr": "",
      "Ph1Freq": "49.9",
      "Ph2Freq": "50.0",
      "Ph3Freq": "49.8",
      "AcVoltHighWarnThd": "270",
      "AcVoltHighWarnHys": "-10",
      "AcVoltLowWarnThd": "150",
      "AcVoltLowWarnHys": "10",
      "AcVoltHighCutOffThd": "300",
      "AcVoltHighCutOffHys": "-10",
      "AcVoltLowCutOffThd": "90",
      "AcVoltLowCutOffHys": "10"
    }','2022-06-15 13:47:43.000' */
CREATE PROCEDURE [exi_trans].[sp_insert_exi_power_source_input_info] 
(
@site_code varchar(10),
@controller_code varchar(15),
@psInput_Json NVARCHAR(MAX),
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
	  SELECT @controller_id = controller_id from [ems_shared].[mas].[fn_Get_Controller_ID](@site_code,@controller_code);
	  
	    DECLARE @maxVal INT;
		SELECT @maxVal = ISNULL(max([s_no]),1) from [exi_trans].[exi_ps_input_info] WITH(NOLOCK);
		
		DBCC CHECKIDENT('[exi_trans].[exi_ps_input_info]', RESEED, @maxVal)

	    INSERT INTO [exi_trans].[exi_ps_input_info]
		(
		[ref_gateway_code],[controller_code],[ref_gateway],[received_on_utc],[ref_controller_id],[site_id],[site_code],
		[ac_phase_type],[phase1_volt],[phase2_volt],[phase3_volt],
		[phase1_curr],[phase2_curr],[phase3_curr],[grid_neutral_curr],[phase1_freq],[phase2_freq],[phase3_freq],
		[ac_high_volt_thd],[ac_high_volt_hys],[ac_low_volt_thd],[ac_low_volt_hys],
		[ac_volt_high_cutoff_thd],[ac_volt_high_cutoff_hys],[ac_volt_low_cutoff_thd],[ac_volt_low_cutoff_hys],[received_on])
		SELECT @gateway_code,@controller_code,@gateway_id,@utcdatetime,@controller_id,@site_id,@site_code,
		[ACPhaseType],[Ph1Volt],[Ph2Volt],[Ph3Volt],
		       [Ph1Curr],[Ph2Curr],[Ph3Curr],[GridNeutralCurr],[Ph1Freq],[Ph2Freq],[Ph3Freq],
			   [AcVoltHighWarnThd],[AcVoltHighWarnHys],[AcVoltLowWarnThd],[AcVoltLowWarnHys],
			   [AcVoltHighCutOffThd],[AcVoltHighCutOffHys],[AcVoltLowCutOffThd],[AcVoltLowCutOffHys],@received_on
		FROM OPENJSON(@psInput_Json)
			 WITH ([ACPhaseType] varchar(10),[Ph1Volt] varchar(20),[Ph2Volt] varchar(20),[Ph3Volt] varchar(20),
				   [Ph1Curr] varchar(20), [Ph2Curr] varchar(20),[Ph3Curr] varchar(20),[GridNeutralCurr] varchar(20),
				   [Ph1Freq] varchar(20),[Ph2Freq] varchar(20),[Ph3Freq] varchar(20),
				   [AcVoltHighWarnThd] varchar(20),[AcVoltHighWarnHys] varchar(20),
				   [AcVoltLowWarnThd] varchar(20),[AcVoltLowWarnHys] varchar(20),
				   [AcVoltHighCutOffThd] varchar(20),[AcVoltHighCutOffHys] varchar(20),
				   [AcVoltLowCutOffThd] varchar(20),[AcVoltLowCutOffHys] varchar(20))
		
		  ----UPDATE GATEWAY REF ID  
		  --update [exi_trans].[exi_ps_input_info] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		  --site_id = @site_id, received_on_utc = @utcdatetime
		  --where [ref_gateway] is null and [ref_gateway_code]= @gateway_code
		
		  ----UPDATE CONTROLLER ID  
		  --Update [exi_trans].[exi_ps_input_info]  set [ref_controller_id] = @controller_id  
		  --where [ref_controller_id] is null and [controller_code]= @controller_code  
		  
		  --SELECT @logged_on = MAX(logged_on) FROM [ems_basic].[exi_trans].[exi_ps_input_info] WITH(NOLOCK) WHERE site_code = @site_code;

		  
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
