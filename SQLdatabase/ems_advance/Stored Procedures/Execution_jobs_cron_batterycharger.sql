

-- Exec [trans].[Execution_jobs_cron_batterycharger]  'IND-00001',14,4,0,0,0,'2024-12-06 16:44'
CREATE PROCEDURE [trans].[Execution_jobs_cron_batterycharger] 
(
    @site_code VARCHAR(10),
    @Battery_voltage DECIMAL(10, 2), 
    @Charging_Status INT, 
    @Charging_Fail INT,
    @Mains_Fail INT,    
    @Battery_Undervoltage_Warning INT, 
    @received_on VARCHAR(30) 
)
AS
BEGIN
    DECLARE @MsgId INT, @Msg VARCHAR(350)
    
    BEGIN TRY
        BEGIN TRAN

        DECLARE @site_id INT, @gateway_id INT, @gateway_code VARCHAR(64) = '',@site_name VARCHAR(64) = '', @utcoffset VARCHAR(10) = '+08:00', @utcdatetime DATETIME, @alert_desc VARCHAR(255), @alarm_severity INT;

        SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
        FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

		SELECT @site_name = site_name
        FROM [ems_shared].[mas].[site_info] where @site_code=site_short_name;
	--	select * from [ems_shared].[mas].[site_info] 
        IF ISNULL(@utcoffset, '') = ''
            SET @utcoffset = '+08:00';

        SELECT @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

	

		IF @Mains_Fail IN (0, 1)
		BEGIN
			
			SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
			FROM [ems_shared].[mas].[alert_info]
			WHERE alert_id = 640;

	
			IF @Mains_Fail = 0
			BEGIN
			
			if  exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
				where site_id = @site_id and alarm_id = 640
				and alarm_status = 1)
		
				UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
				SET 
					alarm_status = 0,
					is_resolved = 1,
					updated_on = GETDATE(),
					received_on_utc = @utcdatetime,
					received_time_resolved = @received_on
				WHERE 
					site_id = @site_id AND
					alarm_id = 640 and received_time_resolved IS NULL;


				SET @MsgId = 1
				SET @Msg = 'Successfully updated Mains_Fail';
			END
			ELSE IF @Mains_Fail = 1
				BEGIN
				
   			if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
				where site_id = @site_id and alarm_id = 640
				and alarm_status = 1)
					BEGIN
						
					   INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
							(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
						VALUES 
							(@gateway_code, @gateway_id, @site_code, @site_name, 640, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

						SET @MsgId = 1;
						SET @Msg = 'Successfully Inserted Mains_Fail';

					END
           
            
				END
		 END

		IF @Charging_Fail IN (0, 1)
		BEGIN
			
			SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
			FROM [ems_shared].[mas].[alert_info]
			WHERE alert_id = 641;

	
			IF @Charging_Fail = 0
			BEGIN
				
			if  exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
				where site_id = @site_id and alarm_id = 641
				and alarm_status = 1)
		
				UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
				SET 
					alarm_status = 0,
					is_resolved = 1,
					updated_on = GETDATE(),
					received_on_utc = @utcdatetime,
					received_time_resolved = @received_on
				WHERE 
					site_id = @site_id AND
					alarm_id = 641 and received_time_resolved IS NULL;


				SET @MsgId = 1
				SET @Msg = 'Successfully updated Charging_Fail';
			END
			ELSE IF @Charging_Fail = 1
				BEGIN
					
   			if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
				where site_id = @site_id and alarm_id = 641
				and alarm_status = 1)
					BEGIN
						
					   INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
							(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
						VALUES 
							(@gateway_code, @gateway_id, @site_code, @site_name, 641, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

						SET @MsgId = 1;
						SET @Msg = 'Successfully Inserted Charging_Fail';

					END
           
            
				END
		 END

		IF @Battery_Undervoltage_Warning IN (0, 1)
		BEGIN
			--  alert id 642
			SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
			FROM [ems_shared].[mas].[alert_info]
			WHERE alert_id = 642;

			IF @Battery_Undervoltage_Warning = 0
			BEGIN
				IF EXISTS (
					SELECT 1 
					FROM [ems_basic].[exi_trans].[exi_sys_traps_info] 
					WHERE site_id = @site_id AND alarm_id = 642 AND alarm_status = 1
				)
				BEGIN
					UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
					SET 
						alarm_status = 0,
						is_resolved = 1,
						updated_on = GETDATE(),
						received_on_utc = @utcdatetime,
						received_time_resolved = @received_on
					WHERE 
						site_id = @site_id AND alarm_id = 642 AND received_time_resolved IS NULL;

					SET @MsgId = 1;
					SET @Msg = 'Successfully updated Battery_Undervoltage_Warning';
				END
			END
			ELSE IF @Battery_Undervoltage_Warning = 1
			BEGIN
				IF NOT EXISTS (
					SELECT 1 
					FROM [ems_basic].[exi_trans].[exi_sys_traps_info] 
					WHERE site_id = @site_id AND alarm_id = 642 AND alarm_status = 1
				)
				BEGIN
					INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
					(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, 
					alarm_status, site_id, alarm_severity, alarm_datetime, received_on)
					VALUES 
					(@gateway_code, @gateway_id, @site_code, @site_name, 642, @alert_desc, 
					1, @site_id, @alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'), @received_on);

					SET @MsgId = 1;
					SET @Msg = 'Successfully Inserted Battery_Undervoltage_Warning';
				END
			END

			--  alert id 643
			SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
			FROM [ems_shared].[mas].[alert_info]
			WHERE alert_id = 643;

			IF @Battery_Undervoltage_Warning = 0 AND @Battery_voltage > 0.0
			BEGIN
				IF EXISTS (
					SELECT 1 
					FROM [ems_basic].[exi_trans].[exi_sys_traps_info] 
					WHERE site_id = @site_id AND alarm_id = 643 AND alarm_status = 1
				)
				BEGIN
					UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
					SET 
						alarm_status = 0,
						is_resolved = 1,
						updated_on = GETDATE(),
						received_on_utc = @utcdatetime,
						received_time_resolved = @received_on
					WHERE 
						site_id = @site_id AND alarm_id = 643 AND received_time_resolved IS NULL;

					SET @MsgId = 1;
					SET @Msg = 'Successfully updated Battery_voltage';
				END
			END
			ELSE IF @Battery_Undervoltage_Warning = 1 AND @Battery_voltage = 0.0
			BEGIN
				IF NOT EXISTS (
					SELECT 1 
					FROM [ems_basic].[exi_trans].[exi_sys_traps_info] 
					WHERE site_id = @site_id AND alarm_id = 643 AND alarm_status = 1
				)
				BEGIN
					INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
					(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, 
					alarm_status, site_id, alarm_severity, alarm_datetime, received_on)
					VALUES 
					(@gateway_code, @gateway_id, @site_code, @site_name, 643, @alert_desc, 
					1, @site_id, @alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'), @received_on);

					SET @MsgId = 1;
					SET @Msg = 'Successfully Inserted Battery_voltage';
				END
			END
		END

        COMMIT TRAN
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN
        SET @MsgId = ERROR_LINE()
        SET @Msg = ERROR_MESSAGE()
    END CATCH

    SELECT @MsgId AS [MsgId], @Msg AS [Msg]
END
