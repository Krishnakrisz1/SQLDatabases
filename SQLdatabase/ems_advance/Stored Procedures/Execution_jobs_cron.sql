-- EXEC [ems_advance].[trans].[Execution_jobs_cron]'EMS101956','1','0','0','0','0','0','0','0','0','2023-12-28 11:20:49.997'


-- DELETE FROM [ems_basic].[exi_trans].[exi_sys_traps_info] WHERE alarm_id=256 ;


-- select * from [ems_basic].[exi_trans].[exi_sys_traps_info]


-- select *  FROM [ems_shared].[mas].[alert_info]


CREATE PROCEDURE [trans].[Execution_jobs_cron] 
(
    @site_code varchar(10),
    @MIp1 VARCHAR(255),
	@MIp2 VARCHAR(255),
	@MIp3 VARCHAR(255),
	@MIp4 VARCHAR(255),
	@MIp5 VARCHAR(255),
	@MIp6 VARCHAR(255),
	@MIp7 VARCHAR(255),
	@MIp8 VARCHAR(255),
	@MR1 VARCHAR(255),
	@MR2 VARCHAR(255),
	@MR3 VARCHAR(255),
	@MR4 VARCHAR(255),
	@MR8 VARCHAR(255),
    @received_on varchar(30)
)
AS
BEGIN
    DECLARE @MsgId INT, @Msg VARCHAR(350)
    
    BEGIN TRY
        BEGIN TRAN

        DECLARE @site_id INT, @gateway_id INT, @gateway_code VARCHAR(64) = '',@site_name VARCHAR(64) = '', @utcoffset VARCHAR(10) = '+08:00', @utcdatetime DATETIME, @alert_desc VARCHAR(255), @alarm_severity INT,
		@cabin_type varchar(100) = 'Cabin A';

        SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
        FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

		SELECT @site_name = site_name
        FROM [ems_shared].[mas].[site_info] where @site_code=site_short_name;
	--	select * from [ems_shared].[mas].[site_info] 
        IF ISNULL(@utcoffset, '') = ''
            SET @utcoffset = '+08:00';

        SELECT @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

IF @MIp1 IN ('0', '1')
BEGIN
    -- Retrieve data from [ems_shared].[mas].[alert_info] based on alert_id for Door Open = 1, Close = 0
    SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
    FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
    WHERE alert_id = 256;

	
    IF @MIp1 = '0'
    BEGIN
        -- Update existing record for mip1
	if  exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 256
		and alarm_status = 1)
		
        UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
        SET 
            alarm_status = 0,
            is_resolved = 1,
            updated_on = GETDATE(),
            received_on_utc = @utcdatetime,
            received_time_resolved = @received_on
        WHERE 
            site_id = @site_id AND
            alarm_id = 256 and received_time_resolved IS NULL;


        SET @MsgId = 1
        SET @Msg = 'Successfully updated mip1 - Cabin A Door';
    END
    ELSE IF @MIp1 = '1'
		BEGIN
			-- Use the MERGE statement for better readability and performance
   	if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 256
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on, cabin_type )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 256, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on, @cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1 - Cabin A Door';

            END
           
            
        END
 END

IF @MIp2 IN ('0', '1')
 BEGIN
		 -- Retrieve data from [ems_shared].[mas].[alert_info] based on alert_id for Smoke On = 0, Off = 1
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 259;

		

	IF @MIp2 = '1'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 259
		and alarm_status = 1)
            -- Update existing record
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND
                alarm_id = 259 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip2 - Cabin A Smoke';
        END
        ELSE IF @MIp2 = '0'

		--- select * from [ems_basic].[exi_trans].[exi_sys_traps_info] 
		BEGIN
			-- Use the MERGE statement for better readability and performance
			if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
			where site_id = @site_id and alarm_id = 259
			and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on, cabin_type )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 259, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on, @cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip2 - Cabin A Smoke';

            END
           
            
        END
		
End

IF @MIp3 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 258;

		


		  IF @MIp3 = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 258
		and alarm_status = 1)
            -- Update existing record
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND
                alarm_id = 258 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip3 - Grounding Sensor';
        END
        ELSE IF @MIp3 = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 258
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity,alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 258, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on, @cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip3 - Grounding Sensor';

            END
End

-- ARS RECTI
IF @MIp4 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 255;

		

		IF @MIp4 = '1'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 255
		and alarm_status = 1)
            -- Update existing record
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND
                alarm_id = 255 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip4 - ARS Recti';
        END
        ELSE IF @MIp4 = '0'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 255
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 255, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip4 = Cabin A ARS Recti';

            END
End

IF @MIp5 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 628;

		IF @MIp5 = '1'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 628	and alarm_status = 1)

            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                 alarm_status = 0,
                 is_resolved = 1,
                 updated_on = GETDATE(),
                 received_on_utc = @utcdatetime,
                 received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND alarm_id = 628 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip5 - Cabin A ARS 2';
        END
        ELSE IF @MIp5 = '0'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 628	and alarm_status = 1)
            BEGIN
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 628, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip5 - Cabin A ARS 2';
            END
End

IF @MIp6 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]  WITH(NOLOCK)
        WHERE alert_id = 253;	

		IF @MIp6 = '1'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 253	and alarm_status = 1)

            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                 alarm_status = 0,
                 is_resolved = 1,
                 updated_on = GETDATE(),
                 received_on_utc = @utcdatetime,
                 received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND alarm_id = 253 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip6 - Cabin A SPD';
        END
        ELSE IF @MIp6 = '0'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 253	and alarm_status = 1)
            BEGIN
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 253, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip6 - Cabin A SPD';
            END
End

IF @MIp7 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 650;

		

		IF @MIp7 = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 650
		and alarm_status = 1)
            -- Update existing record
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,
                updated_on = GETDATE(),                
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND
                alarm_id = 650 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip7 - Cabin B Door';
        END
        ELSE IF @MIp7 = '1'
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 650
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 650, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip7 - Cabin B Door';

            END
End

IF @MIp8 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 651;

		

		IF @MIp8 = '1'
        BEGIN
            -- Update existing record
			if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 651
		and alarm_status = 1)
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND
                alarm_id = 651 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip8 - Cabin B Smoke';
        END
        ELSE IF @MIp8 = '0'
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 651
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 651, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip8 - Cabin B Smoke';

            END


End

IF @MR1 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 290;

		

		IF @MR1 = '1'
        BEGIN
            -- Update existing record
			if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 290
		and alarm_status = 1)
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND
                alarm_id = 290 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated m_r1 - AIRCON 1';
        END
        ELSE IF @MR1 = '0'
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 290
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 290, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted m_r1 - AIRCON 1';

            END


End

IF @MR2 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 291;

		

		IF @MR2 = '1'
        BEGIN
            -- Update existing record
			if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 291
		and alarm_status = 1)
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND
                alarm_id = 291 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated m_r2 - AIRCON 2';
        END
        ELSE IF @MR2 = '0'
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 291
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 291, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted m_r2 - AIRCON 2';

            END


End

IF @MR3 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 292;		

		IF @MR3 = '1'
        BEGIN
            -- Update existing record
			if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 292
		and alarm_status = 1)
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND
                alarm_id = 292 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated m_r3 - AIRCON 3';
        END
        ELSE IF @MR3 = '0'
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 292
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 292, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted m_r3 - AIRCON 3';

            END
End

IF @MR4 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 638;		

		IF @MR4 = '1'
        BEGIN
            -- Update existing record
			if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 638
		and alarm_status = 1)
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND
                alarm_id = 638 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated m_r4 - AIRCON 4';
        END
        ELSE IF @MR4 = '0'
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 638
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 638, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted m_r4 - AIRCON 4';

            END
End

IF @MR8 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 629;

		

		IF @MR8 = '0'
        BEGIN
            -- Update existing record
			if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 629
		and alarm_status = 1)
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id AND
                alarm_id = 629 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated m_r8 - DG';
        END
        ELSE IF @MR8 = '1'
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 629
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 629, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted m_r8 - DG';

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
