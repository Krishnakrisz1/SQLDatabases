-- EXEC [ems_advance].[trans].[Execution_io_jobs_cron]'IND-00001','0','2024-12-06 14:00:49.997'


-- select FROM [ems_basic].[exi_trans].[exi_sys_traps_info] WHERE alarm_id=644 ;


-- select * from [ems_basic].[exi_trans].[exi_sys_traps_info]


-- select *  FROM [ems_shared].[mas].[alert_info]


CREATE PROCEDURE [trans].[Execution_io_jobs_cron] 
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
    @received_on varchar(30)
)
AS
BEGIN
    DECLARE @MsgId INT, @Msg VARCHAR(350)
    
    BEGIN TRY
        BEGIN TRAN

        DECLARE @site_id INT, @gateway_id INT, @gateway_code VARCHAR(64) = '',@site_name VARCHAR(64) = '', @utcoffset VARCHAR(10) = '+08:00', @utcdatetime DATETIME, @alert_desc VARCHAR(255), @alarm_severity INT,
		@cabin_type varchar(100) = 'Cabin B';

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
			WHERE alert_id = 652;

	
			IF @MIp1 = '1'
			BEGIN
				-- Update existing record for mip1
			if  exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
				where site_id = @site_id and alarm_id = 652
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
					alarm_id = 652 and received_time_resolved IS NULL;


				SET @MsgId = 1
				SET @Msg = 'Successfully updated mip1 - Cabin B ARS Recti';
			END
			ELSE IF @MIp1 = '0'
				BEGIN
					-- Use the MERGE statement for better readability and performance
   			if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
				where site_id = @site_id and alarm_id = 652
				and alarm_status = 1)
					BEGIN
						-- Update the existing record for mip1
					   INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
							(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
						VALUES 
							(@gateway_code, @gateway_id, @site_code, @site_name, 652, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

						SET @MsgId = 1;
						SET @Msg = 'Successfully Inserted mip1 - Cabin B ARS Recti';

					END
           
            
				END
		 END

		 IF @MIp2 IN ('0', '1')
			BEGIN
				-- Retrieve data from [ems_shared].[mas].[alert_info] based on alert_id for Door Open = 1, Close = 0
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
				WHERE alert_id = 653;

	
				IF @MIp2 = '1'
				BEGIN
					-- Update existing record for mip1
				if  exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
					where site_id = @site_id and alarm_id = 653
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
						alarm_id = 653 and received_time_resolved IS NULL;


					SET @MsgId = 1
					SET @Msg = 'Successfully updated mip2 - Cabin B ARS 2';
				END
				ELSE IF @MIp2 = '0'
					BEGIN
						-- Use the MERGE statement for better readability and performance
   				if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
					where site_id = @site_id and alarm_id = 653
					and alarm_status = 1)
						BEGIN
							-- Update the existing record for mip1
						   INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
								(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
							VALUES 
								(@gateway_code, @gateway_id, @site_code, @site_name, 653, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

							SET @MsgId = 1;
							SET @Msg = 'Successfully Inserted mip2 - Cabin B ARS 2';

						END
           
            
					END
			 END

			 IF @MIp3 IN ('0', '1')
			 BEGIN
					SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
					FROM [ems_shared].[mas].[alert_info]  WITH(NOLOCK)
					WHERE alert_id = 654;	

					IF @MIp3 = '1'
					BEGIN

					if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
					where site_id = @site_id and alarm_id = 654	and alarm_status = 1)

						UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
						SET 
							 alarm_status = 0,
							 is_resolved = 1,
							 updated_on = GETDATE(),
							 received_on_utc = @utcdatetime,
							 received_time_resolved = @received_on
						WHERE 
							site_id = @site_id AND alarm_id = 654 and received_time_resolved IS NULL;

						SET @MsgId = 1
						SET @Msg = 'Successfully updated mip3 - Cabin B SPD';
					END
					ELSE IF @MIp3 = '0'

					if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
					where site_id = @site_id and alarm_id = 654	and alarm_status = 1)
						BEGIN
							INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
								(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
							VALUES 
								(@gateway_code, @gateway_id, @site_code, @site_name, 654, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

							SET @MsgId = 1;
							SET @Msg = 'Successfully Inserted mip3 - Cabin B SPD';
						END
			End
		 
		 IF @MIp4 IN ('0', '1')
			 BEGIN
					SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
					FROM [ems_shared].[mas].[alert_info]  WITH(NOLOCK)
					WHERE alert_id = 276;	

					IF @MIp4 = '1'
					BEGIN

					if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
					where site_id = @site_id and alarm_id = 276	and alarm_status = 1)

						UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
						SET 
							 alarm_status = 0,
							 is_resolved = 1,
							 updated_on = GETDATE(),
							 received_on_utc = @utcdatetime,
							 received_time_resolved = @received_on
						WHERE 
							site_id = @site_id AND alarm_id = 276 and received_time_resolved IS NULL;

						SET @MsgId = 1
						SET @Msg = 'Successfully updated mip4 -  Low pressure alarm';
					END
					ELSE IF @MIp4 = '0'

					if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
					where site_id = @site_id and alarm_id = 276	and alarm_status = 1)
						BEGIN
							INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
								(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
							VALUES 
								(@gateway_code, @gateway_id, @site_code, @site_name, 276, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

							SET @MsgId = 1;
							SET @Msg = 'Successfully Inserted mip4 -  Low pressure alarm';
						END
			End

			IF @MIp5 IN ('0', '1')
			 BEGIN
					SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
					FROM [ems_shared].[mas].[alert_info]  WITH(NOLOCK)
					WHERE alert_id = 277;	

					IF @MIp5 = '1'
					BEGIN

					if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
					where site_id = @site_id and alarm_id = 277	and alarm_status = 1)

						UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
						SET 
							 alarm_status = 0,
							 is_resolved = 1,
							 updated_on = GETDATE(),
							 received_on_utc = @utcdatetime,
							 received_time_resolved = @received_on
						WHERE 
							site_id = @site_id AND alarm_id = 277 and received_time_resolved IS NULL;

						SET @MsgId = 1
						SET @Msg = 'Successfully updated mip5 - High water temperature alarm';
					END
					ELSE IF @MIp5 = '0'

					if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
					where site_id = @site_id and alarm_id = 277	and alarm_status = 1)
						BEGIN
							INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
								(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
							VALUES 
								(@gateway_code, @gateway_id, @site_code, @site_name, 277, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

							SET @MsgId = 1;
							SET @Msg = 'Successfully Inserted mip5 - High water temperature alarm';
						END
			End

			IF @MIp6 IN ('0', '1')
			 BEGIN
					SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
					FROM [ems_shared].[mas].[alert_info]  WITH(NOLOCK)
					WHERE alert_id = 280;	

					IF @MIp6 = '1'
					BEGIN

					if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
					where site_id = @site_id and alarm_id = 280	and alarm_status = 1)

						UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
						SET 
							 alarm_status = 0,
							 is_resolved = 1,
							 updated_on = GETDATE(),
							 received_on_utc = @utcdatetime,
							 received_time_resolved = @received_on
						WHERE 
							site_id = @site_id AND alarm_id = 280 and received_time_resolved IS NULL;

						SET @MsgId = 1
						SET @Msg = 'Successfully updated mip6 - Overspeed alarm & Earth Leakage Alarm';
					END
					ELSE IF @MIp6 = '0'

					if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
					where site_id = @site_id and alarm_id = 280	and alarm_status = 1)
						BEGIN
							INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
								(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
							VALUES 
								(@gateway_code, @gateway_id, @site_code, @site_name, 280, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

							SET @MsgId = 1;
							SET @Msg = 'Successfully Inserted mip6 - Overspeed alarm & Earth Leakage Alarm';
						END
			End

			IF @MIp7 IN ('0', '1')
			 BEGIN
					SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
					FROM [ems_shared].[mas].[alert_info]  WITH(NOLOCK)
					WHERE alert_id = 279;	

					IF @MIp7 = '1'
					BEGIN

					if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
					where site_id = @site_id and alarm_id = 279	and alarm_status = 1)

						UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
						SET 
							 alarm_status = 0,
							 is_resolved = 1,
							 updated_on = GETDATE(),
							 received_on_utc = @utcdatetime,
							 received_time_resolved = @received_on
						WHERE 
							site_id = @site_id AND alarm_id = 279 and received_time_resolved IS NULL;

						SET @MsgId = 1
						SET @Msg = 'Successfully updated mip7 - Failed to Start Alarm';
					END
					ELSE IF @MIp7 = '0'

					if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
					where site_id = @site_id and alarm_id = 279	and alarm_status = 1)
						BEGIN
							INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
								(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
							VALUES 
								(@gateway_code, @gateway_id, @site_code, @site_name, 279, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

							SET @MsgId = 1;
							SET @Msg = 'Successfully Inserted mip7 - Failed to Start Alarm';
						END
			End

		IF @MIp8 IN ('0', '1')
		BEGIN
			-- Retrieve data from [ems_shared].[mas].[alert_info] based on alert_id
			SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
			FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
			WHERE alert_id = 644;

	
			IF @MIp8 = '1'
			BEGIN
				-- Update existing record for mip1
			if  exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
				where site_id = @site_id and alarm_id = 644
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
					alarm_id = 644 and received_time_resolved IS NULL;


				SET @MsgId = 1
				SET @Msg = 'Successfully updated mip8 - Water Detection';
			END
			ELSE IF @MIp8 = '0'
				BEGIN
					-- Use the MERGE statement for better readability and performance
   			if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
				where site_id = @site_id and alarm_id = 644
				and alarm_status = 1)
					BEGIN
						-- Update the existing record for mip1
					   INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
							(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
						VALUES 
							(@gateway_code, @gateway_id, @site_code, @site_name, 644, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

						SET @MsgId = 1;
						SET @Msg = 'Successfully Inserted mip8 - Water Detection';

					END
           
            
				END
		 END

		 IF @MR1 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 646;

		

		IF @MR1 = '1'
        BEGIN
            -- Update existing record
			if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 646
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
                alarm_id = 646 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated m_r1 - AIRCON 1';
        END
        ELSE IF @MR1 = '0'
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 646
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 646, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted m_r1 - AIRCON 1';

            END


End

IF @MR2 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 647;

		

		IF @MR2 = '1'
        BEGIN
            -- Update existing record
			if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 647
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
                alarm_id = 647 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated m_r2 - AIRCON 2';
        END
        ELSE IF @MR2 = '0'
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 647
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 647, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted m_r2 - AIRCON 2';

            END


End

IF @MR3 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 648;		

		IF @MR3 = '1'
        BEGIN
            -- Update existing record
			if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 648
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
                alarm_id = 648 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated m_r3 - AIRCON 3';
        END
        ELSE IF @MR3 = '0'
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 648
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 648, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted m_r3 - AIRCON 3';

            END
End

IF @MR4 IN ('0', '1')
 BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
        WHERE alert_id = 649;		

		IF @MR4 = '1'
        BEGIN
            -- Update existing record
			if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 649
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
                alarm_id = 649 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated m_r4 - AIRCON 4';
        END
        ELSE IF @MR4 = '0'
		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 649
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 649, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted m_r4 - AIRCON 4';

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