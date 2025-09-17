-- EXEC [ems_advance].[trans].[Execution_jobs_cron_aircon_acm_voltage_alarm] 'IN-1019569', 49, '1', '1', '1', '2025-06-21 15:04:52.257'

CREATE PROCEDURE [trans].[Execution_jobs_cron_aircon_acm_voltage_alarm] 
(
    @site_code varchar(10),
    @slave_id int,
	@h_vol_alarm varchar(1),
	@l_vol_alarm varchar(1),
	@aircon_missing_alarm varchar(1),
    @received_on varchar(30)
)
AS
BEGIN    
    BEGIN TRY
        BEGIN TRAN

        -- Declare variables
        DECLARE 
            @MsgId INT = 0, 
            @Msg VARCHAR(350) = '',
            @site_id INT, 
            @gateway_id INT, 
            @gateway_code VARCHAR(64) = '',
            @site_name VARCHAR(64) = '', 
            @utcoffset VARCHAR(10) = '+08:00',
            @utcdatetime DATETIME, 
            @cabin_type VARCHAR(7),
            @gateway_type INT;

        -- Retrieve site/gateway information
        SELECT 
            @site_id = site_id, 
            @gateway_id = gateway_id, 
            @gateway_code = gateway_code, 
            @utcoffset = ISNULL(utcoffset, '+08:00')
        FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

        -- Get site name and gateway type from site_info table
        SELECT 
            @site_name = site_name,
            @gateway_type = ref_gateway_type
        FROM [ems_shared].[mas].[site_info]  WITH(NOLOCK)
        WHERE site_short_name = @site_code;

        -- Convert received time to UTC
        SET @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

        -- Determine cabin type based on slave ID
        IF (@slave_id IN (22,44,23,45,24,46,25,47))
            SET @cabin_type = 'Cabin A';
        ELSE IF (@slave_id IN (26,48,27,49,28,50,29,51))
            SET @cabin_type = 'Cabin B';

        -- Map SlaveID to specific alert IDs for aircon units
        DECLARE @AlertMap TABLE (
            SlaveID INT,
            HighVolAlertID INT,
            LowVolAlertID INT,
            FaultOffAlertID INT,
            FaultOnAlertID INT
        );

       INSERT INTO @AlertMap
		VALUES

			(22, 22, 26, 42, 43),  -- Slave ID 22 → 
			(44, 22, 26, 42, 43),  -- Slave ID 44 → 

   
			(23, 23, 27, 44, 46),  -- Slave ID 23 → 
			(45, 23, 27, 44, 46),  -- Slave ID 45 → 
			(49, 23, 27, 44, 46),  -- Slave ID 49 → 

			(24, 24, 28, 47, 48),  -- Slave ID 24 → 
			(46, 24, 28, 47, 48),  -- Slave ID 46 → 
			(50, 24, 28, 47, 48),  -- Slave ID 50 → 


			(25, 25, 29, 49, 50),  -- Slave ID 25 → 
			(47, 25, 29, 49, 50),  -- Slave ID 47 → 
			(51, 25, 29, 49, 50),  -- Slave ID 51 → 

   
			(26, 22, 26, 42, 43),  -- Slave ID 26 → 
			(27, 23, 27, 44, 46),  -- Slave ID 27 →
			(28, 24, 28, 47, 48),  -- Slave ID 28 → 
			(29, 25, 29, 49, 50);  -- Slave ID 29 → 

        -- Retrieve alert IDs based on the given @slave_id
        DECLARE 
            @high_alert_id INT, 
            @low_alert_id INT, 
            @fault_off_alert_id INT, 
            @fault_on_alert_id INT;

        SELECT TOP 1 
            @high_alert_id = HighVolAlertID,
            @low_alert_id = LowVolAlertID,
            @fault_off_alert_id = FaultOffAlertID,
            @fault_on_alert_id = FaultOnAlertID
        FROM @AlertMap
        WHERE SlaveID = @slave_id;

        -- Temporary table to store active alert info that matches gateway type
        CREATE TABLE #AlertInfo (
            alert_id INT, 
            alert_desc VARCHAR(255), 
            alarm_severity INT
        );

        -- Only insert alerts that are:
        -- 1. Active (is_active = 0)
        -- 2. Match current gateway type via comma-separated list in alert_info.gateway_type_list
        INSERT INTO #AlertInfo
        SELECT ai.alert_id, ai.alert_desc, ai.ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] ai  WITH(NOLOCK)
        WHERE ai.alert_id IN (
            SELECT alert_id FROM (
                VALUES (@high_alert_id), (@low_alert_id), (@fault_off_alert_id), (@fault_on_alert_id)
            ) v(alert_id)
        )
        AND ai.is_active = 0
        AND EXISTS (
            SELECT 1
            FROM STRING_SPLIT(ai.gateway_type_list, ',') s
            WHERE TRY_CAST(s.value AS INT) = @gateway_type
        );

        -- Process High Voltage Alarm
        IF @h_vol_alarm IN ('0', '1')
        BEGIN
            DECLARE @hv_desc VARCHAR(255), @hv_sev INT;
            SELECT TOP 1 @hv_desc = alert_desc, @hv_sev = alarm_severity
            FROM #AlertInfo WHERE alert_id = @high_alert_id;

            IF @h_vol_alarm = '1' AND @@ROWCOUNT > 0
            BEGIN
                IF NOT EXISTS (
                    SELECT 1 FROM [ems_basic].[exi_trans].[exi_sys_traps_info]  WITH(NOLOCK)
                    WHERE site_id = @site_id AND alarm_id = @high_alert_id AND alarm_status = 1 AND cabin_type = @cabin_type
                )
                BEGIN
                    INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] (
                        ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, 
                        alarm_status, site_id, alarm_severity, alarm_datetime, received_on, cabin_type, alert_type
                    )
                    VALUES (
                        @gateway_code, @gateway_id, @site_code, @site_name, @high_alert_id, @hv_desc,
                        1, @site_id, @hv_sev, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'), 
                        @received_on, @cabin_type, 'Reactive'
                    );
                END
            END
            ELSE IF @h_vol_alarm = '0'
            BEGIN
                UPDATE t
                SET 
                    alarm_status = 0,
                    is_resolved = 1,
                    updated_on = GETDATE(),
                    received_on_utc = @utcdatetime,
                    received_time_resolved = @received_on
                FROM [ems_basic].[exi_trans].[exi_sys_traps_info] t
                WHERE t.site_id = @site_id 
                  AND t.alarm_id = @high_alert_id 
                  AND t.alarm_status = 1 
                  AND t.cabin_type = @cabin_type
                  AND t.received_time_resolved IS NULL;
            END
        END

        -- Process Low Voltage Alarm
        IF @l_vol_alarm IN ('0', '1')
        BEGIN
            DECLARE @lv_desc VARCHAR(255), @lv_sev INT;
            SELECT TOP 1 @lv_desc = alert_desc, @lv_sev = alarm_severity
            FROM #AlertInfo WHERE alert_id = @low_alert_id;

            IF @l_vol_alarm = '1' AND @@ROWCOUNT > 0
            BEGIN
                IF NOT EXISTS (
                    SELECT 1 FROM [ems_basic].[exi_trans].[exi_sys_traps_info]  WITH(NOLOCK)
                    WHERE site_id = @site_id AND alarm_id = @low_alert_id AND alarm_status = 1 AND cabin_type = @cabin_type
                )
                BEGIN
                    INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] (
                        ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, 
                        alarm_status, site_id, alarm_severity, alarm_datetime, received_on, cabin_type, alert_type
                    )
                    VALUES (
                        @gateway_code, @gateway_id, @site_code, @site_name, @low_alert_id, @lv_desc,
                        1, @site_id, @lv_sev, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'), 
                        @received_on, @cabin_type, 'Reactive'
                    );
                END
            END
            ELSE IF @l_vol_alarm = '0'
            BEGIN
                UPDATE t
                SET 
                    alarm_status = 0,
                    is_resolved = 1,
                    updated_on = GETDATE(),
                    received_on_utc = @utcdatetime,
                    received_time_resolved = @received_on
                FROM [ems_basic].[exi_trans].[exi_sys_traps_info] t
                WHERE t.site_id = @site_id 
                  AND t.alarm_id = @low_alert_id 
                  AND t.alarm_status = 1 
                  AND t.cabin_type = @cabin_type
                  AND t.received_time_resolved IS NULL;
            END
        END

        -- Process Aircon Missing/Faulty Alarm
        IF @aircon_missing_alarm IN ('0', '1', '2')
        BEGIN
            DECLARE @af_alert_id INT, @af_desc VARCHAR(255), @af_sev INT;

            -- Determine which alert ID to use based on alarm type
            IF @aircon_missing_alarm = '1'
                SET @af_alert_id = @fault_off_alert_id;
            ELSE IF @aircon_missing_alarm = '2'
                SET @af_alert_id = @fault_on_alert_id;

            IF @aircon_missing_alarm IN ('1','2')
            BEGIN
                -- Get alert description and severity if alert is active and applies to this gateway
                SELECT TOP 1 @af_desc = alert_desc, @af_sev = alarm_severity
                FROM #AlertInfo WHERE alert_id = @af_alert_id;

                IF @@ROWCOUNT > 0
                BEGIN
                    IF NOT EXISTS (
                        SELECT 1 FROM [ems_basic].[exi_trans].[exi_sys_traps_info]  WITH(NOLOCK)
                        WHERE site_id = @site_id AND alarm_id = @af_alert_id AND alarm_status = 1 AND cabin_type = @cabin_type
                    )
                    BEGIN
                        INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] (
                            ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, 
                            alarm_status, site_id, alarm_severity, alarm_datetime, received_on, cabin_type, alert_type
                        )
                        VALUES (
                            @gateway_code, @gateway_id, @site_code, @site_name, @af_alert_id, @af_desc,
                            1, @site_id, @af_sev, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'), 
                            @received_on, @cabin_type, 'Reactive'
                        );
                    END
                END
            END
            ELSE IF @aircon_missing_alarm = '0'
            BEGIN
                -- Resolve both Fault Off and On alarms instead of deleting them
                UPDATE t
                SET 
                    alarm_status = 0,
                    is_resolved = 1,
                    updated_on = GETDATE(),
                    received_on_utc = @utcdatetime,
                    received_time_resolved = @received_on
                FROM [ems_basic].[exi_trans].[exi_sys_traps_info] t
                WHERE t.site_id = @site_id 
                  AND t.alarm_id IN (@fault_off_alert_id, @fault_on_alert_id)
                  AND t.alarm_status = 1 
                  AND t.cabin_type = @cabin_type
                  AND t.received_time_resolved IS NULL;
            END
        END

        -- Set success message
        SET @MsgId = 1;
        SET @Msg = 'Successfully processed voltage & AC alarms';

        COMMIT TRAN
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN;
        SET @MsgId = ERROR_LINE();
        SET @Msg = ERROR_MESSAGE();
    END CATCH

    SELECT @MsgId AS [MsgId], @Msg AS [Msg]
END