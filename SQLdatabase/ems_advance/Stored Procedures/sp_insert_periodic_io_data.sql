-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>

--select * from [trans].[meter_data_mio]
--select * from [trans].[meter_data_io] where 
-- =============================================
 /*  EXEC [trans].[sp_insert_periodic_io_data] 'EMS000013',N'{
		"Rtd1":0.0,
		"Rtd2":0.0,
		"Rtd3":0.0,
		"Rtd4":0.0,
		"Volt1":0.0,
		"Volt2":0.0,
		"S_Rtd1":0.0,
		"S_Rtd2":0.0,
		"S_Rtd3":257.0,
		"S_Rtd4":0.0,
		"I1":1.0,
		"I2":1.0,
		"I3":1.0,
		"I4":1.0,
		"I5":1.0,
		"I6":1.0,
		"I7":1.0,
		"I8":1.0,
		"R1":0.0,
		"R2":0.0,
		"R3":0.0,
		"R4":0.0,
		"R5":0.0,
		"R6":0.0,
		"R7":0.0,
		"R8":0.0}',
'2024-01-13 11:26:42.099' */

CREATE PROCEDURE [trans].[sp_insert_periodic_io_data]
(
@site_code varchar(10),
@data_Json NVARCHAR(MAX),
@received_on varchar(25)
)
AS
BEGIN
SET NOCOUNT ON;
DECLARE @MsgId INT,@Msg VARCHAR(350)


Declare @ref_columns varchar(30),@site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime , @logged_on datetime;
BEGIN TRY
   BEGIN TRANSACTION
	  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code) ;
	  SELECT @ref_columns= REPLACE(REPLACE(REPLACE(REPLACE(@received_on, '-', ''),' ',''),':',''),'.','');
	  --CAST(@gateway_id AS NVARCHAR)+
	  

	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)

	       
		   INSERT INTO [trans].[meter_data_io]
		   ([ref_columns],[ref_gateway_code],[moule_id],[module_status],
		    [m_rtd1],[m_rtd2],[m_rtd3],[m_rtd4],[m_rfcard_no],
			[m_proc_val1],[m_proc_val2],[m_proc_val3],[m_proc_val4],
			[m_ip1],[m_ip2],[m_ip3],[m_ip4],[m_ip5],[m_ip6],[m_ip7],[m_ip8],
			[m_ip9],[m_ip10],[m_ip11],[m_ip12],[m_ip13],[m_ip14],[m_ip15],[m_ip16],
			[m_r1],[m_r2],[m_r3],[m_r4],[m_r5],[m_r6],[m_r7],[m_r8],
			[m_r9],[m_r10],[m_r11],[m_r12],[m_r13],[m_r14],[m_r15],[m_r16],
			received_on)
	        SELECT @ref_columns,@gateway_code,4,1,
					Rtd1,Rtd2,Rtd3,Rtd4,RfNo,ProcVal1,ProcVal2,ProcVal3,ProcVal4,
					I1,I2,I3,I4,I5,I6,I7,I8,I9,I10,I11,I12,I13,I14,I15,I16,
					R1,R2,R3,R4,R5,R6,R7,R8,
					R9,R10,R11,R12,R13,R14,R15,R16,
					@received_on
		    FROM OPENJSON(@data_Json)
		    WITH(
			ReceivedOn varchar(25),
		    Rtd1 decimal(18,1),Rtd2 decimal(18,1),Rtd3 decimal(18,1),Rtd4 decimal(18,1),
			RfNo decimal,ProcVal1 decimal(18,1),ProcVal2 decimal(18,1),ProcVal3 decimal(18,1),ProcVal4 decimal(18,1),
			I1 decimal,I2 decimal,I3 decimal,I4 decimal,I5 decimal,I6 decimal,I7 decimal,I8 decimal,
			I9 decimal,I10 decimal,I11 decimal,I12 decimal,I13 decimal,I14 decimal,I15 decimal,I16 decimal,
			R1 decimal,R2 decimal,R3 decimal,R4 decimal,R5 decimal,R6 decimal,R7 decimal,R8 decimal,
			R9 decimal,R10 decimal,R11 decimal,R12 decimal,R13 decimal,R14 decimal,R15 decimal,R16 decimal,
			FileReceivedDate datetime
		    )

		  --UPDATE GATEWAY REF ID  
		  update [trans].[meter_data_io] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		  site_id = @site_id, received_on_utc = @utcdatetime
		  where [ref_gateway] is null and [ref_gateway_code]= @gateway_code 
		  

		  	SELECT @logged_on = MAX(logged_on) FROM [ems_advance].[trans].[meter_data_io] WITH(NOLOCK) WHERE site_code = @site_code;


		  --  Update Device Information site_device_id = 2 is Sensor
		  Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,NULL,2,@logged_on


	      IF (XACT_STATE() = 1)
				 COMMIT TRANSACTION;
		   ELSE IF (XACT_STATE() = -1)
				ROLLBACK TRANSACTION;


	        SET @MsgId = 1
			SET @Msg = 'Successfully Inserted'
			
			END TRY
			 BEGIN CATCH
				 IF (XACT_STATE() <> 0)
					ROLLBACK TRANSACTION
					

				SET @MsgId = ISNULL(ERROR_NUMBER(), -1);
				SET @Msg = ISNULL(ERROR_MESSAGE(), 'Unknown Error');
				-- SELECT @MsgId [Column1],@Msg [Column2]
			 END CATCH

	 SELECT @MsgId [MsgId],@Msg [Msg]
END
