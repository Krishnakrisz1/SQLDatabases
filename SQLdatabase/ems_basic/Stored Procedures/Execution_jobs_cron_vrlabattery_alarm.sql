
-- Exec  [exi_trans].[Execution_jobs_cron_vrlabattery_alarm] 'IN-1019569','IN-1019569',266,0,0,0,0,0,0,'Cabin A','2025-06-28 16:01:33.000'
CREATE PROCEDURE [exi_trans].[Execution_jobs_cron_vrlabattery_alarm]
(
    @site_code varchar(20),
	 @controller_code varchar(20),
	 @controller_id Int,
	 @battery_volt_high_alert_status Int,
	 @battery_volt_low_alert_status Int,
	 @battery_temperature_low_alert_status Int,
	 @battery_temperature_high_alert_status Int,
	 @battery_soc_status Int,
	 @battery_lost_status Int,
	  @cabin_type VARCHAR(10),
	  @received_on varchar(30)
)
AS
BEGIN

BEGIN TRY
    BEGIN TRAN;

    DECLARE 
        @site_id INT,
        @gateway_id INT,
        @gateway_code VARCHAR(64),
        @site_name VARCHAR(64),
        @utcoffset VARCHAR(10) = '+08:00',
        @utcdatetime DATETIME,
		@gateway_type INT,
        @MsgId INT,
        @Msg VARCHAR(350);

    -- Get site and gateway info
    SELECT 
        @site_id = site_id, 
        @gateway_id = gateway_id, 
        @gateway_code = gateway_code, 
        @utcoffset = ISNULL(@utcoffset, '+08:00')
    FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

    SELECT 
        @site_name = site_name,@gateway_type = ref_gateway_type
    FROM [ems_shared].[mas].[site_info]  WITH(NOLOCK)
    WHERE site_short_name = @site_code;

    
    SELECT @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

   
    DECLARE @Alerts TABLE (
        alert_id INT,
        status_value VARCHAR(2),
        alert_desc VARCHAR(255),
        alarm_severity INT
    );

    INSERT INTO @Alerts (alert_id, status_value)
    VALUES
        (30, @battery_volt_high_alert_status),
        (31, @battery_volt_low_alert_status),
        (33, @battery_temperature_high_alert_status),
        (34, @battery_temperature_low_alert_status),
        (32, @battery_soc_status),
        (35, @battery_lost_status);

  
    UPDATE A
    SET 
        A.alert_desc = B.alert_desc,
        A.alarm_severity = B.ref_alert_severity
    FROM @Alerts A
    JOIN [ems_shared].[mas].[alert_info] B   WITH(NOLOCK)
        ON A.alert_id = B.alert_id
        AND EXISTS (
            SELECT 1 
            FROM STRING_SPLIT(B.gateway_type_list, ',') s  
            WHERE TRY_CAST(s.value AS INT) = @gateway_type
        )
        AND B.is_active = 0;

  
    INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] (
        ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, controller_code, 
        ref_controller_id, alarm_desc, alarm_status, site_id, alarm_severity, alarm_datetime, 
        received_on, cabin_type, alert_type
    )
    SELECT 
        @gateway_code, @gateway_id, @site_code, @site_name, A.alert_id, @controller_code,
        @controller_id, A.alert_desc, 1, @site_id, A.alarm_severity, 
        FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'), 
        @received_on, @cabin_type, 'Reactive'
    FROM @Alerts A
    WHERE A.status_value = '0'
        AND NOT EXISTS (
            SELECT 1 
            FROM [ems_basic].[exi_trans].[exi_sys_traps_info] WITH(NOLOCK)
            WHERE site_id = @site_id 
              AND alarm_id = A.alert_id 
              AND alarm_status = 1 
              AND cabin_type = @cabin_type
        );

   
    UPDATE T
    SET 
        alarm_status = 0,
        is_resolved = 1,
        updated_on = GETDATE(),
        received_on_utc = @utcdatetime,
        received_time_resolved = @received_on
    FROM [ems_basic].[exi_trans].[exi_sys_traps_info] T  WITH(NOLOCK)
    INNER JOIN @Alerts A
        ON T.alarm_id = A.alert_id
    WHERE A.status_value = '1'
        AND T.alarm_status = 1
        AND T.site_id = @site_id
        AND T.cabin_type = @cabin_type
        AND T.received_time_resolved IS NULL;

    COMMIT TRAN;
END TRY
BEGIN CATCH
    ROLLBACK TRAN;
    SET @MsgId = ERROR_LINE();
    SET @Msg = ERROR_MESSAGE();
    -- Log error if needed
END CATCH

  SELECT @MsgId AS [MsgId], @Msg AS [Msg]
END