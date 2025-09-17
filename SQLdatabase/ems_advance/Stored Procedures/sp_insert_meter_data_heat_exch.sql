/****** Object:  StoredProcedure [trans].[sp_insert_acmeter_data_heat_ex_data]    Script Date: 8/22/2023 10:28:33 AM ******/

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
/* EXEC [trans].[sp_insert_meter_data_heat_exch]  'EMS000102',N'{
	    "Internal_Fan_Speed_value":1846,
		"External_Fan_Speed_value":1758,
		"Return_Air_Temperature_value":27.5,
		"DC_power_voltage":51.3,
		"DC_power_Current":1.7,
		"Run_Time":35,
		"Power":87.21,
		"Slave_id":52,
		"Max_Temperature_Setting":30,
		"Internal_Fan_Max_Speed":2500,
		"Internal_Fan_Min_Speed":1300,
		"External_Fan_Max_Speed":2500,
		"External_Fan_Min_Speed":1500
		
}','2025-03-27 12:15:27.960' */
--select * from  [trans].[meter_data_heat_ex]

--select * from [ems_shared].mas.site_info

---select * from[trans].[meter_data_bb]
--DELETE FROM [trans].[meter_data_heat_ex] WHERE ref_columns=20220614204113000;
CREATE PROCEDURE [trans].[sp_insert_meter_data_heat_exch] 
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
	BEGIN TRY
	BEGIN TRANSACTION
		Declare @ref_columns varchar(30),@site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', 
		@utcdatetime datetime,@logged_on datetime, @site_device_id int = 8;
	  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);
	  SELECT @ref_columns= CAST(@gateway_id AS NVARCHAR)+REPLACE(REPLACE(REPLACE(REPLACE(@received_on, '-', ''),' ',''),':',''),'.','');

	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)

	    DECLARE @maxVal INT;
		SELECT @maxVal = ISNULL(max([s_no]),1) from [trans].[meter_data_heat_ex]
				  
		DBCC CHECKIDENT('[trans].[meter_data_heat_ex]', RESEED, @maxVal)

	    INSERT INTO [trans].[meter_data_heat_ex]
		(
					[ref_columns],[ref_gateway_code],[site_code],[ref_gateway],[site_id],[received_on_utc],
					[m_int_fan1_spd],[m_ext_fan1_spd],[m_rtn_air_temp],
					[m_dc_pow_volt],[m_dc_pow_curr],[runtime],[m_pow_watts],
					[slave_id],[max_temp_sett],[int_max_spd],[int_min_spd],[ext_max_spd],[ext_min_spd],[received_on]
		)


		SELECT @ref_columns,@gateway_code,@site_code,@gateway_id,@site_id,@utcdatetime,
		        Internal_Fan_Speed_value,External_Fan_Speed_value,Return_Air_Temperature_value,
		        DC_power_voltage,DC_power_Current,Run_Time,Power,
				Slave_id,Max_Temperature_Setting,Internal_Fan_Max_Speed,Internal_Fan_Min_Speed,External_Fan_Max_Speed,External_Fan_Min_Speed,@received_on



		FROM OPENJSON(@data_json)
			 WITH (Internal_Fan_Speed_value decimal(18,1),  External_Fan_Speed_value  decimal(18,1), Return_Air_Temperature_value  decimal(18,1),
			 DC_power_voltage  decimal(18,1), DC_power_Current decimal(18,1), Run_Time int, Power decimal(18,1), 
			 Slave_id int, Max_Temperature_Setting decimal(18,1), Internal_Fan_Max_Speed int, Internal_Fan_Min_Speed int, External_Fan_Max_Speed int, External_Fan_Min_Speed int)
        
		----UPDATE GATEWAY REF ID  
		--  update [trans].[meter_data_heat_ex] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		--  site_id = @site_id, received_on_utc = @utcdatetime
		--  where [ref_gateway] is null and [ref_gateway_code]= @gateway_code

		--  --UPDATE CONTROLLER ID  
		--  --Update [trans].[meter_data_bb]  set [ref_controller_id] = @controller_id  
		--  --where [ref_controller_id] is null and [controller_code]= @controller_code  
  
  --	SELECT @logged_on = MAX(logged_on) FROM [ems_advance].[trans].[meter_data_heat_ex] WITH(NOLOCK) WHERE site_code = @site_code;

		--  --  Update Device Information site_device_id = 3 is acmeeter
		--  Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,NULL,8,@logged_on

		 -- step: 1️ Update Heat Exchanger Device (site_device_id = 8)
		UPDATE msdm
		SET 
			received_on = GETDATE(),
			received_on_utc = GETUTCDATE(),
			site_power_device_id = CASE WHEN site_device_id = 6 THEN @site_device_id ELSE NULL END
		FROM [ems_shared].[mas].[site_device_mapping] AS msdm WITH(NOLOCK)
		WHERE msdm.site_device_id IN (@site_device_id,6)
			AND msdm.site_code = @site_code;

		---- step: 2️ Update Standard device (site_device_id = 6) — marks last active device
		--UPDATE msdm
		--SET 
		--	received_on = GETDATE(),
		--	received_on_utc = @utcdatetime,
		--	controller_code = NULL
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
