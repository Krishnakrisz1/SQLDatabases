/****** Object:  StoredProcedure [trans].[sp_insert_acmeter_data_fuel_data]    Script Date: 8/22/2023 10:28:33 AM ******/

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
/* EXEC [trans].[sp_insert_BTCharger_data] 'IN-1019565',N'{
	    "Battery_Voltage":25.6,
		"Charging_Status":1,
		"Mains_Failure":0,
		"Charging_Failure":0,
		"Battery_Undervoltage_Warning":0
		
		
}','2025-06-03 13:49:20.742' */
CREATE PROCEDURE [trans].[sp_insert_BTCharger_data] 
(
@site_code varchar(10),
--@controller_code varchar(10),
@data_json NVARCHAR(MAX),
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
		Declare @ref_columns varchar(30),@site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00',
		@utcdatetime datetime,@logged_on datetime, @site_device_id int = 12;
	  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);
	  SELECT @ref_columns= CAST(@gateway_id AS NVARCHAR)+REPLACE(REPLACE(REPLACE(REPLACE(@received_on, '-', ''),' ',''),':',''),'.','');

	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)

	  --Declare @controller_id int
	  --SELECT @controller_id = controller_id from [ems_shared].[mas].[fn_Get_Controller_ID](@site_code,@controller_code);
	  
	    DECLARE @maxVal INT
		SELECT @maxVal = ISNULL(max([s_no]),1) from [trans].[meter_data_BTCharger]
				  
		DBCC CHECKIDENT('[trans].[meter_data_BTCharger]', RESEED, @maxVal)

	    INSERT INTO [trans].[meter_data_BTCharger]
		(
					[ref_columns],[ref_gateway_code],[site_code],[module_id],[module_status],[site_id],[ref_gateway],[received_on_utc],
					[Battery_Voltage],[Charging_Status],[Mains_Failure],[Charging_Failure],[Battery_Undervoltage_Warning],
					[received_on]
		)


		SELECT @ref_columns,@gateway_code,@site_code,12,1,@site_id,@gateway_id,@utcdatetime,

		       Battery_Voltage,Charging_Status,Mains_Failure,Charging_Failure,Battery_Undervoltage_Warning,
			   @received_on
			  -- (CAST(B_PhaseCTReversal AS INT))
			   --(CONVERT(INT, B_PhaseCTReversal))
		FROM OPENJSON(@data_json)
			 WITH (Battery_Voltage decimal(18,2),  Charging_Status  int,  Mains_Failure  bit, Charging_Failure bit, Battery_Undervoltage_Warning bit)
        
		----UPDATE GATEWAY REF ID  
		--  update [trans].[meter_data_BTCharger] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		--  site_id = @site_id, received_on_utc = @utcdatetime
		--  where [ref_gateway] is null and [ref_gateway_code]= @gateway_code

		--  --UPDATE CONTROLLER ID  
		--  --Update [trans].[meter_data_bb]  set [ref_controller_id] = @controller_id  
		--  --where [ref_controller_id] is null and [controller_code]= @controller_code  
  
  	--SELECT  @logged_on = MAX(logged_on) FROM [ems_advance].[trans].[meter_data_BTCharger] WITH(NOLOCK) WHERE site_code = @site_code;


		 -- --  Update Device Information site_device_id = 3 is acmeeter
		 -- Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,NULL,12,@logged_on


		   -- step: 1️ Update Genset Battery device (site_device_id = 12)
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
			--	site_power_device_id = @site_device_id,
			--	controller_code = NULL
			--FROM [ems_shared].[mas].[site_device_mapping] AS msdm WITH(NOLOCK)
			--WHERE msdm.site_device_id = 6
			--  AND msdm.site_code = @site_code;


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
