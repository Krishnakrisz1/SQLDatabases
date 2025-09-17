-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
/* EXEC [exi_trans].[sp_insert_exi_statistics_info] 'IN-1019558','CTR-000002',N'{
      "BattChargeCounter": "21",
      "BattCummChargeAH": "31.9",
      "BattCummDisChargeAH": "0.0",
      "BattDisChargeCounter": "23",
      "BattCummChargePower": "1449.5",
      "BattCummChargeTime": "638.3",
      "BattCummDisChargePower": "0.0",
      "BattCummDisChargeTime": "0.0",
      "Op1CummPower": "1868.6",
      "Op1Curr": "57.8",
      "Op2Curr": "0.0",
      "Op3Curr": "0.0",
      "Op4Curr": "0.0",
      "Op2CummPower": "0.0",
      "Op3CummPower": "0.0",
      "Op4CummPower": "0.0",
      "EbCummKwh": "2543.7",
      "EbCummRhrs": "638.3",
      "DgCummKwh": "0.0",
      "DgCummRhrs": "0.0"
    }','2022-05-04 13:51:36.000' */
CREATE PROCEDURE [exi_trans].[sp_insert_exi_statistics_info] 
(
@site_code varchar(10),
@controller_code varchar(15),
@statistics_Json NVARCHAR(MAX),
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
	  @logged_on datetime,@site_device_id int = 3;
	  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)

	  Declare @controller_id int;
	  SELECT @controller_id = controller_id from [ems_shared].[mas].[fn_Get_Controller_ID](@site_code,@controller_code);
	  
	    DECLARE @maxVal INT;
		SELECT @maxVal = ISNULL(max([s_no]),1) from [exi_trans].[exi_statistics_info] WITH(NOLOCK);
		
		DBCC CHECKIDENT('[exi_trans].[exi_statistics_info]', RESEED, @maxVal)

	    INSERT INTO [exi_trans].[exi_statistics_info]
		(
		[ref_gateway_code],[controller_code],[ref_gateway],[received_on_utc],[ref_controller_id],[site_id],[site_code],
		[batt_chg_counter],[batt_cum_chg_ah],[batt_cum_dischg_ah],[batt_dischg_counter],
		[batt_cum_chg_power],[batt_cum_chg_time],[batt_cum_dischg_power],[batt_cum_dischg_time],
		[op1_cum_power],[op1_current],[op2_current],[op3_current],[op4_current],[op2_cum_power],
		[op3_cum_power],[op4_cum_power],[eb_cum_kwh],[eb_cum_rhrs],[dg_cum_kwh],[dg_cum_rhrs],[received_on])
		SELECT @gateway_code,@controller_code,@gateway_id,@utcdatetime,@controller_id,@site_id,@site_code,
		[BattChargeCounter],[BattCummChargeAH],[BattCummDisChargeAH],
		       [BattDisChargeCounter],[BattCummChargePower],[BattCummChargeTime],
			   [BattCummDisChargePower],[BattCummDisChargeTime],[Op1CummPower],[Op1Curr],[Op2Curr],[Op3Curr],[Op4Curr],
			   [Op2CummPower],[Op3CummPower],[Op4CummPower],[EbCummKwh],[EbCummRhrs],[DgCummKwh],[DgCummRhrs],@received_on
		FROM OPENJSON(@statistics_Json)
			 WITH ([BattChargeCounter] varchar(20),[BattCummChargeAH] varchar(20),[BattCummDisChargeAH] varchar(20),
			 [BattDisChargeCounter] varchar(20),[BattCummChargePower] varchar(20), [BattCummChargeTime] varchar(20),
			 [BattCummDisChargePower] varchar(20),[BattCummDisChargeTime] varchar(20),
				   [Op1CummPower] varchar(20),[Op1Curr] varchar(20),[Op2Curr] varchar(20),
				   [Op3Curr] varchar(20),[Op4Curr] varchar(20),
				   [Op2CummPower] varchar(20),[Op3CummPower] varchar(20),
				   [Op4CummPower] varchar(20),[EbCummKwh] varchar(20),
				   [EbCummRhrs] varchar(20),[DgCummKwh] varchar(20),[DgCummRhrs] varchar(20))
		
		 ----UPDATE GATEWAY REF ID  
		 -- update [exi_trans].[exi_statistics_info] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		 -- site_id = @site_id, received_on_utc = @utcdatetime
		 -- where [ref_gateway] is null and [ref_gateway_code]= @gateway_code

		 -- --UPDATE CONTROLLER ID  
		 -- Update [exi_trans].[exi_statistics_info]  set [ref_controller_id] = @controller_id  
		 -- where [ref_controller_id] is null and [controller_code]= @controller_code  
               
			--  --  Update Device Information site_device_id = 3 is Rectifier
			--	 SELECT @logged_on = MAX(logged_on) FROM [ems_basic].[exi_trans].[exi_statistics_info] WITH(NOLOCK) WHERE site_code = @site_code;
			--	  Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,@controller_code,3,@logged_on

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
		--received_on = GETDATE(),
		--received_on_utc = @utcdatetime,
		--site_power_device_id = @site_device_id,
		--controller_code = @controller_code
		--FROM [ems_shared].[mas].[site_device_mapping] AS msdm WITH(NOLOCK)
		--WHERE msdm.site_device_id = 6
		--AND msdm.site_code = @site_code;
		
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
