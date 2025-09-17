
-- Exec [trans].[cron_job_getdata_grid_voltage_and_pf_alarm]
CREATE PROCEDURE [trans].[Execution_jobs_genset_battery_alarm]
(
	@site_code VARCHAR(10),
	@genset_battery_health_status INT,
	@genset_battery_undervoltage_status INT,
	@genset_battery_lost_status INT,
	@received_on VARCHAR(30)
)
AS
BEGIN
	BEGIN TRY
		BEGIN TRAN;

	

    DECLARE 
        @site_id INT, @gateway_id INT, @gateway_type INT, @gateway_code VARCHAR(64) = '', 
        @site_name VARCHAR(64) = '', @utcoffset VARCHAR(10) = '+08:00',
        @utcdatetime DATETIME, @MsgId INT = 1, @Msg VARCHAR(350) = 'Success';

    -- Site & gateway info
    SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, 
           @utcoffset = ISNULL(utcoffset, '+08:00')
    FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

    SELECT @site_name = site_name ,@gateway_type = ref_gateway_type
    FROM [ems_shared].[mas].[site_info]   WITH(NOLOCK)
    WHERE site_short_name = @site_code;

    SET @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

    -- Alarm mapping with filtering (only active + matching gateway type)
    DECLARE @Alerts TABLE (alarm_id INT, alert_desc VARCHAR(255), alarm_severity INT);
    
    INSERT INTO @Alerts
    SELECT ai.alert_id, ai.alert_desc, ai.ref_alert_severity
    FROM (
        VALUES 
            (45, @genset_battery_lost_status),
            (53, @genset_battery_health_status),
            (52, @genset_battery_undervoltage_status)
    ) AS src(alarm_id, status)
    JOIN [ems_shared].[mas].[alert_info] ai  WITH(NOLOCK) ON src.alarm_id = ai.alert_id AND ai.is_active = 0
    WHERE EXISTS (
        SELECT 1 
        FROM STRING_SPLIT(ai.gateway_type_list, ',') s 
        WHERE TRY_CAST(s.value AS INT) = @gateway_type
    ) AND status = 1;

    -- Insert new active alarms (not already open)
    MERGE [ems_basic].[exi_trans].[exi_sys_traps_info]  AS t  
    USING (SELECT alarm_id, alert_desc, alarm_severity FROM @Alerts) AS s
    ON t.site_id = @site_id AND t.alarm_id = s.alarm_id AND t.alarm_status = 1
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (
            ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id,
            alarm_desc, alarm_status, site_id, alarm_severity,
            alarm_datetime, received_on, alert_type
        )
        VALUES (
            @gateway_code, @gateway_id, @site_code, @site_name, s.alarm_id,
            s.alert_desc, 1, @site_id, s.alarm_severity,
            FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'), @received_on, 'Reactive'
        );

    -- Resolve existing active alarms where status = 0
    UPDATE t
    SET 
        alarm_status = 0,
        is_resolved = 1,
        updated_on = GETDATE(),
        received_on_utc = @utcdatetime,
        received_time_resolved = @received_on
    FROM [ems_basic].[exi_trans].[exi_sys_traps_info] t WITH(NOLOCK)
    JOIN (
        VALUES 
            (45, @genset_battery_lost_status),
            (53, @genset_battery_health_status),
            (52, @genset_battery_undervoltage_status)
    ) AS src(alarm_id, status) ON t.alarm_id = src.alarm_id AND src.status = 0
    WHERE t.site_id = @site_id AND t.alarm_status = 1 AND t.received_time_resolved IS NULL;

  
		COMMIT TRAN;
	END TRY
	BEGIN CATCH
		ROLLBACK TRAN;
		SET @MsgId = ERROR_LINE();
		SET @Msg = ERROR_MESSAGE();
	END CATCH

	SELECT @MsgId AS [MsgId], @Msg AS [Msg];
END
