
-- Exec [trans].[Execution_jobs_grid_voltage_and_pf_alarm] 'IN-1019565',1,1,1,1,'2025-06-21 12:14:555'
CREATE PROCEDURE [trans].[Execution_jobs_grid_voltage_and_pf_alarm]

(
     @site_code varchar(10),
	 @voltage_low_alert_status Int,
	 @voltage_high_alert_status Int,
     @low_pf_alert_status Int,
     @high_pf_alert_status Int,
	  @received_on varchar(30)
)
AS
BEGIN
BEGIN TRY
    BEGIN TRAN

    DECLARE 
        @site_id INT, @gateway_id INT, @gateway_code VARCHAR(64) = '', @site_name VARCHAR(64) = '',
        @utcoffset VARCHAR(10) = '+08:00', @gateway_type INT, @utcdatetime DATETIME,
        @MsgId INT = 1, @Msg VARCHAR(350) = 'Successfully processed all alerts';

    SELECT 
        @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code,
        @utcoffset = ISNULL(utcoffset, '+08:00')
    FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

    SELECT @site_name = site_name, @gateway_type = ref_gateway_type
    FROM [ems_shared].[mas].[site_info]  WITH(NOLOCK)
    WHERE site_short_name = @site_code;

    SET @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

    DECLARE @Alerts TABLE (
        AlertID INT PRIMARY KEY, OpenStatus BIT, AlertDesc VARCHAR(255),
        AlarmSeverity INT, is_active INT
    );

    INSERT INTO @Alerts (AlertID, OpenStatus)
    VALUES
        (18, @voltage_low_alert_status),
        (19, @voltage_high_alert_status),
        (20, @low_pf_alert_status),
        (21, @high_pf_alert_status);

    UPDATE A
    SET 
        AlertDesc = B.alert_desc,
        AlarmSeverity = B.ref_alert_severity,
        is_active = B.is_active
    FROM @Alerts A
    JOIN [ems_shared].[mas].[alert_info] B  WITH(NOLOCK) ON A.AlertID = B.alert_id
    AND EXISTS (
        SELECT 1 
        FROM STRING_SPLIT(B.gateway_type_list, ',') s  
        WHERE TRY_CAST(s.value AS INT) = @gateway_type
    );

    MERGE INTO [ems_basic].[exi_trans].[exi_sys_traps_info] AS Target
    USING (
        SELECT AlertID, OpenStatus, AlertDesc, AlarmSeverity, is_active
        FROM @Alerts
    ) AS Source (AlertID, OpenStatus, AlertDesc, AlarmSeverity, is_active)
    ON Target.site_id = @site_id AND Target.alarm_id = Source.AlertID AND Target.alarm_status = 1
    WHEN MATCHED AND Source.OpenStatus = 0 THEN
        UPDATE SET
            alarm_status = 0,
            is_resolved = 1,
            updated_on = GETDATE(),
            received_on_utc = @utcdatetime,
            received_time_resolved = @received_on
    WHEN NOT MATCHED BY TARGET AND Source.OpenStatus = 1 AND is_active = 0 THEN
        INSERT (
            ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, 
            alarm_status, site_id, alarm_severity, alarm_datetime, received_on, alert_type
        )
        VALUES (
            @gateway_code, @gateway_id, @site_code, @site_name, AlertID, AlertDesc,
            1, @site_id, AlarmSeverity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
            @received_on, 'Reactive'
        );

    COMMIT TRAN
END TRY
BEGIN CATCH
    ROLLBACK TRAN
    SET @MsgId = ERROR_LINE()
    SET @Msg = ERROR_MESSAGE()
END CATCH

    SELECT @MsgId AS [MsgId], @Msg AS [Msg]

End