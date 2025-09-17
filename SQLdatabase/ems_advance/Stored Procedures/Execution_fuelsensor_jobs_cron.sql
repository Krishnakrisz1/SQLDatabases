-- EXEC [ems_advance].[trans].[Execution_fuelsensor_jobs_cron]'IND-00001','0','2024-12-06 14:00:49.997'


-- select FROM [ems_basic].[exi_trans].[exi_sys_traps_info] WHERE alarm_id = 645;


-- select * from [ems_basic].[exi_trans].[exi_sys_traps_info]


-- select *  FROM [ems_shared].[mas].[alert_info]

-- Exec  [trans].[Execution_fuelsensor_jobs_cron] 'IN-1019569','1', GETDATE();


CREATE PROCEDURE [trans].[Execution_fuelsensor_jobs_cron] 
(
    @site_code varchar(10),
	@is_below_critical int,
    @received_on varchar(30)
)
AS
BEGIN
    DECLARE @MsgId INT, @Msg VARCHAR(350)
    
 BEGIN TRY BEGIN TRAN
    DECLARE @site_id INT, @gateway_id INT,@gateway_type Int,@gateway_code VARCHAR(64)='',@site_name VARCHAR(64)='',
	@utcoffset VARCHAR(10)='+08:00',@utcdatetime DATETIME,@alert_desc VARCHAR(255),@alarm_severity INT ,@is_active Int;

    SELECT @site_id=site_id,@gateway_id=gateway_id,@gateway_code=gateway_code,@utcoffset=ISNULL(utcoffset,'+08:00')
    FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

    SELECT @site_name=site_name,@gateway_type = ref_gateway_type 
	FROM [ems_shared].[mas].[site_info]  WITH(NOLOCK) WHERE site_short_name=@site_code;

    SET @utcdatetime=[ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset);

    IF @is_below_critical IN('0','1') 
	BEGIN
        SELECT TOP 1 @alert_desc=alert_desc,@alarm_severity=ref_alert_severity,@is_active = ai.is_active 
        FROM [ems_shared].[mas].[alert_info] ai  WITH(NOLOCK)
        WHERE ai.alert_id=51 AND ai.is_active=0
          AND EXISTS(SELECT 1 FROM STRING_SPLIT(ai.gateway_type_list,',') s 
                     WHERE TRY_CAST(s.value AS INT)=(SELECT ref_gateway_type FROM [ems_shared].[mas].[site_info]  WITH(NOLOCK) WHERE site_short_name=@site_code));

        IF @is_below_critical='0'
            UPDATE t SET alarm_status=0,
			is_resolved=1,
			updated_on=GETDATE(),
			received_on_utc=@utcdatetime,
			received_time_resolved=@received_on
            FROM [ems_basic].[exi_trans].[exi_sys_traps_info] t  WITH(NOLOCK)
            WHERE t.site_id=@site_id AND t.alarm_id=51   AND t.alarm_status=1 AND t.received_time_resolved IS NULL;

        ELSE IF @is_below_critical='1' and @is_active = 0 AND 
		NOT EXISTS(SELECT 1 FROM [ems_basic].[exi_trans].[exi_sys_traps_info]  WITH(NOLOCK)
        WHERE site_id=@site_id AND alarm_id=51 AND alarm_status=1 )
            INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                (ref_gateway_code,ref_gateway,site_code,site_id_name,alarm_id,alarm_desc,alarm_status,site_id,alarm_severity,alarm_datetime,received_on,alert_type)
            VALUES
                (@gateway_code,@gateway_id,@site_code,@site_name,51,@alert_desc,1,@site_id,@alarm_severity,FORMAT(CAST(@received_on AS DATETIME),'dd/MM/yy-HH:mm:ss'),@received_on, 'Reactive');

        SET @MsgId=1; SET @Msg='Successfully processed Low Fuel alert';
    END

    COMMIT TRAN
    END TRY
   BEGIN CATCH ROLLBACK TRAN; SET @MsgId=ERROR_LINE(); SET @Msg=ERROR_MESSAGE(); END CATCH

    SELECT @MsgId AS [MsgId], @Msg AS [Msg]

END