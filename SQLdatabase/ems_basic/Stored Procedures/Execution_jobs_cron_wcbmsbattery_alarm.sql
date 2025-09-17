
-- Exec  [exi_trans].[Execution_jobs_cron_wcbmsbattery_alarm]'IN-1019565','IN-1019565',186,1,0,1,0,0,1,'Cabin A','2025-06-02 16:53:33.000'
CREATE PROCEDURE [exi_trans].[Execution_jobs_cron_wcbmsbattery_alarm] (
	@site_code VARCHAR(20),
	@controller_code VARCHAR(20),
	@controller_id  Int,
	@battery_volt_high_alert_status  Int,
	@battery_volt_low_alert_status Int,
	@battery_temperature_low_alert_status  Int,
	@battery_temperature_high_alert_status  Int,
	@battery_soc_status  Int,
	@battery_lost_status  Int,
	@cabin_type VARCHAR(10)
	,@received_on VARCHAR(30)
	)
AS
BEGIN
DECLARE @MsgId INT, @Msg VARCHAR(350)

BEGIN TRY
    BEGIN TRAN;

    DECLARE 
        @site_id INT,
        @gateway_id INT,
        @gateway_code VARCHAR(64) = '',
        @site_name VARCHAR(64) = '',
        @utcoffset VARCHAR(10) = '+08:00',
        @utcdatetime DATETIME,
        @gateway_type INT ;

    -- Get site and gateway info
    SELECT 
        @site_id = si.site_id,
        @gateway_id = gateway_id,
        @gateway_code = gateway_code,
        @utcoffset = ISNULL(utcoffset, '+08:00'),
        @gateway_type = si.ref_gateway_type,
        @controller_code = '', 
        @controller_id = 0    
    FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code)
    JOIN [ems_shared].[mas].[site_info] si WITH(NOLOCK) ON si.site_short_name = @site_code;

    SET @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

   
    DECLARE @Alerts TABLE (
        alert_id INT PRIMARY KEY,
        status BIT
    );

    INSERT INTO @Alerts (alert_id, status)
    VALUES
        (36, CASE WHEN @battery_volt_high_alert_status = '1' THEN 1 ELSE 0 END),
        (37, CASE WHEN @battery_volt_low_alert_status = '1' THEN 1 ELSE 0 END),
        (39, CASE WHEN @battery_temperature_high_alert_status = '1' THEN 1 ELSE 0 END),
        (40, CASE WHEN @battery_temperature_low_alert_status = '1' THEN 1 ELSE 0 END),
        (38, CASE WHEN @battery_soc_status = '1' THEN 1 ELSE 0 END),
        (41, CASE WHEN @battery_lost_status = '1' THEN 1 ELSE 0 END);

  
    DECLARE @ProcessedAlerts TABLE (
        alert_id INT PRIMARY KEY,
        status BIT,
        alert_desc VARCHAR(255),
        alarm_severity INT
    );

    INSERT INTO @ProcessedAlerts
    SELECT A.alert_id, A.status, B.alert_desc, B.ref_alert_severity
    FROM @Alerts A
    JOIN [ems_shared].[mas].[alert_info] B WITH(NOLOCK) 
        ON A.alert_id = B.alert_id
    WHERE B.is_active = 0
      AND EXISTS (
          SELECT 1
          FROM STRING_SPLIT(B.gateway_type_list, ',') s
          WHERE TRY_CAST(s.value AS INT) = @gateway_type
      );


    INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] (
        ref_gateway_code, ref_gateway, site_code, site_id_name, controller_code, ref_controller_id,
        alarm_id, alarm_desc, alarm_status, site_id, alarm_severity, alarm_datetime, received_on, cabin_type, alert_type
    )
    SELECT 
        @gateway_code, @gateway_id, @site_code, @site_name, @controller_code, @controller_id,
        P.alert_id, P.alert_desc, 1, @site_id, P.alarm_severity,
        FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'), @received_on, @cabin_type, 'Reactive'
    FROM @ProcessedAlerts P
    WHERE P.status = 1
      AND NOT EXISTS (
          SELECT 1
          FROM [ems_basic].[exi_trans].[exi_sys_traps_info] WITH(NOLOCK)
          WHERE site_id = @site_id
            AND alarm_id = P.alert_id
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
    FROM [ems_basic].[exi_trans].[exi_sys_traps_info] T
    INNER JOIN @ProcessedAlerts P ON T.alarm_id = P.alert_id
    WHERE P.status = 0
      AND T.alarm_status = 1
      AND T.site_id = @site_id
      AND T.cabin_type = @cabin_type
      AND T.received_time_resolved IS NULL;

    SET @MsgId = 1;
   SET @Msg = 'Successfully Executed WCMS alerts';

    COMMIT TRAN;
END TRY
BEGIN CATCH
    ROLLBACK TRAN;
    SET @MsgId = ERROR_LINE();
    SET @Msg = ERROR_MESSAGE();
END CATCH;
END
