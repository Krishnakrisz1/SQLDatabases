-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
/* EXEC [exi_trans].[sp_insert_exi_system_info] 'IN-1019558','CTR-000002',N'{
  "SysModel": "M1000",
  "SysCode": "NTLAB001",
  "SysSWVersion": "34.10.03",
  "SysBaseSWVersion": "34.10.03",
  "SysBootSWVersion": "34.14.01",
  "SysConfigSWVersion": "00.00",
  "SysControllerReset": "0",
  "SysDate": "",
  "SysTime": null
}','2022-06-14 20:41:13.000' */
CREATE PROCEDURE [exi_trans].[sp_insert_exi_system_info] 
(
@site_code varchar(10),
@controller_code varchar(15),
@sysInfo_Json NVARCHAR(MAX),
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
		SELECT @maxVal = ISNULL(max([s_no]),1) from [exi_trans].[exi_sys_info]  WITH(NOLOCK);
		
		DBCC CHECKIDENT('[exi_trans].[exi_sys_info]', RESEED, @maxVal)

	     INSERT INTO [exi_trans].[exi_sys_info]
		(
		[ref_gateway_code],[controller_code],[ref_gateway],[received_on_utc],[ref_controller_id],[site_id],[site_code],
		[sys_model],[sys_code],[sys_sw_version],[sys_base_version],[sys_boot_version],
		[sys_config_version],[sys_controller_reset],[sys_date],[sys_time],[received_on])
		SELECT @gateway_code,@controller_code,@gateway_id,@utcdatetime,@controller_id,@site_id,@site_code,
		[SysModel],[SysCode],[SysSWVersion],[SysBaseSWVersion],[SysBootSWVersion],[SysConfigSWVersion],
			   [SysControllerReset],[SysDate],[SysTime],@received_on
		FROM OPENJSON(@sysInfo_Json)
			 WITH ([SysModel] varchar(20),[SysCode] varchar(20), [SysSWVersion] varchar(20),
				   [SysBaseSWVersion] varchar(20), [SysBootSWVersion] varchar(20),[SysConfigSWVersion] varchar(20),
				   [SysControllerReset] varchar(2),[SysDate] varchar(30),[SysTime] varchar(20))        

		 ----UPDATE GATEWAY REF ID  
		 -- update [exi_trans].[exi_sys_info] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		 -- site_id = @site_id, received_on_utc = @utcdatetime
		 -- where [ref_gateway] is null and [ref_gateway_code]= @gateway_code
		
		 -- --UPDATE CONTROLLER ID  
		 -- Update [exi_trans].[exi_sys_info]  set [ref_controller_id] = @controller_id  
		 -- where [ref_controller_id] is null and [controller_code]= @controller_code    

		 -- SELECT @logged_on = MAX(logged_on) FROM [ems_basic].[exi_trans].[exi_sys_info] WITH(NOLOCK) WHERE site_code = @site_code;

		  
		 -- --  Update Device Information site_device_id = 3 is Rectifier
		 -- Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,@controller_code,3,@logged_on
		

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
