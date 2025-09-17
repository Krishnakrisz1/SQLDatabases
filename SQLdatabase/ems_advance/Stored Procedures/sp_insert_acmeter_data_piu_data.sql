/****** Object:  StoredProcedure [trans].[sp_insert_acmeter_data_piu_data]    Script Date: 8/22/2023 10:28:33 AM ******/

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
/* EXEC [trans].[sp_insert_acmeter_data_piu_data] 'IN-1019565',N'{
	   "R_Voltage":0,     
	   "Y_Voltage":238,     
	   "B_Voltage":0,     
	   "AveragePhasevoltage":10,     
	   "RY_Voltage":20,     
	   "YB_Voltage":20,     
	   "BR_Voltage":20,     
	   "AverageLinevoltage":10,     
	   "R_Current":0,     
	   "Y_Current":7.7,     
	   "B_Current":0,     
	   "AverageCurrent":50,     
	   "R_KVA":10,     
	   "Y_KVA":10,     
	   "B_KVA":10,     
	   "TotalKVA":10,     
	   "R_Kw":10,     
	   "Y_Kw":10,     
	   "B_Kw":10,     
	   "TotalKw":144.486969,     
	   "R_Kvar":20,     
	   "Y_Kvar":20,     
	   "B_Kvar":20,     
	   "TotalKvar":30,     
	   "R_PF":20,     
	   "Y_PF":20,     
	   "B_PF":20,     
	   "TotalPF":0.9,     
	   "Frequency":10,     
	   "EBKwh":32989,     
	   "EBKvah":10,     
	   "EBLagKvarh":10,     
	   "EBLeadKvarh":10,     
	   "DGKwh":10,     
	   "DGKvah":10,     
	   "DGLagKvarh":10,     
	   "DGLeadKvarh":10,     
	   "EBRunhour":23872,     
	   "EBDownHours":0,     
	   "DGRunhour":21657,     
	   "No_ofVolt_Failinterrupts_DGStartCounter":10,     
	   "RPM":10,     
	   "RVoltageTHD":10,     
	   "YVoltageTHD":10,     
	   "BVoltageTHD":10,     
	   "RCurrentTHD":10,     
	   "YCurrentTHD":10,     
	   "BCurrentTHD":10,     
	   "PTSequence":10,     
	   "R_PhaseCTReversal":10,     
	   "Y_PhaseCTReversal":10,     
	   "B_PhaseCTReversal":10.00,     
	   "TowerCurrent":0,     
	   "PerimeterCurrent":10,     
	   "BatteryVoltage1":10,     
	   "BatteryVoltage2":10,     
	   "IOInput1":10,     
	   "IOInput2":10,     
	   "FuelTemperature":0,     
	   "FuelLevelMSB":0,     
	   "FuelLevelLSB":0,     
	   "Bat_Volt1_ADdata":0,     
	   "Bat_Volt2_ADdata":0,     
	   "Eb_Dg_running_status":1.0,     
	   "Meter_Serial_Number":"1234",     
	   "Product_Model_Number":"234552",     
	   "Firmware_version":"1.0",     
	   "CT_primary":1,     
	   "PT_ratio_primary":1.0,     
	   "CT_secondary":1,     
	   "PT_ratio_secondary":1.0,     
	   "Manufact_date":"0.0",     
	   "high_volt_alarm":0,     
	   "slave_ID":0.0,     
	   "modbus_timer":44.0,     
	   "phase_high_volt_val":110,     
	   "power_reset_timer":50,     
	   "cumm_data":200,     
	   "baud_rate":9600,     
	   "parity":"7789"
		
}','2025-09-11 14:20:00.742' */
--select * from  [trans].[meter_data_piu] ORDER BY s_no desc

--select * from [ems_shared].mas.site_info




---select * from[trans].[meter_data_piu] order by s_no desc
--DELETE FROM [trans].[meter_data_piu] WHERE ref_columns=20220614204113000;
CREATE PROCEDURE [trans].[sp_insert_acmeter_data_piu_data] 
(
@site_code varchar(64),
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
		DECLARE @slave_ID INT, @modbus_timer INT;
		
		SELECT 
			@slave_ID = slave_ID,
			@modbus_timer = modbus_timer
		FROM OPENJSON(@data_json)
		WITH (
			slave_ID  decimal(18,1),
			modbus_timer  decimal(18,1)
		);

		IF (@slave_ID IN (20,21,22,23,24,25,26,27,28,29,42,43,44,45,46,47,48,49,50,51) 
		 OR @modbus_timer IN (20,21,22,23,24,25,26,27,28,29,42,43,44,45,46,47,48,49,50,51))
		BEGIN
			Declare @ref_columns varchar(30),@site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00',
			@utcdatetime datetime,@logged_on datetime, @logged_on1 datetime, @m_rtd1 decimal(18,1) = NULL , @m_rtd2 decimal(18,1) = NULL,  @m_fuel decimal(18,2),
			
			@start_time DATETIME = DATEADD(MINUTE, -5, @received_on), @end_time   DATETIME = DATEADD(MINUTE, 5, @received_on);
			  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
			  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);
			  
			  SELECT @ref_columns= CAST(@gateway_id AS NVARCHAR) + REPLACE(REPLACE(REPLACE(REPLACE(@received_on, '-', ''),' ',''),':',''),'.','');

				if(Isnull(@utcoffset,'') = '')
					set @utcoffset = '+08:00';

				Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)

			  --Declare @controller_id int
			  --SELECT @controller_id = controller_id from [ems_shared].[mas].[fn_Get_Controller_ID](@site_code,@controller_code);
			  DECLARE @InsertedData TABLE (
					slave_ID DECIMAL(10,0),
					modbus_timer DECIMAL(10,0),
					Eb_Dg_running_status DECIMAL(10,0),
					logged_on DATETIME
				);
				DECLARE @inserted_slave_id INT;
				DECLARE @inserted_modbus_timer INT;
				DECLARE @inserted_logged_on DATETIME;
				DECLARE @insert_running_status INT;
	  
				IF @slave_ID IN (22,23,24,25,44,45,46,47) OR @modbus_timer IN (22,23,24,25,44,45,46,47)
				BEGIN
					SELECT TOP 1 @m_rtd1 = m_rtd1, @m_rtd2 = m_rtd2
					FROM [ems_gpio].[trans].[gpio_data_primary]
					WHERE site_id = @site_id
					  AND logged_on BETWEEN @start_time AND @end_time;
				END
				ELSE IF @slave_ID IN (26,27,28,29,48,49,50,51) OR @modbus_timer IN (26,27,28,29,48,49,50,51)
				BEGIN
					SELECT TOP 1 @m_rtd1 = m_rtd1
					FROM [ems_gpio].[trans].[gpio_data_secondary]
					WHERE site_id = @site_id
					  AND logged_on BETWEEN @start_time AND @end_time;
				END
				print @m_rtd1
				print @m_rtd2
				DECLARE @maxVal INT
				SELECT @maxVal = ISNULL(max([s_no]),1) from [trans].[meter_data_piu] with(nolock)
				  
				DBCC CHECKIDENT('[trans].[meter_data_piu]', RESEED, @maxVal)

				INSERT INTO [trans].[meter_data_piu]
				(
							[ref_columns],[ref_gateway_code],[site_code],[moule_id],[module_status],[site_id],[ref_gateway],[received_on_utc],[m_rtd1],[m_rtd2],

							[m_rv],[m_yv],[m_bv],[m_avg_ph_v],[m_ry_v],[m_yb_v],[m_br_v],[m_avg_li_v],[m_ri],[m_yi],
							[m_bi],[m_avg_ph_i],[m_rkva],[m_ykva],[m_bkva],[m_tot_kva],[m_rkw],[m_ykw],[m_bkw],[m_tot_kw],
							[m_rkvar],[m_ykvar],[m_bkvar],[m_tot_kvar],[m_rpf],[m_ypf],[m_bpf],[m_tot_pf],[m_freq],[m_eb_kwh],
							[m_eb_kvah],[m_eb_lag_kvarh],[m_eb_lead_kvarh],[m_dg_kwh],[m_dg_kvah],[m_dg_lag_kvarh],[m_dg_lead_kvarh],[m_eb_run_hr],[m_eb_down_hr],[m_dg_run_hr],
							[m_fail_int],[m_rpm],[m_rv_thd],[m_yv_thd],[m_bv_thd],[m_ri_thd],[m_yi_thd],[m_bi_thd],[m_pt_seq],[m_r_ct_rev],
							[m_y_ct_rev],[m_b_ct_rev],[m_tower_curr],[m_peri_curr],[m_batt_v1],[m_batt_v2],[m_io_ip1],[m_io_ip2],[m_io_ip3],[m_fuel_temp],
							[m_fuel_msb],[m_fuel_lsb],[m_batt_v1_ad],[m_batt_v2_ad],[Eb_Dg_running_status],[Meter_Serial_Number],[Product_Model_Number],[Firmware_version],[CT_primary],[PT_ratio_primary],
							[CT_secondary],[PT_ratio_secondary],[Manufact_date],[high_volt_alarm],[slave_ID],[modbus_timer],[phase_high_volt_val],[power_reset_timer],
							[cumm_data],[baud_rate],[parity],
							[received_on]
				)

				OUTPUT inserted.slave_ID, inserted.modbus_timer,inserted.Eb_Dg_running_status,inserted.logged_on 
					INTO @InsertedData(slave_ID, modbus_timer,Eb_Dg_running_status ,logged_on)
				SELECT @ref_columns,@gateway_code,@site_code,3,1,@site_id,@gateway_id,@utcdatetime,@m_rtd1,@m_rtd2,

					   R_Voltage,Y_Voltage,B_Voltage,AveragePhasevoltage,RY_Voltage,YB_Voltage,BR_Voltage,AverageLinevoltage,R_Current,Y_Current,
					   B_Current,AverageCurrent,R_KVA,Y_KVA,B_KVA,TotalKVA,R_Kw,Y_Kw,B_Kw,TotalKw,
					   R_Kvar,Y_Kvar,B_Kvar,TotalKvar,R_PF,Y_PF,B_PF,TotalPF,Frequency,EBKwh,
					   EBKvah,EBLagKvarh,EBLeadKvarh,DGKwh,DGKvah,DGLagKvarh,DGLeadKvarh,EBRunhour,EBDownHours,DGRunhour,
					   No_ofVolt_Failinterrupts_DGStartCounter,RPM,RVoltageTHD,YVoltageTHD,BVoltageTHD,RCurrentTHD,YCurrentTHD,BCurrentTHD,PTSequence,R_PhaseCTReversal,
					   Y_PhaseCTReversal,B_PhaseCTReversal ,TowerCurrent,PerimeterCurrent,BatteryVoltage1,BatteryVoltage2,IOInput1,IOInput2,IOInput2,FuelTemperature,
					   FuelLevelMSB,FuelLevelLSB,Bat_Volt1_ADdata,Bat_Volt2_ADdata,Eb_Dg_running_status,Meter_Serial_Number,Product_Model_Number,Firmware_version,CT_primary,
					   PT_ratio_primary,CT_secondary,PT_ratio_secondary,Manufact_date,high_volt_alarm,slave_ID,modbus_timer,phase_high_volt_val,power_reset_timer,cumm_data,
					   baud_rate,parity,

					   @received_on
					  -- (CAST(B_PhaseCTReversal AS INT))
					   --(CONVERT(INT, B_PhaseCTReversal))
				FROM OPENJSON(@data_json)
					 WITH (R_Voltage decimal(18,1),  Y_Voltage  decimal(18,1),  B_Voltage  decimal(18,1),  AveragePhasevoltage  decimal(18,1),  RY_Voltage  decimal(18,1),  YB_Voltage  decimal(18,1),  BR_Voltage  decimal(18,1),  AverageLinevoltage  decimal(18,1),  R_Current  decimal(18,1),  Y_Current  decimal(18,1),  
					   B_Current decimal(18,1),  AverageCurrent  decimal(18,1),  R_KVA  decimal(18,1), Y_KVA  decimal(18,1), B_KVA  decimal(18,1), TotalKVA  decimal(18,1), R_Kw  decimal(18,1), Y_Kw  decimal(18,1), B_Kw  decimal(18,1), TotalKw  decimal(18,1), 
					   R_Kvar  decimal(18,1), Y_Kvar  decimal(18,1), B_Kvar  decimal(18,1), TotalKvar  decimal(18,1), R_PF  decimal(18,1), Y_PF  decimal(18,1), B_PF  decimal(18,1), TotalPF  decimal(18,1), Frequency  decimal(18,1), EBKwh  decimal(18,1), 
					   EBKvah  decimal(18,1),EBLagKvarh decimal(18,1), EBLeadKvarh  decimal(18,1), DGKwh  decimal(18,1), DGKvah  decimal(18,1), DGLagKvarh  decimal(18,1), DGLeadKvarh  decimal(18,1), EBRunhour decimal(18,1), EBDownHours decimal(18,1), DGRunhour decimal(18,1), 
					   No_ofVolt_Failinterrupts_DGStartCounter decimal(18,1), RPM decimal(18,1), RVoltageTHD  decimal(18,1), YVoltageTHD  decimal(18,1), BVoltageTHD  decimal(18,1), RCurrentTHD  decimal(18,1), YCurrentTHD  decimal(18,1), BCurrentTHD  decimal(18,1), PTSequence decimal(18,1), R_PhaseCTReversal decimal(18,1), 
					   Y_PhaseCTReversal decimal(18,1),B_PhaseCTReversal decimal(18,1), TowerCurrent  decimal(18,1), PerimeterCurrent  decimal(18,1), BatteryVoltage1  decimal(18,1), BatteryVoltage2  decimal(18,1), IOInput1 decimal(18,1), IOInput2 decimal(18,1) , IOInput2 decimal(18,1), FuelTemperature  decimal(18,1), 
					   FuelLevelMSB  decimal(18,1), FuelLevelLSB  decimal(18,1), Bat_Volt1_ADdata  decimal(18,1), Bat_Volt2_ADdata  decimal(18,1),Eb_Dg_running_status  decimal(18,1),Meter_Serial_Number  decimal(18,1),Product_Model_Number  decimal(18,1),Firmware_version  decimal(18,1),CT_primary  decimal(18,1),
					   PT_ratio_primary  decimal(18,1),CT_secondary  decimal(18,1),PT_ratio_secondary  decimal(18,1),Manufact_date  decimal(18,1),high_volt_alarm  decimal(18,1),slave_ID  decimal(18,1),modbus_timer  decimal(18,1),phase_high_volt_val  decimal(18,1),power_reset_timer  decimal(18,1),cumm_data  decimal(18,1),
					   baud_rate  decimal(18,1),parity  decimal(18,1));
        
				--DECLARE @device_type INT;
				SELECT TOP 1 
					@inserted_slave_id = slave_ID,
					@inserted_modbus_timer = modbus_timer,
					@inserted_logged_on = logged_on,
					@insert_running_status = Eb_Dg_running_status

				FROM @InsertedData;

					--IF (@slave_ID IN (22,23,24,25,44,45,46,47) 
					-- OR @modbus_timer IN (22,23,24,25,44,45,46,47))
					--BEGIN
					--	SELECT TOP 1 @m_rtd1 = m_rtd1,@m_rtd2 = m_rtd2 FROM [ems_gpio].[trans].[gpio_data_primary] WHERE site_id = @site_id and received_on BETWEEN DATEADD(SECOND, -120, @received_on) AND DATEADD(SECOND, 120, @received_on);
					--END
					--ELSE IF (@slave_ID IN (26,27,28,29,48,49,50,51) 
					-- OR @modbus_timer IN (26,27,28,29,48,49,50,51))
					--BEGIN
					--	SELECT TOP 1 @m_rtd1 = m_rtd1 FROM [ems_gpio].[trans].[gpio_data_secondary] WHERE site_id = @site_id and received_on BETWEEN DATEADD(SECOND, -120, @received_on) AND DATEADD(SECOND, 120, @received_on);
					--END

					IF  (
						(@inserted_slave_id IN (20, 42) OR @inserted_modbus_timer IN (20, 42)) 
						OR  
						(
							(@inserted_slave_id IN (21, 43) AND @insert_running_status = 2)
							OR 
							(@inserted_modbus_timer IN (21, 43) AND @insert_running_status = 2)
						)
					   )
					BEGIN		
						SELECT TOP 1  @m_fuel = m_fuel FROM [ems_advance].[trans].[meter_data_fuel] WITH(NOLOCK) WHERE site_id = @site_id and received_on BETWEEN DATEADD(MINUTE, -5, @received_on) AND DATEADD(MINUTE, 5, @received_on);
					END
				----UPDATE GATEWAY REF ID  
				--  update [trans].[meter_data_piu] set [ref_gateway]= @gateway_id,site_code = @site_code, 
				--  site_id = @site_id, received_on_utc = @utcdatetime,m_rtd1 = @m_rtd1, m_rtd2 = @m_rtd2,  m_fuel = @m_fuel
				--  where ref_columns =@ref_columns
				--  --[ref_gateway] is null and [ref_gateway_code]= @gateway_code;
				-- -- SELECT @m_fuel,@inserted_modbus_timer,@inserted_slave_id,@insert_running_status
				--  --UPDATE CONTROLLER ID  
				--  --Update [trans].[meter_data_bb]  set [ref_controller_id] = @controller_id  
				--  --where [ref_controller_id] is null and [controller_code]= @controller_code  
		  
				 UPDATE mdp set m_fuel = @m_fuel
				 FROM [trans].[meter_data_piu] mdp
				  WHERE ref_columns = @ref_columns


				--IF (@inserted_slave_id IN (22,23,24,25,26,27,28,29,44,45,46,47,48,49,50,51) OR @inserted_modbus_timer IN (22,23,24,25,26,27,28,29,44,45,46,47,48,49,50,51))
				--BEGIN
				--	SET @device_type = 13;
				--	EXEC [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code, NULL, @device_type, @inserted_logged_on;
				--END
				--ELSE IF (@inserted_slave_id IN (21, 43) AND @insert_running_status IN (1))
				--	OR 
				--	(@inserted_modbus_timer IN (21, 43) AND @insert_running_status IN (1))
				--BEGIN
				--	SET @device_type = 1;
				--	EXEC [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code, NULL, @device_type, @inserted_logged_on;
				--END
				
				-- IF (
				--(@inserted_slave_id IN (20, 42) OR @inserted_modbus_timer IN (20, 42)) 
				--OR  
				--(
				--	(@inserted_slave_id IN (21, 43) AND @insert_running_status IN (2))
				--	OR 
				--	(@inserted_modbus_timer IN (21, 43) AND @insert_running_status IN (2))
				--)
			 --  )
				--BEGIN
					
				--	SET @device_type = 4;
				--	EXEC [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code, NULL, @device_type, @inserted_logged_on;
				--END

				
				-- =============================================================
				-- INLINE: Determine @device_type and update site_device_mapping
				-- =============================================================
				DECLARE @device_type INT = NULL;

				-- Condition 1: Aircon AC Meter
				IF (@inserted_slave_id IN (22,23,24,25,26,27,28,29,44,45,46,47,48,49,50,51) 
					OR @inserted_modbus_timer IN (22,23,24,25,26,27,28,29,44,45,46,47,48,49,50,51))
				BEGIN
					SET @device_type = 13;
				END
				-- Condition 2: Grid AC Meter
				ELSE IF (@inserted_slave_id IN (21, 43) AND @insert_running_status = 1)
						OR 
						(@inserted_modbus_timer IN (21, 43) AND @insert_running_status = 1)
				BEGIN
					SET @device_type = 1;
				END
				-- Condition 3: Genset AC Meter
				ELSE IF (
					(@inserted_slave_id IN (20, 42) OR @inserted_modbus_timer IN (20, 42)) 
					OR  
					(
						(@inserted_slave_id IN (21, 43) AND @insert_running_status = 2)
						OR 
						(@inserted_modbus_timer IN (21, 43) AND @insert_running_status = 2)
					)
				)
				BEGIN
					SET @device_type = 4;
				END

				-- Only proceed if a valid device type was set
				IF @device_type IS NOT NULL
				BEGIN
					-- Step 1️: Update specific device row (e.g., 13, 1, or 4)
					UPDATE msdm
					SET 
						received_on = GETDATE(),
						received_on_utc = GETUTCDATE(),
						site_power_device_id = CASE WHEN site_device_id = 6 THEN @device_type ELSE NULL END
					FROM [ems_shared].[mas].[site_device_mapping] AS msdm WITH(NOLOCK)
					WHERE msdm.site_device_id IN (@device_type,6)
						AND msdm.site_code = @site_code;

					-- Step 2️: Update Standard device (ID = 6) — marks last active device
					--UPDATE msdm
					--SET 
					--	received_on = GETDATE(),
					--	received_on_utc = @utcdatetime,
					--	site_power_device_id = @device_type,  -- Record which device triggered this
					--	controller_code = NULL
					--FROM [ems_shared].[mas].[site_device_mapping] AS msdm WITH(NOLOCK)
					--WHERE msdm.site_device_id = 6
					--  AND msdm.site_code = @site_code;
				END

				--IF (@device_type IS NOT NULL)
				--BEGIN
				--	EXEC [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code, NULL, @device_type, @inserted_logged_on;
				--END

				SET @MsgId = 1
				SET @Msg = 'Successfully Inserted'
		END
		ELSE
		BEGIN
			INSERT INTO [trans].[modbus_device_noise_data_log] (site_code, data_json, created_on)
			VALUES (@site_code, @data_json, GETDATE());

			SET @MsgId = 1;
			SET @Msg = ' Data stored into modbus_device_noise_data_log.';
			
		END
    
		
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
