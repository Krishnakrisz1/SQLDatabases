
-- Exec [trans].[Execution_cron_job_gpio_primary] 'IN-1019565',0,1,1,0,0,1,0,1,0,'2025-06-03 16:30:49.997'
CREATE PROCEDURE [trans].[Execution_cron_job_gpio_primary]
    @site_code VARCHAR(15),
    @MIp1 VARCHAR(255),
    @MIp2 VARCHAR(255),
    @MIp3 VARCHAR(255),
    @MIp4 VARCHAR(255),
    @MIp5 VARCHAR(255),
    @MIp6 VARCHAR(255),
    @MIp7 VARCHAR(255),
    @MIp8 VARCHAR(255),
	@MR8 VARCHAR(255),
    @received_on VARCHAR(30)
AS
BEGIN
 DECLARE @MsgId INT, @Msg VARCHAR(350);
 BEGIN TRY
    BEGIN TRAN
    SET NOCOUNT ON;

    DECLARE 
        @site_id INT, 
        @gateway_id INT, 
        @gateway_code VARCHAR(64) = '',
        @site_name VARCHAR(64) = '', 
        @utcoffset VARCHAR(10) = '+08:00', 
        @utcdatetime DATETIME,
        @gateway_type INT;


    SELECT 
        @site_id = si.site_id, 
        @gateway_id = gateway_id, 
        @gateway_code = gateway_code, 
        @utcoffset = ISNULL(utcoffset, '+08:00'),
        @gateway_type = si.ref_gateway_type
    FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code)
    JOIN [ems_shared].[mas].[site_info] si WITH(NOLOCK) ON si.site_short_name = @site_code;

    IF ISNULL(@utcoffset, '') = '' SET @utcoffset = '+08:00';
    SET @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

    -- GPIO alerts table
    DECLARE @gpio_alerts TABLE (
        gpio_name VARCHAR(20),
        gpio_value VARCHAR(10),
        alert_id INT,
        cabin_type VARCHAR(10),
        is_alarm BIT
    );

    INSERT INTO @gpio_alerts
    VALUES 
        ('MIp1', @MIp1, 54, 'Cabin A', CASE WHEN @MIp1 = '1' THEN 1 ELSE 0 END),
        ('MIp2', @MIp2, 55, 'Cabin A', CASE WHEN @MIp2 = '0' THEN 1 ELSE 0 END),
        ('MIp3', @MIp3, 56, 'Cabin A', CASE WHEN @MIp3 = '1' THEN 1 ELSE 0 END),
        ('MIp4', @MIp4, 57, 'Cabin A', CASE WHEN @MIp4 = '0' THEN 1 ELSE 0 END),
        ('MIp5', @MIp5, 58, 'Cabin A', CASE WHEN @MIp5 = '0' THEN 1 ELSE 0 END),
        ('MIp6', @MIp6, 59, 'Cabin A', CASE WHEN @MIp6 = '0' THEN 1 ELSE 0 END),
        ('MIp7', @MIp7, 54, 'Cabin B', CASE WHEN @MIp7 = '1' THEN 1 ELSE 0 END),
        ('MIp8', @MIp8, 55, 'Cabin B', CASE WHEN @MIp8 = '0' THEN 1 ELSE 0 END),
        ('MR8',  @MR8,  61, 'Cabin A', CASE WHEN @MR8 = '1' THEN 1 ELSE 0 END);

    -- Get active alerts matching gateway type
    CREATE TABLE #ActiveAlerts(alert_id INT);
    INSERT INTO #ActiveAlerts
    SELECT ai.alert_id
    FROM [ems_shared].[mas].[alert_info] ai WITH(NOLOCK)
    WHERE ai.is_active = 0
      AND EXISTS (
          SELECT 1
          FROM STRING_SPLIT(ai.gateway_type_list, ',') s
          WHERE TRY_CAST(s.value AS INT) = @gateway_type
      )
      AND EXISTS (
          SELECT 1
          FROM @gpio_alerts g
          WHERE g.alert_id = ai.alert_id
      );

    -- Insert new active alarms
    INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] (
        ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc,
        alarm_status, site_id, alarm_severity, alarm_datetime, received_on, cabin_type, alert_type
    )
    SELECT
        @gateway_code, @gateway_id, @site_code, @site_name, a.alert_id, b.alert_desc,
        1, @site_id, b.ref_alert_severity,
        FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'), @received_on, a.cabin_type, 'Reactive'
    FROM @gpio_alerts a
    JOIN [ems_shared].[mas].[alert_info] b WITH(NOLOCK) ON a.alert_id = b.alert_id
    WHERE a.is_alarm = 1
      AND b.is_active = 0
      AND EXISTS (
          SELECT 1
          FROM STRING_SPLIT(b.gateway_type_list, ',') s
          WHERE TRY_CAST(s.value AS INT) = @gateway_type
      )
      AND NOT EXISTS (
          SELECT 1
          FROM [ems_basic].[exi_trans].[exi_sys_traps_info] t WITH(NOLOCK)
          WHERE t.site_id = @site_id
            AND t.alarm_id = a.alert_id
            AND t.cabin_type = a.cabin_type
            AND t.is_resolved = 0
      );

    -- Resolve inactive alarms
    UPDATE t
    SET 
        alarm_status = 0,
        is_resolved = 1,
        updated_on = GETDATE(),
        received_on_utc = @utcdatetime,
        received_time_resolved = @received_on
    FROM [ems_basic].[exi_trans].[exi_sys_traps_info] t
    JOIN @gpio_alerts a ON t.alarm_id = a.alert_id AND t.cabin_type = a.cabin_type
    WHERE a.is_alarm = 0
      AND t.site_id = @site_id
      AND t.is_resolved = 0;

    SET @MsgId = 1;
    SET @Msg = 'Successfully processed GPIO alarms';

    COMMIT TRAN
END TRY
BEGIN CATCH
    ROLLBACK TRAN;
    SET @MsgId = ERROR_LINE();
    SET @Msg = ERROR_MESSAGE();
END CATCH

    SELECT @MsgId AS [MsgId], @Msg AS [Msg];
END