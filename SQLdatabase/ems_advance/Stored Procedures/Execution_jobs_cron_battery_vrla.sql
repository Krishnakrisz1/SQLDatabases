
--- select * from [ems_basic].[exi_trans].[exi_sys_traps_info]

-- EXEC [ems_advance].[trans].[Execution_jobs_cron_battery_vrla]'EMS000102','0','0','0','0','0','0','0','2023-12-28 11:20:49.997'

CREATE PROCEDURE [trans].[Execution_jobs_cron_battery_vrla]
(
	@site_code varchar(10),
    @btv_hi_curr VARCHAR(255), -- high current
	@btv_hi_low_v VARCHAR(255), -- high or low volt  (1, 2, & 0)
	@btv_hi_low_temp VARCHAR(255), -- high or low temp (1, 2, & 0)
	@btv_soc_1 VARCHAR(255), -- soc 1 (1, 2, & 0)
	@btv_soc_2 VARCHAR(255), -- soc 2 (1, 2, & 0)
	@btv_soc_3 VARCHAR(255), -- soc 3 (1, 2, & 0)
	@btv_soc_4 VARCHAR(255), -- soc 4 (1, 2, & 0)
	@received_on varchar(30)
)
AS
BEGIN
    DECLARE @MsgId INT, @Msg VARCHAR(350)
    
    BEGIN TRY
        BEGIN TRAN
        
        ----- Retrieve necessary data from different tables -----
        DECLARE @site_id INT, @gateway_id INT, @gateway_code VARCHAR(64) = '', @site_name VARCHAR(64) = '', @utcoffset VARCHAR(10) = '+08:00', @utcdatetime DATETIME, @alert_desc VARCHAR(255), @alarm_severity INT;
        
        SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
        FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);
        
        SELECT @site_name = site_name
        FROM [ems_shared].[mas].[site_info] WHERE @site_code = site_short_name;
        
        IF ISNULL(@utcoffset, '') = ''
            SET @utcoffset = '+08:00';
        
        SELECT @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);
		IF @site_name != '' or  @site_name is not null
		BEGIN
        ----- Start of bt current -----
        IF @btv_hi_curr IN ('0', '1')
        BEGIN
            SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
            FROM [ems_shared].[mas].[alert_info]
            WHERE alert_id = 233;

            IF @btv_hi_curr = '0'
            BEGIN
                IF EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info] 
                           WHERE site_id = @site_id AND alarm_id = 233 AND alarm_status = 1)
                BEGIN
                    UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    SET 
                        alarm_status = 0,
                        is_resolved = 1,
                        updated_on = GETDATE(),
                        received_on_utc = @utcdatetime,
                        received_time_resolved = @received_on
                    WHERE 
                        site_id = @site_id AND
                        alarm_id = 233 AND received_time_resolved IS NULL;

                    SET @MsgId = 2;
                    SET @Msg = 'Successfully updated';
                END
            END
            ELSE IF @btv_hi_curr = '1'
            BEGIN
                IF NOT EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info] 
                               WHERE site_id = @site_id AND alarm_id = 233 AND alarm_status = 1)
                BEGIN
                    INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                        (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id, alarm_severity, alarm_datetime, received_on)
                    VALUES 
                        (@gateway_code, @gateway_id, @site_code, @site_name, 233, @alert_desc, 1, @site_id, @alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'), @received_on);

                    SET @MsgId = 1;
                    SET @Msg = 'Successfully Inserted';
                END
            END
        END


IF @btv_hi_low_v IN ('0', '1','2')
 BEGIN
		  IF @btv_hi_low_v = '1'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 235;
		   end

		  IF @btv_hi_low_v = '2'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 236;
		   end		

		  IF @btv_hi_low_v = '0'
        BEGIN
		 IF EXISTS (
                SELECT 'X'
                FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
                WHERE site_id = @site_id AND alarm_status = 1 AND (alarm_id = 236 OR alarm_id = 235)
            )
            -- Update existing record
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 235 OR alarm_id = 236) AND received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated';
        END
        ELSE IF @btv_hi_low_v = '1'
		BEGIN
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 235 And alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 235, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

			UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 236) AND received_time_resolved IS NULL;

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted';
            END            
        END
		ELSE IF @btv_hi_low_v = '2' 
		BEGIN
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 236 and alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 236, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);
					
			UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 235) AND received_time_resolved IS NULL;

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted';
            END
		END	
End

IF @btv_hi_low_temp IN ('0', '1','2')
 BEGIN
		  IF @btv_hi_low_temp = '1'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 240;
		   end

		  IF @btv_hi_low_temp = '2'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 621;
		   end		

		  IF @btv_hi_low_temp = '0'
        BEGIN
		 IF EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
                WHERE site_id = @site_id AND alarm_status = 1 AND (alarm_id = 240 OR alarm_id = 621))
            -- Update existing record
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 240 OR alarm_id = 621) AND received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated';
        END
        ELSE IF @btv_hi_low_temp = '1'
		BEGIN
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 240 And alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 240, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

			UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 621) AND received_time_resolved IS NULL;

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted';
            END            
        END
		ELSE IF @btv_hi_low_temp = '2' 
		BEGIN
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 621 and alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 621, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);
					
			UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 240) AND received_time_resolved IS NULL;

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted';
            END
		END	
End

IF @btv_soc_1 IN ('0', '1','2')
 BEGIN
		  IF @btv_soc_1 = '1'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 613;
		   end

		  IF @btv_soc_1 = '2'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 617;
		   end		

		  IF @btv_soc_1 = '0'
        BEGIN
		 IF EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
                WHERE site_id = @site_id AND alarm_status = 1 AND (alarm_id = 613 OR alarm_id = 617))
            -- Update existing record
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 613 OR alarm_id = 617) AND received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated';
        END
        ELSE IF @btv_soc_1 = '1'
		BEGIN
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 613 And alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 613, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

			UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 617) AND received_time_resolved IS NULL;

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted';
            END            
        END
		ELSE IF @btv_soc_1 = '2' 
		BEGIN
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 617 and alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 617, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);
					
			UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 613) AND received_time_resolved IS NULL;

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted';
            END
		END	
End

IF @btv_soc_2 IN ('0', '1','2')
 BEGIN
		  IF @btv_soc_2 = '1'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 614;
		   end

		  IF @btv_soc_2 = '2'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 618;
		   end		

		  IF @btv_soc_2 = '0'
        BEGIN
		 IF EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
                WHERE site_id = @site_id AND alarm_status = 1 AND (alarm_id = 614 OR alarm_id = 618))
            -- Update existing record
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 614 OR alarm_id = 618) AND received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated';
        END
        ELSE IF @btv_soc_2 = '1'
		BEGIN
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 614 And alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 614, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

			UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 618) AND received_time_resolved IS NULL;

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted';
            END            
        END
		ELSE IF @btv_soc_2 = '2' 
		BEGIN
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 618 and alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 618, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);
					
			UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 614) AND received_time_resolved IS NULL;

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted';
            END
		END	
End

IF @btv_soc_3 IN ('0', '1','2')
 BEGIN
		  IF @btv_soc_3 = '1'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 615;
		   end

		  IF @btv_soc_3 = '2'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 619;
		   end		

		  IF @btv_soc_3 = '0'
        BEGIN
		 IF EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
                WHERE site_id = @site_id AND alarm_status = 1 AND (alarm_id = 615 OR alarm_id = 619))
            -- Update existing record
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 615 OR alarm_id = 619) AND received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated';
        END
        ELSE IF @btv_soc_3 = '1'
		BEGIN
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 615 And alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 615, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

			UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 619) AND received_time_resolved IS NULL;

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted';
            END            
        END
		ELSE IF @btv_soc_3 = '2' 
		BEGIN
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 619 and alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 619, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);
					
			UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 615) AND received_time_resolved IS NULL;

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted';
            END
		END	
End

IF @btv_soc_4 IN ('0', '1','2')
 BEGIN
		  IF @btv_soc_4 = '1'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 616;
		   end

		  IF @btv_soc_4 = '2'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 620;
		   end		

		  IF @btv_soc_4 = '0'
        BEGIN
		 IF EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
                WHERE site_id = @site_id AND alarm_status = 1 AND (alarm_id = 616 OR alarm_id = 620))
            -- Update existing record
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 616 OR alarm_id = 620) AND received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated';
        END
        ELSE IF @btv_soc_4 = '1'
		BEGIN
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 616 And alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 616, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

			UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 620) AND received_time_resolved IS NULL;

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted';
            END            
        END
		ELSE IF @btv_soc_4 = '2' 
		BEGIN
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 620 and alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 620, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);
					
			UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND (alarm_id = 616) AND received_time_resolved IS NULL;

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted';
            END
		END	
End
end

COMMIT TRAN
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN
        SET @MsgId = ERROR_LINE();
        SET @Msg = ERROR_MESSAGE();
    END CATCH

    SELECT @MsgId AS [MsgId], @Msg AS [Msg]
END
