-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [trans].[sp_insert_periodic_dc_data]
(
@site_code varchar(10),
@data_Json NVARCHAR(MAX),
@received_on varchar(25)
)
AS
BEGIN


DECLARE @MsgId INT,@Msg VARCHAR(350)
BEGIN TRY
     BEGIN TRAN

	  Declare @site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime;
	  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset);


	        INSERT INTO [trans].[meter_data_dc]
			(
			 [ref_columns],[ref_gateway_code],[moule_id],[module_status],
			 [m_v1],[m_v2],[m_v3],[m_v4],[m_i1],[m_i2],[m_i3],[m_i4],[m_i5],[m_i6],[m_i7],
			 [m_w1],[m_w2],[m_w3],[m_w4],[m_w5],[m_w6],[m_w7],
			 [m_kwh_1p],[m_kwh_1n],[m_kwh_2p],[m_kwh_2n],[m_kwh_3p],[m_kwh_3n],
			 [m_kwh_4p],[m_kwh_4n],[m_kwh_5p],[m_kwh_5n],[m_kwh_6p],[m_kwh_6n],[m_kwh_7p],[m_kwh_7n],
			 [m_rhr_1],[m_rhr_2],[m_rhr_3],[m_rhr_4],[m_rhr_5],[m_rhr_6],[m_rhr_7],
			 [m_ws_1],[m_ws_2],[m_ws_3],[m_ws_4],[m_ws_5],[m_ws_6],[m_ws_7],[received_on]
			)

			SELECT CAST(@gateway_id AS NVARCHAR)+ReceivedOn,@gateway_code,2,1,
			       Volt1,Volt2,Volt3,Volt4,Curr1,Curr2,Curr3,Curr4,Curr5,Curr6,Curr7,
				   Watt1,Watt2,Watt3,Watt4,Watt5,Watt6,Watt7,
				   Kwh1P,Kwh1N,Kwh2P,Kwh2N,Kwh3P,Kwh3N,Kwh4P,Kwh4N,Kwh5P,
				   Kwh5N,Kwh6P,Kwh6N,Kwh7P,Kwh7N,
				   Rhr1,Rhr2,Rhr3,Rhr4,Rhr5,Rhr6,Rhr7,
				   W1Sign,W2Sign,W3Sign,W4Sign,W5Sign,W6Sign,W7Sign,FileReceivedDate
			FROM OPENJSON(@data_Json)

			WITH(
			 ReceivedOn varchar(25),
			 Volt1 decimal(18,1),Volt2 decimal(18,1),Volt3 decimal(18,1),Volt4 decimal(18,1),
			 Curr1 decimal(18,1),Curr2 decimal(18,1),Curr3 decimal(18,1),Curr4 decimal(18,1),
			 Curr5 decimal(18,1),Curr6 decimal(18,1),Curr7 decimal(18,1),
			 Watt1 decimal(18,1),Watt2 decimal(18,1),Watt3 decimal(18,1),Watt4 decimal(18,1),
			 Watt5 decimal(18,1),Watt6 decimal(18,1),Watt7 decimal(18,1),
			 Kwh1P int,Kwh1N int,Kwh2P int,Kwh2N int,Kwh3P int,Kwh3N int,Kwh4P int,Kwh4N int,
			 Kwh5P int,Kwh5N int,Kwh6P int,Kwh6N int,Kwh7P int,Kwh7N int,
			 Rhr1 int,Rhr2 int,Rhr3 int,Rhr4 int,Rhr5 int,Rhr6 int,Rhr7 int,
			 W1Sign int,W2Sign int,W3Sign int,W4Sign int,W5Sign int,W6Sign int,W7Sign int,
			 FileReceivedDate datetime
			 )

			   --UPDATE GATEWAY REF ID  
		  update [trans].[meter_data_dc] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		  site_id = @site_id, received_on_utc = @utcdatetime
		  where [ref_gateway] is null and [ref_gateway_code]= @gateway_code
	
		  --  Update Device Information site_device_id = 1 is consider as Grid
		  Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,NULL,1,@received_on

	        SET @MsgId = 1
			SET @Msg = 'Successfully Inserted'
				 COMMIT TRAN
				END TRY
				BEGIN CATCH
							ROLLBACK TRAN
							SET @MsgId = ERROR_LINE()
							SET @Msg = ERROR_MESSAGE()
				END CATCH
				SELECT @MsgId as [MsgId],@Msg as [Msg]

	 SELECT @MsgId [MsgId],@Msg [Msg]
END
