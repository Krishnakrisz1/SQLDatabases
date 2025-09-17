-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
/* EXEC [exi_trans].[sp_insert_exi_slave_unit_info] 'IN-1019561','IN-1019561','{"DcIfRequired":"1",
		"DcIfStatus":"0",
		"DcSwVer":"D62010323660165",
		"HvlvRequired":"0",
		"HvlvStatus":"0",
		"HvlvSwVer":"",
		"AcIfRequired":"0",
		"AcIfStatus":"0",
		"AcSwVer":"",
		"DgbcRequired":"0",
		"DgbcIfStatus":"0",
		"DgbcSwVer":"",
		"Pfc1Required":"0",
		"Pfc1Status":"0",
		"Pfc1SwVer":"",
		"Pfc2Required":"0",
		"Pfc2Status":"0",
		"Pfc2SwVer":""}'
		,'2025-01-27 10:20:13.000' */


CREATE PROCEDURE [exi_trans].[sp_insert_exi_slave_unit_info] 
(
@site_code varchar(10),
@controller_code varchar(15),
@slave_Json NVARCHAR(MAX),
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

	  Declare @controller_id int
	  SELECT @controller_id = controller_id from [ems_shared].[mas].[fn_Get_Controller_ID](@site_code,@controller_code);
	  
	    DECLARE @maxVal INT
		SELECT @maxVal = ISNULL(max([s_no]),1) from [exi_trans].[exi_slave_unit_info]
				  
		DBCC CHECKIDENT('[exi_trans].[exi_slave_unit_info]', RESEED, @maxVal)

	    INSERT INTO [exi_trans].[exi_slave_unit_info]
		(
		[ref_gateway_code],[controller_code],[ref_gateway],[received_on_utc],[ref_controller_id],[site_id],[site_code],
		[dc_required],[dc_status],[dc_sw_version],[hvlv_required],[hvlv_status],[hvlv_sw_version],
		[ac_required],[ac_status],[ac_sw_version],[dgbc_required],[dgbc_status],[dgbc_sw_version],
		[pfc1_required],[pfc1_status],[pfc1_sw_version],[pfc2_required],[pfc2_status],[pfc2_sw_version],[received_on])
		SELECT @gateway_code,@controller_code,@gateway_id,@utcdatetime,@controller_id,@site_id,@site_code,
		       [DcIfRequired],[DcIfStatus],[DcSwVer],[HvlvRequired],[HvlvStatus],[HvlvSwVer],
			   [AcIfRequired],[AcIfStatus],[AcSwVer],[DgbcRequired],[DgbcIfStatus],[DgbcSwVer],
			   [Pfc1Required],[Pfc1Status],[Pfc1SwVer],[Pfc2Required],[Pfc2Status],[Pfc2SwVer],
			   @received_on
		FROM OPENJSON(@slave_Json)
			 WITH ([DcIfRequired] varchar(20),[DcIfStatus] varchar(20),[DcSwVer] varchar(30),[HvlvRequired] varchar(30),
				   [HvlvStatus] varchar(20),[HvlvSwVer] varchar(20),[AcIfRequired] varchar(20),[AcIfStatus] varchar(20),[AcSwVer] varchar(20),
				   [DgbcRequired] varchar(20),[DgbcIfStatus] varchar(20),[DgbcSwVer] varchar(20),
				   [Pfc1Required] varchar(20),[Pfc1Status] varchar(20),[Pfc1SwVer] varchar(20),
				   [Pfc2Required] varchar(20),[Pfc2Status] varchar(20),[Pfc2SwVer] varchar(20)
				   )
        
		--  --UPDATE GATEWAY REF ID  
		--  update [exi_trans].[exi_slave_unit_info] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		--  site_id = @site_id, received_on_utc = @utcdatetime
		--  where [ref_gateway] is null and [ref_gateway_code]= @gateway_code

		--  --UPDATE CONTROLLER ID  
		--  Update [exi_trans].[exi_slave_unit_info]  set [ref_controller_id] = @controller_id  
		--  where [ref_controller_id] is null and [controller_code]= @controller_code  
  
  --SELECT @logged_on = MAX(logged_on) FROM [ems_basic].[exi_trans].[exi_slave_unit_info]  WITH (NOLOCK) WHERE site_code = @site_code;

  
		--  --  Update Device Information site_device_id = 3 is Rectifier
		--  Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,@controller_code,3,@logged_on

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
