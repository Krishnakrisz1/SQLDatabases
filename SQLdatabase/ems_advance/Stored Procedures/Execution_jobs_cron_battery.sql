
-- select * from [ems_basic].[exi_trans].[exi_sys_traps_info]

-- EXEC [trans].[Execution_jobs_cron_battery]'EMS000102','0','','0','','','0','','0','','0','','','0','','0','','2023-12-28 11:20:49.997'

CREATE PROCEDURE [trans].[Execution_jobs_cron_battery]
(
    @site_code varchar(10),
    @bt_hi_curr VARCHAR(255), -- high current
	@bt_name_of_hi_curr varchar(255), -- high current bt name
	@bt_hi_low_v VARCHAR(255), -- high or low volt  (1, 2, & 0)
	@bt_name_of_hi_v varchar(255), -- high volt bt name
	@bt_name_of_low_v varchar(255), -- low volt bt name
	@bt_soc VARCHAR(255), -- soc
	@bt_name_of_soc varchar(255), -- soc bt name
	@bt_soh VARCHAR(255), -- soh
	@bt_name_of_soh varchar(255), -- soh bt name
	@bt_hi_low_temp VARCHAR(255), -- high or low temp (1, 2, & 0)	
	@bt_name_of_hi_temp varchar(255), -- high temp bt name
	@bt_name_of_low_temp varchar(255), -- low temp bt name
	@bt_ov_dch VARCHAR(255), -- over discharge	
	@bt_name_of_ov_dch varchar(255), -- over discharge bt name
	@bt_ov_ch VARCHAR(255), -- over charge
	@bt_name_of_ov_ch varchar(255), -- over charge bt name
    @received_on varchar(30)
)
AS
BEGIN
DECLARE @MsgId INT, @Msg VARCHAR(350)
    BEGIN TRY
        BEGIN TRAN ----- Retrive necessary datas from diff tables -----
		        DECLARE @site_id INT, @gateway_id INT, @gateway_code VARCHAR(64) = '',@site_name VARCHAR(64) = '', @utcoffset VARCHAR(10) = '+08:00', @utcdatetime DATETIME, @alert_desc VARCHAR(255), @alarm_severity INT;
				 
				 SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
				 FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

				 SELECT @site_name = site_name
				 FROM [ems_shared].[mas].[site_info] where @site_code=site_short_name;

				 IF ISNULL(@utcoffset, '') = ''
				 SET @utcoffset = '+08:00';
				 
				 SELECT @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

				 
----- start of bt current -----
IF @bt_hi_curr IN ('0', '1')
BEGIN
    DECLARE @index nvarchar(255) = 1,
            @base_alert_bt_id INT = 293,
            @alert_bt_id INT,
            @alert_bt_ids VARCHAR(MAX) = '';

    WHILE @index <= 32
    BEGIN        
        DECLARE @battery_name NVARCHAR(255) = 'battery_' + CAST(@index AS NVARCHAR(10));
        IF @bt_name_of_hi_curr LIKE '%"' + @battery_name + '"%'
        BEGIN
            SET @alert_bt_id = @base_alert_bt_id + ((@index - 1) * 10);

            SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
            FROM [ems_shared].[mas].[alert_info]
            WHERE alert_id = @alert_bt_id;

			IF @bt_hi_curr = '1'
            BEGIN
                IF NOT EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
                               WHERE site_id = @site_id AND alarm_id = @alert_bt_id AND alarm_status = 1)
                BEGIN
                    INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                        (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id, alarm_severity, alarm_datetime, received_on)
                    VALUES
                        (@gateway_code, @gateway_id, @site_code, @site_name, @alert_bt_id, @alert_desc, 1, @site_id, @alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'), @received_on);

                    SET @MsgId = 1;
                    SET @Msg = 'Successfully Inserted bt_hi_curr';
                END
            END
            SET @alert_bt_ids = @alert_bt_ids + CAST(@alert_bt_id AS VARCHAR) + ',';         
        END
        SET @index = @index + 1;
    END
    IF LEN(@alert_bt_ids) > 0
    BEGIN
        SET @alert_bt_ids = LEFT(@alert_bt_ids, LEN(@alert_bt_ids) - 1);
    END

    IF EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
               WHERE site_id = @site_id AND alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids, ',')) AND alarm_status = 1 AND RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '3')
    BEGIN
        UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info]
        SET
            alarm_status = 0,
            is_resolved = 1,
            updated_on = GETDATE(),
            received_on_utc = @utcdatetime,
            received_time_resolved = @received_on
        WHERE
            site_id = @site_id AND received_time_resolved IS NULL AND alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids, ','))AND alarm_status = 1 AND RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '3';
    END
END
----- end of bt current -----
----- st of bt voltage -----
IF @bt_hi_low_v IN ('0', '1','2')
BEGIN
IF @bt_hi_low_v = '1'
BEGIN
    DECLARE @index_v1 nvarchar(255) = 1,
            @base_alert_bt_id_v1 INT = 294,
            @alert_bt_id_v1 INT,
            @alert_bt_ids_v1 VARCHAR(MAX) = '';

    WHILE @index_v1 <= 32
    BEGIN        
        DECLARE @battery_name_v1 NVARCHAR(255) = 'battery_' + CAST(@index_v1 AS NVARCHAR(10));
        IF @bt_name_of_hi_v LIKE '%"' + @battery_name_v1 + '"%'
        BEGIN
            SET @alert_bt_id_v1 = @base_alert_bt_id_v1 + ((@index_v1 - 1) * 10);

            SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
            FROM [ems_shared].[mas].[alert_info]
            WHERE alert_id = @alert_bt_id_v1;
 
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = @alert_bt_id_v1 and alarm_status = 1)
            BEGIN
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity,alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, @alert_bt_id_v1, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);
 
                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted bt_hi_low_v (high_v)'; 
            END 
SET @alert_bt_ids_v1 = @alert_bt_ids_v1 + CAST(@alert_bt_id_v1 AS VARCHAR) + ',';
end
SET @index_v1 = @index_v1 + 1;
end
end

IF @bt_hi_low_v = '2'
BEGIN
    DECLARE @index_v2 nvarchar(255) = 1,
            @base_alert_bt_id_v2 INT = 295,
            @alert_bt_id_v2 INT,
            @alert_bt_ids_v2 VARCHAR(MAX) = '';

    WHILE @index_v2 <= 32
    BEGIN        
        DECLARE @battery_name_v2 NVARCHAR(255) = 'battery_' + CAST(@index_v2 AS NVARCHAR(10));
        IF @bt_name_of_low_v LIKE '%"' + @battery_name_v2 + '"%'
        BEGIN
            SET @alert_bt_id_v2 = @base_alert_bt_id_v2 + ((@index_v2 - 1) * 10);

            SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
            FROM [ems_shared].[mas].[alert_info]
            WHERE alert_id = @alert_bt_id_v2; 

			if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = @alert_bt_id_v2 and alarm_status = 1)
            BEGIN
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity,alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, @alert_bt_id_v2, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);
 
                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted bt_hi_low_v (low - 219)'; 
            END
SET @alert_bt_ids_v2 = @alert_bt_ids_v2 + CAST(@alert_bt_id_v2 AS VARCHAR) + ',';
end
SET @index_v2 = @index_v2 + 1;
end
end

    IF LEN(@alert_bt_ids_v1) > 0
    BEGIN
        SET @alert_bt_ids_v1 = LEFT(@alert_bt_ids_v1, LEN(@alert_bt_ids_v1) - 1);
    END
	 IF LEN(@alert_bt_ids_v2) > 0
    BEGIN
		SET @alert_bt_ids_v2 = LEFT(@alert_bt_ids_v2, LEN(@alert_bt_ids_v2) - 1);
    END

    IF EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
               WHERE site_id = @site_id AND alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_v1, ',')) and alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_v2, ',')) 
				AND alarm_status = 1 AND (RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '4' or RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '5'))
    BEGIN
        UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info]
        SET
            alarm_status = 0,
            is_resolved = 1,
            updated_on = GETDATE(),
            received_on_utc = @utcdatetime,
            received_time_resolved = @received_on
        WHERE
            site_id = @site_id AND received_time_resolved IS NULL AND alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_v1, ',')) and alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_v2, ',')) 
			AND alarm_status = 1 AND (RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '4' or RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '5');
    END
END
----- end of bt voltage -----
----- st of bt SOC -----				 
IF @bt_soc IN ('0', '1')
BEGIN
    DECLARE @index_c nvarchar(255) = 1,
            @base_alert_bt_id_c INT = 296,
            @alert_bt_id_c INT,
            @alert_bt_ids_c VARCHAR(MAX) = '';

    WHILE @index_c <= 32
    BEGIN        
        DECLARE @battery_name_c NVARCHAR(255) = 'battery_' + CAST(@index_c AS NVARCHAR(10));
        IF @bt_name_of_soc LIKE '%"' + @battery_name_c + '"%'
        BEGIN
            SET @alert_bt_id_c = @base_alert_bt_id_c + ((@index_c - 1) * 10);

            SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
            FROM [ems_shared].[mas].[alert_info]
            WHERE alert_id = @alert_bt_id_c;

IF @bt_soc = '1'
		BEGIN
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = @alert_bt_id_c and alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, @alert_bt_id_c, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted bt_soc';
                END
            END
            SET @alert_bt_ids_c = @alert_bt_ids_c + CAST(@alert_bt_id_c AS VARCHAR) + ',';         
        END
        SET @index_c = @index_c + 1;
    END
    IF LEN(@alert_bt_ids_c) > 0
    BEGIN
        SET @alert_bt_ids_c = LEFT(@alert_bt_ids_c, LEN(@alert_bt_ids_c) - 1);
    END

    IF EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
               WHERE site_id = @site_id AND alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_c, ',')) AND alarm_status = 1 AND RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '6')
    BEGIN
        UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info]
        SET
            alarm_status = 0,
            is_resolved = 1,
            updated_on = GETDATE(),
            received_on_utc = @utcdatetime,
            received_time_resolved = @received_on
        WHERE
            site_id = @site_id AND received_time_resolved IS NULL AND alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_c, ','))AND alarm_status = 1 AND RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '6';
    END
END
----- end of bt SOC -----
----- st of bt SOH -----				 
IF @bt_soh IN ('0', '1')
BEGIN
    DECLARE @index_h nvarchar(255) = 1,
            @base_alert_bt_id_h INT = 297,
            @alert_bt_id_h INT,
            @alert_bt_ids_h VARCHAR(MAX) = '';

    WHILE @index_h <= 32
    BEGIN        
        DECLARE @battery_name_h NVARCHAR(255) = 'battery_' + CAST(@index_h AS NVARCHAR(10));
        IF @bt_name_of_soh LIKE '%"' + @battery_name_h + '"%'
        BEGIN
            SET @alert_bt_id_h = @base_alert_bt_id_h + ((@index_h - 1) * 10);

            SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
            FROM [ems_shared].[mas].[alert_info]
            WHERE alert_id = @alert_bt_id_h;

IF @bt_soh = '1'
		BEGIN
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = @alert_bt_id_h and alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, @alert_bt_id_h, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted bt_soh';
                END
            END
            SET @alert_bt_ids_h = @alert_bt_ids_h + CAST(@alert_bt_id_h AS VARCHAR) + ',';         
        END
        SET @index_h = @index_h + 1;
    END
    IF LEN(@alert_bt_ids_h) > 0
    BEGIN
        SET @alert_bt_ids_h = LEFT(@alert_bt_ids_h, LEN(@alert_bt_ids_h) - 1);
    END

    IF EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
               WHERE site_id = @site_id AND alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_h, ',')) AND alarm_status = 1 AND RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '7')
    BEGIN
        UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info]
        SET
            alarm_status = 0,
            is_resolved = 1,
            updated_on = GETDATE(),
            received_on_utc = @utcdatetime,
            received_time_resolved = @received_on
        WHERE
            site_id = @site_id AND received_time_resolved IS NULL AND alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_h, ','))AND alarm_status = 1 AND RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '7';
    END
END
----- end of bt SOH -----
----- st of bt Temp (PCB) -----
IF @bt_hi_low_temp IN ('0', '1','2')
BEGIN
IF @bt_hi_low_temp = '1'
BEGIN
    DECLARE @index_t1 nvarchar(255) = 1,
            @base_alert_bt_id_t1 INT = 298,
            @alert_bt_id_t1 INT,
            @alert_bt_ids_t1 VARCHAR(MAX) = '';

    WHILE @index_t1 <= 32
    BEGIN        
        DECLARE @battery_name_t1 NVARCHAR(255) = 'battery_' + CAST(@index_t1 AS NVARCHAR(10));
        IF @bt_name_of_hi_temp LIKE '%"' + @battery_name_t1 + '"%'
        BEGIN
            SET @alert_bt_id_t1 = @base_alert_bt_id_t1 + ((@index_t1 - 1) * 10);

            SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
            FROM [ems_shared].[mas].[alert_info]
            WHERE alert_id = @alert_bt_id_t1;

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = @alert_bt_id_t1 and alarm_status = 1)
            BEGIN
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity,alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, @alert_bt_id_t1, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);
 
                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted bt_hi_low_temp (high - 222)'; 
            END 			
SET @alert_bt_ids_t1 = @alert_bt_ids_t1 + CAST(@alert_bt_id_t1 AS VARCHAR) + ',';
end
SET @index_t1 = @index_t1 + 1;
end
end

 IF @bt_hi_low_temp = '2'
BEGIN
    DECLARE @index_t2 nvarchar(255) = 1,
            @base_alert_bt_id_t2 INT = 299,
            @alert_bt_id_t2 INT,
            @alert_bt_ids_t2 VARCHAR(MAX) = '';

    WHILE @index_t2 <= 32
    BEGIN        
        DECLARE @battery_name_t2 NVARCHAR(255) = 'battery_' + CAST(@index_t2 AS NVARCHAR(10));
        IF @bt_name_of_low_temp LIKE '%"' + @battery_name_t2 + '"%'
        BEGIN
            SET @alert_bt_id_t2 = @base_alert_bt_id_t2 + ((@index_t2 - 1) * 10);

            SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
            FROM [ems_shared].[mas].[alert_info]
            WHERE alert_id = @alert_bt_id_t2;

			if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = @alert_bt_id_t2 and alarm_status = 1)
            BEGIN
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity,alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, @alert_bt_id_t2, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);
 
                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted bt_hi_low_temp (low - 223)'; 
            END
SET @alert_bt_ids_t2 = @alert_bt_ids_t2 + CAST(@alert_bt_id_t2 AS VARCHAR) + ',';
end
SET @index_t2 = @index_t2 + 1;
end
end

    IF LEN(@alert_bt_ids_t1) > 0
    BEGIN
        SET @alert_bt_ids_t1 = LEFT(@alert_bt_ids_t1, LEN(@alert_bt_ids_t1) - 1);
    END
	 IF LEN(@alert_bt_ids_t2) > 0
    BEGIN
		SET @alert_bt_ids_t2 = LEFT(@alert_bt_ids_t2, LEN(@alert_bt_ids_t2) - 1);
    END

    IF EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
               WHERE site_id = @site_id AND alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_t1, ',')) and alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_t2, ',')) 
				AND alarm_status = 1 AND (RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '8' or RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '9'))
    BEGIN
        UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info]
        SET
            alarm_status = 0,
            is_resolved = 1,
            updated_on = GETDATE(),
            received_on_utc = @utcdatetime,
            received_time_resolved = @received_on
        WHERE
            site_id = @site_id AND received_time_resolved IS NULL AND alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_t1, ',')) and alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_t2, ',')) 
			AND alarm_status = 1 AND (RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '8' or RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '9');
    END
END
----- end of bt Temp (PCB) -----
----- st of bt over charge -----				 
IF @bt_ov_ch IN ('0', '1')
BEGIN
    DECLARE @index_ch nvarchar(255) = 1,
            @base_alert_bt_id_ch INT = 301,
            @alert_bt_id_ch INT,
            @alert_bt_ids_ch VARCHAR(MAX) = '';

    WHILE @index_ch <= 32
    BEGIN        
        DECLARE @battery_name_ch NVARCHAR(255) = 'battery_' + CAST(@index_ch AS NVARCHAR(10));
        IF @bt_name_of_ov_ch LIKE '%"' + @battery_name_ch + '"%'
        BEGIN
            SET @alert_bt_id_ch = @base_alert_bt_id_ch + ((@index_ch - 1) * 10);

            SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
            FROM [ems_shared].[mas].[alert_info]
            WHERE alert_id = @alert_bt_id_ch;

IF @bt_ov_ch = '1'
		BEGIN
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = @alert_bt_id_ch and alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, @alert_bt_id_ch, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted bt_ov_ch';
                END
            END
            SET @alert_bt_ids_ch = @alert_bt_ids_ch + CAST(@alert_bt_id_ch AS VARCHAR) + ',';         
        END
        SET @index_ch = @index_ch + 1;
    END
    IF LEN(@alert_bt_ids_ch) > 0
    BEGIN
        SET @alert_bt_ids_ch = LEFT(@alert_bt_ids_ch, LEN(@alert_bt_ids_ch) - 1);
    END

    IF EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
               WHERE site_id = @site_id AND alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_ch, ',')) AND alarm_status = 1 AND RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '1')
    BEGIN
        UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info]
        SET
            alarm_status = 0,
            is_resolved = 1,
            updated_on = GETDATE(),
            received_on_utc = @utcdatetime,
            received_time_resolved = @received_on
        WHERE
            site_id = @site_id AND received_time_resolved IS NULL AND alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_ch, ','))AND alarm_status = 1 AND RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '1';
    END
END
----- end of bt over charge -----
----- st of bt over discharge -----				 
IF @bt_ov_dch IN ('0', '1')
BEGIN
    DECLARE @index_dch nvarchar(255) = 1,
            @base_alert_bt_id_dch INT = 300,
            @alert_bt_id_dch INT,
            @alert_bt_ids_dch VARCHAR(MAX) = '';

    WHILE @index_dch <= 32
    BEGIN        
        DECLARE @battery_name_dch NVARCHAR(255) = 'battery_' + CAST(@index_dch AS NVARCHAR(10));
        IF @bt_name_of_ov_dch LIKE '%"' + @battery_name_dch + '"%'
        BEGIN
            SET @alert_bt_id_dch = @base_alert_bt_id_dch + ((@index_dch - 1) * 10);

            SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
            FROM [ems_shared].[mas].[alert_info]
            WHERE alert_id = @alert_bt_id_dch;

IF @bt_ov_dch = '1'
		BEGIN
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = @alert_bt_id_dch and alarm_status = 1)
            BEGIN
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, @alert_bt_id_dch, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted bt_ov_dch';
                END
            END
            SET @alert_bt_ids_dch = @alert_bt_ids_dch + CAST(@alert_bt_id_dch AS VARCHAR) + ',';         
        END
        SET @index_dch = @index_dch + 1;
    END
    IF LEN(@alert_bt_ids_dch) > 0
    BEGIN
        SET @alert_bt_ids_dch = LEFT(@alert_bt_ids_dch, LEN(@alert_bt_ids_dch) - 1);
    END

    IF EXISTS (SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
               WHERE site_id = @site_id AND alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_dch, ',')) AND alarm_status = 1 AND RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '0')
    BEGIN
        UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info]
        SET
            alarm_status = 0,
            is_resolved = 1,
            updated_on = GETDATE(),
            received_on_utc = @utcdatetime,
            received_time_resolved = @received_on
        WHERE
            site_id = @site_id AND received_time_resolved IS NULL AND alarm_id NOT IN (SELECT value FROM STRING_SPLIT(@alert_bt_ids_dch, ','))AND alarm_status = 1 AND RIGHT(CAST(alarm_id AS VARCHAR(255)), 1) = '0';
    END
END
----- end of bt over discharge -----

COMMIT TRAN
	END TRY
		BEGIN CATCH
			ROLLBACK TRAN
			 SET @MsgId = ERROR_LINE()
			 SET @Msg = ERROR_MESSAGE()
    END CATCH

    SELECT @MsgId AS [MsgId], @Msg AS [Msg]
END
