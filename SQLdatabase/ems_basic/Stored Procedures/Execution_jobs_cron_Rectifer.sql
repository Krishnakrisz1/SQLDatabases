
CREATE PROCEDURE [exi_trans].[Execution_jobs_cron_Rectifer] 
(
    @site_code VARCHAR(10),
    @controller_code VARCHAR(15),
    @rec_output_status INT,
    @high_power_status INT,
    @high_current_status INT,
    @high_load_status INT,
    @rectifier_comm_status INT,
    @incoming_voltage_low_alarm INT,
    @incoming_voltage_high_alarm INT,
    @phase_fail_alarm INT,
    @main_fail_alarm INT,
    @incoming_current_high_alarm INT,
    @overall_overload INT,
    @imbalance_status INT,	
    @received_on DATETIME
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE 
        @MsgId INT = 0, 
        @Msg VARCHAR(350) = '',
        @site_id INT, 
        @gateway_id INT, 
        @gateway_type INT, 
        @gateway_code VARCHAR(64) = '',
        @site_name VARCHAR(64) = '', 
        @utcoffset VARCHAR(10) = '+08:00', 
        @utcdatetime DATETIME, 
        @cabin_type VARCHAR(20),
        @ref_controlller_id int;

   BEGIN TRY
    BEGIN TRAN;

 
    SELECT 
        @site_id = site_id, 
        @gateway_id = gateway_id, 
        @gateway_code = gateway_code, 
        @utcoffset = ISNULL(utcoffset, '+08:00')
    FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

    SELECT @site_name = site_name,@gateway_type = ref_gateway_type
    FROM [ems_shared].[mas].[site_info]  WITH(NOLOCK)
    WHERE site_short_name = @site_code;

    SET @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

   
    SELECT TOP 1 @cabin_type = cabin_type,@ref_controlller_id  = controller_id
    FROM [ems_shared].[exi_mas].[site_controller_info] WITH(NOLOCK)
    WHERE ref_site = @site_id AND controller_code = @controller_code AND is_deleted = 0;

    
    DECLARE @Alarms TABLE (alarm_id INT, is_triggered BIT);

    INSERT INTO @Alarms
    VALUES
        (2, IIF(@rec_output_status = 1, 1, 0)),
        (3, IIF(@rec_output_status = 2, 1, 0)),
        (4, IIF(@rec_output_status = 3, 1, 0)),
        (5, @high_power_status),
        (8, @high_current_status),
        (9, @high_load_status),
        (10, IIF(@rectifier_comm_status = 1, 1, 0)),
        (11, IIF(@rectifier_comm_status = 2, 1, 0)),
        (12, @incoming_voltage_low_alarm),
        (13, @incoming_voltage_high_alarm),
        (14, @phase_fail_alarm),
        (15, @main_fail_alarm),
        (16, @incoming_current_high_alarm),
        (69, @overall_overload),
        (17, @imbalance_status);

 
    CREATE TABLE #ActiveAlerts (alert_id INT, alert_desc VARCHAR(255), ref_alert_severity INT);
    
    INSERT INTO #ActiveAlerts
    SELECT ai.alert_id, ai.alert_desc, ai.ref_alert_severity
    FROM @Alarms a
    JOIN [ems_shared].[mas].[alert_info] ai WITH(NOLOCK) ON a.alarm_id = ai.alert_id
    WHERE a.is_triggered = 1
      AND ai.is_active = 0
      AND EXISTS (
          SELECT 1
          FROM STRING_SPLIT(ai.gateway_type_list, ',') s
          WHERE TRY_CAST(s.value AS INT) = @gateway_type
      );

  
    INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] (
        ref_controller_id,controller_code, ref_gateway_code, ref_gateway, site_code, site_id_name, 
        alarm_id, alarm_desc, alarm_status, site_id, alarm_severity, 
        alarm_datetime, received_on, cabin_type, alert_type
    )
    SELECT 
        @ref_controlller_id,@controller_code, @gateway_code, @gateway_id, @site_code, @site_name,
        aa.alert_id, aa.alert_desc, 1, @site_id, aa.ref_alert_severity,
        FORMAT(@received_on, 'dd/MM/yy-HH:mm:ss'), @received_on, @cabin_type, 'Reactive'
    FROM #ActiveAlerts aa
    WHERE NOT EXISTS (
        SELECT 1
        FROM [ems_basic].[exi_trans].[exi_sys_traps_info] t WITH(NOLOCK)
        WHERE t.site_id = @site_id
          AND t.controller_code = @controller_code
          AND t.cabin_type = @cabin_type
          AND t.alarm_id = aa.alert_id
          AND t.alarm_status = 1
    );

   
    UPDATE t
    SET 
        alarm_status = 0,
        is_resolved = 1,
        updated_on = GETDATE(),
        received_on_utc = @utcdatetime,
        received_time_resolved = @received_on
    FROM [ems_basic].[exi_trans].[exi_sys_traps_info] t
    WHERE t.site_id = @site_id
      AND t.controller_code = @controller_code
      AND t.cabin_type = @cabin_type
      AND t.alarm_status = 1
      AND t.alarm_id IN (2,3,4,5,8,9,10,11,12,13,14,15,16,17,69)
      AND t.alarm_id NOT IN (SELECT alert_id FROM #ActiveAlerts);

    COMMIT TRAN;
END TRY
BEGIN CATCH
    ROLLBACK TRAN;
    SET @MsgId = -1;
    SET @Msg = ERROR_MESSAGE();
    SELECT @Msg AS ErrorMessage, @MsgId AS Status;
END CATCH
END
