-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
-- EXEC [trans].[sp_insert_periodic_fuel_data] 'ems0000001',N'{"ReceivedOn":"20230113124658490","CurrentFuelLevel":98.83,"Vibration":0.0,"FileReceivedDate":"2023-01-13 12:46:58.490"}','2023-01-13 12:46:58.490'
CREATE PROCEDURE [trans].[sp_insert_periodic_fuel_data]
(
@site_code varchar(10),
@data_Json NVARCHAR(MAX),
@received_on varchar(25)
)
AS
BEGIN
SET NOCOUNT ON;
DECLARE @MsgId INT,@Msg VARCHAR(350)
BEGIN TRY
    BEGIN TRANSACTION

		  Declare @site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime;
		  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
		  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

		  if(Isnull(@utcoffset,'') = '')
			set @utcoffset = '+08:00';
	     
		  INSERT INTO [trans].[meter_data_fuel]
		  ([ref_columns],[ref_gateway_code],[moule_id],[module_status],[m_fuel],[m_vibration])
	      SELECT CAST(@gateway_id AS NVARCHAR)+ReceivedOn,@gateway_code,99,1,CurrentFuelLevel,Vibration
		  FROM OPENJSON(@data_Json)
		  WITH(
		   ReceivedOn varchar(25),
		   CurrentFuelLevel decimal(18,2),Vibration decimal(18,2),
		   FileReceivedDate datetime
		  )

		   --UPDATE GATEWAY REF ID  
		  update [trans].[meter_data_fuel] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		  site_id = @site_id, received_on_utc = @utcdatetime
		  where [ref_gateway] is null and [ref_gateway_code]= @gateway_code
	
		  --  Update Device Information site_device_id = 4 is DG
		  Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,NULL,2,@received_on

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
