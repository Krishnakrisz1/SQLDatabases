
-- EXEC [ems_advance].[trans].[Execution_jobs_cron_ac_hex_fcu_io]'EMS101956','0','0','0','0','0','0','2023-12-28 11:20:49.997'

-- select * from [ems_basic].[exi_trans].[exi_sys_traps_info]

-- select *  FROM [ems_shared].[mas].[alert_info]

CREATE PROCEDURE [trans].[Execution_jobs_cron_ac_hex_fcu_io] 
(
    @site_code varchar(10),
	@MIp3 VARCHAR(255),
	@MIp4 VARCHAR(255),
	@MIp5 VARCHAR(255),
	@MIp6 VARCHAR(255),
	@MIp7 VARCHAR(255),
	@MIp8 VARCHAR(255),
    @received_on varchar(30)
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

        IF ISNULL(@utcoffset, '') = ''
            SET @utcoffset = '+08:00';

        SELECT @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

IF @MIp3 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 622;

IF @MIp3 = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 622 and alarm_status = 1)

            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                 alarm_status = 0,
                 is_resolved = 1,
                 updated_on = GETDATE(),
                 received_on_utc = @utcdatetime,
                 received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND alarm_id = 622 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip3';
        END
        ELSE IF @MIp3 = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 622	and alarm_status = 1)
            BEGIN
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity,alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 622, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip3 ';

            END
End

IF @MIp4 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 623;	

		IF @MIp4 = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 623	and alarm_status = 1)

            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                 alarm_status = 0,
                 is_resolved = 1,
                 updated_on = GETDATE(),
                 received_on_utc = @utcdatetime,
                 received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND alarm_id = 623 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip4';
        END
        ELSE IF @MIp4 = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 623	and alarm_status = 1)
            BEGIN
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 623, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip4';

            END
End

IF @MIp5 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 624;	

		IF @MIp5 = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 624	and alarm_status = 1)

            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                 alarm_status = 0,
                 is_resolved = 1,
                 updated_on = GETDATE(),
                 received_on_utc = @utcdatetime,
                 received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND alarm_id = 624 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip5';
        END
        ELSE IF @MIp5 = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 624	and alarm_status = 1)
            BEGIN
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 624, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip5';

            END
End

IF @MIp6 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 625;	

		IF @MIp6 = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 625	and alarm_status = 1)

            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                 alarm_status = 0,
                 is_resolved = 1,
                 updated_on = GETDATE(),
                 received_on_utc = @utcdatetime,
                 received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND alarm_id = 625 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip6';
        END
        ELSE IF @MIp6 = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 625	and alarm_status = 1)
            BEGIN
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 625, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip6';

            END
End

IF @MIp7 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 626;		

		IF @MIp7 = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 626	and alarm_status = 1)

            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                 alarm_status = 0,
                 is_resolved = 1,
                 updated_on = GETDATE(),
                 received_on_utc = @utcdatetime,
                 received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND alarm_id = 626 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip7';
        END
        ELSE IF @MIp7 = '1'
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 626	and alarm_status = 1)
            BEGIN
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 626, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip7';

            END
End

IF @MIp8 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 627;	

		IF @MIp8 = '0'
        BEGIN
			if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 627 and alarm_status = 1)
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                 alarm_status = 0,
                 is_resolved = 1,
                 updated_on = GETDATE(),
                 received_on_utc = @utcdatetime,
                 received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND alarm_id = 627 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip8';
        END
        ELSE IF @MIp8 = '1'
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 627 and alarm_status = 1)
            BEGIN
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 627, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip8';

            END
End

        COMMIT TRAN
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN
        SET @MsgId = ERROR_LINE()
        SET @Msg = ERROR_MESSAGE()
    END CATCH

    SELECT @MsgId AS [MsgId], @Msg AS [Msg]
END
