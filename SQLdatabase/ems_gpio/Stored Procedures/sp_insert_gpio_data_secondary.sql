/* EXEC [trans].[sp_insert_gpio_data_secondary] 'IN-1019564',N'{
        
         "Rtd1":30,
		 "Rtd2":32.4,
		 "Rtd3":0.0,
		 "Rtd4":3274.6,
		 "Volt1":11.8,
		 "Volt2":12.4,
		 "S_Rtd1":0,
		 "S_Rtd2":0,
		 "S_Rtd3":1,
		 "S_Rtd4":1,
		 "RS_Rtd1":0,
		 "RS_Rtd2":0,
		 "RS_Rtd3":1,
		 "RS_Rtd4":1,
		 "I1":1,
		 "I2":1,
		 "I3":1,
		 "I4":1,
		 "I5":1,
		 "I6":1,
		 "I7":0,
		 "I8":0,
		 "R1":0,
		 "R2":0,
		 "R3":0,
		 "R4":1,
		 "R5":1,
		 "R6":1,
		 "R7":1,
		 "R8":1,
		 "FileReceivedDate":"2025-04-10 10:17:00.742"}'
		 ,'2025-04-10 10:17:00.742'  */

		
CREATE PROCEDURE [trans].[sp_insert_gpio_data_secondary]
(
@site_code varchar(10),
@data_Json NVARCHAR(MAX),
@received_on varchar(25)
)
AS
BEGIN
SET NOCOUNT ON;
DECLARE @MsgId INT,@Msg VARCHAR(350)


  Declare @ref_columns varchar(30),@site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime,
  @logged_on datetime, @ref_cabin_count int, @site_device_id int = 2;

  BEGIN TRY
    BEGIN TRANSACTION
	  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);
	  SELECT @ref_cabin_count = ref_cabin_count from [ems_shared].[mas].[site_info] WITH(NOLOCK) WHERE site_id = @site_id;
	  SELECT @ref_columns= 
	  CAST(@gateway_id AS NVARCHAR)+
	  REPLACE(REPLACE(REPLACE(REPLACE(@received_on, '-', ''),' ',''),':',''),'.','');

	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)

	      INSERT INTO [trans].[gpio_data_secondary] 
		  ([ref_columns],[ref_gateway_code],[module_id],[module_status],

		   [m_rtd1],[m_rtd2],[m_rtd3],[m_rtd4],	   
		   [m_ip1],[m_ip2],[m_ip3],[m_ip4],[m_ip5],[m_ip6],[m_ip7],[m_ip8],
		   [m_r1],[m_r2],[m_r3],[m_r4],[m_r5],[m_r6],[m_r7],[m_r8],[received_on],[ref_gateway],[site_code],[site_id],[received_on_utc])
	      SELECT @ref_columns,@gateway_code,6,1,

		         Rtd1,Rtd2,Rtd3,Rtd4,
				 I1,I2,I3,I4,I5,I6,I7,I8,
				 R1,R2,R3,R4,R5,R6,R7,R8,

				 @received_on, @gateway_id, @site_code, @site_id, @utcdatetime
		  FROM OPENJSON(@data_Json)
		  WITH(
		
		   Rtd1 decimal(18,1),Rtd2 decimal(18,1),Rtd3 decimal(18,1),Rtd4 decimal(18,1),
		   I1 decimal(18,1),I2 decimal(18,1),I3 decimal(18,1),I4 decimal(18,1),I5 decimal(18,1),I6 decimal(18,1),I7 decimal(18,1),I8 decimal(18,1),
		   R1 decimal(18,1),R2 decimal(18,1),R3 decimal(18,1),R4 decimal(18,1),R5 decimal(18,1),R6 decimal(18,1),R7 decimal(18,1),R8 decimal(18,1)
		
		  )
		   DECLARE @InsertCount INT = @@ROWCOUNT;
		   --UPDATE GATEWAY REF ID  
		--  update [trans].[gpio_data_secondary] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		--  site_id = @site_id, received_on_utc = @utcdatetime
		--  where [ref_gateway] is null and [ref_gateway_code]= @gateway_code

		--  SELECT @logged_on = MAX(logged_on) FROM [trans].[gpio_data_secondary]	WITH(NOLOCK) WHERE site_code = @site_code;

		--IF (@ref_cabin_count = 2)
		--BEGIN
		--	 --  Update Device Information site_device_id = 2 is Sensor
		--	  Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,NULL,2,@logged_on
		--END		 

		IF (@ref_cabin_count = 2)
		BEGIN
			 -- step: 1️ Update Sensor device (site_device_id = 2)
			UPDATE msdm
		SET 
			received_on = GETDATE(),
			received_on_utc = GETUTCDATE(),
			site_power_device_id = CASE WHEN site_device_id = 6 THEN @site_device_id ELSE NULL END
		FROM [ems_shared].[mas].[site_device_mapping] AS msdm WITH(NOLOCK)
		WHERE msdm.site_device_id IN (@site_device_id,6)
			AND msdm.site_code = @site_code;
		
			-- step: 2️ Update Standard device (site_device_id = 6) — marks last active device
			--UPDATE msdm
			--SET 
			--	received_on = GETDATE(),
			--	received_on_utc = @utcdatetime,
			--	site_power_device_id = @site_device_id
			--FROM [ems_shared].[mas].[site_device_mapping] AS msdm WITH(NOLOCK)
			--WHERE msdm.site_device_id = 6
			--	AND msdm.site_code = @site_code;
		END


		 IF (XACT_STATE() = 1)
				 COMMIT TRANSACTION;
		   ELSE IF (XACT_STATE() = -1)
				ROLLBACK TRANSACTION;

        -- Success message
      If @InsertCount > 0
		BEGIN
        SET @MsgId = 1;
        SET @Msg = 'Successfully Inserted';
		END
		ELSE 
		BEGIN
		 set @MsgId  = -1;
		 SET @Msg = ISNULL(CAST(@site_code AS NVARCHAR(MAX)), '') + ISNULL(CAST(@data_Json AS NVARCHAR(MAX)), '') +
					ISNULL(CAST(@utcoffset AS NVARCHAR(MAX)), '') + 'Data not inserted';
		END

	     
			END TRY
			 BEGIN CATCH
				IF (XACT_STATE() <> 0)
					ROLLBACK TRANSACTION
					

				SET @MsgId = ISNULL(ERROR_NUMBER(), -1);
				SET @Msg = ISNULL(ERROR_MESSAGE(), 'Unknown Error');

			 END CATCH

	 SELECT @MsgId [MsgId],@Msg [Msg]
END
