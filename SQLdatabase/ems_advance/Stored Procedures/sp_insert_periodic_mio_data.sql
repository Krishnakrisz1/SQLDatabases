/* EXEC [trans].[sp_insert_periodic_mio_data] 'IN-1019564',N'{
        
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
		 "I3":1.0,
		 "I4":1,
		 "I5":1,
		 "I6":1,
		 "I7":0.8,
		 "I8":4.30,
		 "R1":0,
		 "R2":0,
		 "R3":0,
		 "R4":1,
		 "R5":1,
		 "R6":1,
		 "R7":1,
		 "R8":1,
		 "FileReceivedDate":"2024-01-23 16:50:00.742"}'
		 ,'2024-01-23 16:50:00.742'  */

		 --select * from  [trans].[meter_data_mio] where [received_on]='2024-01-18 11:32:19.884'
CREATE PROCEDURE [trans].[sp_insert_periodic_mio_data]
(
@site_code varchar(10),
@data_Json NVARCHAR(MAX),
@received_on varchar(25)
)
AS
BEGIN
SET NOCOUNT ON;
DECLARE @MsgId INT,@Msg VARCHAR(350)


	 --Declare @site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime;
  --SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
  --from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

  --if(Isnull(@utcoffset,'') = '')
  --  set @utcoffset = '+08:00';


  Declare @ref_columns varchar(30),@site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime, @logged_on datetime;

  BEGIN TRY
    BEGIN TRANSACTION
	  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);
	  SELECT @ref_columns= 
	  --CAST(@gateway_id AS NVARCHAR)+
	  REPLACE(REPLACE(REPLACE(REPLACE(@received_on, '-', ''),' ',''),':',''),'.','');

	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)

	      INSERT INTO [trans].[meter_data_mio] 
		  ([ref_columns],[ref_gateway_code],[moule_id],[module_status],

		   [m_rtd1],[m_rtd2],[m_rtd3],[m_rtd4],[m_batt_volt1],[m_batt_volt2],
		   [m_rtd1_status],[m_rtd2_status],[m_rtd3_status],[m_rtd4_status],
		   [m_rtd1_range],[m_rtd2_range],[m_rtd3_range],[m_rtd4_range],
		   [m_ip1],[m_ip2],[m_ip3],[m_ip4],[m_ip5],[m_ip6],[m_ip7],[m_ip8],
		   [m_r1],[m_r2],[m_r3],[m_r4],[m_r5],[m_r6],[m_r7],[m_r8],[received_on])
	      SELECT @ref_columns,@gateway_code,6,1,

		         Rtd1,Rtd2,Rtd3,Rtd4,Volt1,Volt2,
				 S_Rtd1,S_Rtd2,S_Rtd3,S_Rtd4,
				 RS_Rtd1,RS_Rtd2,RS_Rtd3,RS_Rtd4,
				 I1,I2,I3,I4,I5,I6,I7,I8,
				 R1,R2,R3,R4,R5,R6,R7,R8,

				 @received_on
		  FROM OPENJSON(@data_Json)
		  WITH(
		
		   Rtd1 decimal(18,1),Rtd2 decimal(18,1),Rtd3 decimal(18,1),Rtd4 decimal(18,1),
		   Volt1 decimal(18,1),Volt2 decimal(18,1),
		   S_Rtd1 decimal(18,1),S_Rtd2 decimal(18,1),S_Rtd3 decimal(18,1),S_Rtd4 decimal(18,1),
		   RS_Rtd1 decimal(18,1),RS_Rtd2 decimal(18,1),RS_Rtd3 decimal(18,1),RS_Rtd4 decimal(18,1),
		   I1 decimal(18,1),I2 decimal(18,1),I3 decimal(18,1),I4 decimal(18,1),I5 decimal(18,1),I6 decimal(18,1),I7 decimal(18,1),I8 decimal(18,1),
		   R1 decimal(18,1),R2 decimal(18,1),R3 decimal(18,1),R4 decimal(18,1),R5 decimal(18,1),R6 decimal(18,1),R7 decimal(18,1),R8 decimal(18,1)
		
		  )

		   --UPDATE GATEWAY REF ID  
		  update [trans].[meter_data_mio] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		  site_id = @site_id, received_on_utc = @utcdatetime
		  where [ref_gateway] is null and [ref_gateway_code]= @gateway_code

		  SELECT @logged_on = MAX(logged_on) FROM [ems_advance].[trans].[meter_data_mio] WITH(NOLOCK) WHERE site_code = @site_code;

	
		  --  Update Device Information site_device_id = 2 is Sensor
		  Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,NULL,2,@logged_on

		 IF (XACT_STATE() = 1)
				 COMMIT TRANSACTION;
		   ELSE IF (XACT_STATE() = -1)
				ROLLBACK TRANSACTION;

        -- Success message
        SET @MsgId = 1;
        SET @Msg = 'Successfully Inserted';

	     
			END TRY
			 BEGIN CATCH
				IF (XACT_STATE() <> 0)
					ROLLBACK TRANSACTION
					

				SET @MsgId = ISNULL(ERROR_NUMBER(), -1);
				SET @Msg = ISNULL(ERROR_MESSAGE(), 'Unknown Error');

			 END CATCH

	 SELECT @MsgId [MsgId],@Msg [Msg]
END
