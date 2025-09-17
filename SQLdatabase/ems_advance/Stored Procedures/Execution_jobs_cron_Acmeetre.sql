-- EXEC [ems_advance].[trans].[Execution_jobs_cron_Acmeetre]'EMS101956','2','0','0','0','2024-01-02 11:20:49.997'


-- DELETE FROM [ems_basic].[exi_trans].[exi_sys_traps_info] WHERE alarm_id=256 ;


-- select * from [ems_basic].[exi_trans].[exi_sys_traps_info]


-- select *  FROM [ems_shared].[mas].[alert_info]


CREATE PROCEDURE [trans].[Execution_jobs_cron_Acmeetre] 
(
    @site_code varchar(10),
    @Eb_Dg_running_status VARCHAR(255),
	@m_avg_ph_v_status VARCHAR(255),
	@m_avg_ph_i_status VARCHAR(255),
	@m_tot_pf_status VARCHAR(255),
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
	--	select * from [ems_shared].[mas].[site_info] 
        IF ISNULL(@utcoffset, '') = ''
            SET @utcoffset = '+08:00';

        SELECT @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

IF @Eb_Dg_running_status IN ('1', '2','3')
BEGIN
    -- Retrieve data from [ems_shared].[mas].[alert_info] based on alert_id
	IF @Eb_Dg_running_status = '1'
    BEGIN
    SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
    FROM [ems_shared].[mas].[alert_info]
    WHERE alert_id = 244;


		if  exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id   AND (alarm_id = 245 OR alarm_id = 200)
		and alarm_status = 1)
		
        UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
        SET 
            alarm_status = 0,
            is_resolved = 1,
            updated_on = GETDATE(),
            received_on_utc = @utcdatetime,
            received_time_resolved = @received_on
        WHERE 
            site_id = @site_id
                AND (alarm_id = 245 and alarm_id = 200)
                AND received_time_resolved IS NULL;


        SET @MsgId = 1
        SET @Msg = 'Successfully updated mip1';


	end
	IF @Eb_Dg_running_status = '2'
    BEGIN
    SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
    FROM [ems_shared].[mas].[alert_info]
    WHERE alert_id = 245;


	if  exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id   AND (alarm_id = 244 OR alarm_id = 200)
		and alarm_status = 1)
		
        UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
        SET 
            alarm_status = 0,
            is_resolved = 1,
            updated_on = GETDATE(),
            received_on_utc = @utcdatetime,
            received_time_resolved = @received_on
        WHERE 
            site_id = @site_id
                AND (alarm_id = 244 or alarm_id = 200)
                AND received_time_resolved IS NULL;


        SET @MsgId = 1
        SET @Msg = 'Successfully updated mip1';
	end
	IF @Eb_Dg_running_status = '3'
    BEGIN
    SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
    FROM [ems_shared].[mas].[alert_info]
    WHERE alert_id = 256;

	if  exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id   AND (alarm_id = 244 OR alarm_id = 245)
		and alarm_status = 1)
		
        UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
        SET 
            alarm_status = 0,
            is_resolved = 1,
            updated_on = GETDATE(),
            received_on_utc = @utcdatetime,
            received_time_resolved = @received_on
        WHERE 
            site_id = @site_id
                AND (alarm_id = 244 or alarm_id = 245)
                AND received_time_resolved IS NULL;


        SET @MsgId = 1
        SET @Msg = 'Successfully updated mip1';
	end

	
    IF @Eb_Dg_running_status = '1'
		BEGIN
			-- Use the MERGE statement for better readability and performance
   	if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 244
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 244, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
           
            
        END
		ELSE IF @Eb_Dg_running_status = '2'
		BEGIN
			-- Use the MERGE statement for better readability and performance
   	if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 245
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 245, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
           
            
        END

		ELSE IF @Eb_Dg_running_status = '3'
		BEGIN
			-- Use the MERGE statement for better readability and performance
   	if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 256
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 256, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
           
            
        END
 END

IF @m_avg_ph_v_status IN ('0', '1','2')
 BEGIN
		  IF @m_avg_ph_v_status = '1'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 246;
		   end

		  IF @m_avg_ph_v_status = '2'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 247;
		   end
		

		  IF @m_avg_ph_v_status = '0'
        BEGIN

		 IF EXISTS (
                SELECT 'X'
                FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
                WHERE site_id = @site_id
                    AND alarm_status = 1
                    AND (alarm_id = 246 OR alarm_id = 247)
            )
            -- Update existing record
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,             
                updated_on = GETDATE(),
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id
                AND (alarm_id = 246 OR alarm_id = 247)
                AND received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip2';
        END
        ELSE IF @m_avg_ph_v_status = '1'

		--- select * from [ems_basic].[exi_trans].[exi_sys_traps_info] 
		BEGIN
			-- Use the MERGE statement for better readability and performance
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 246
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 246, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
           
            
        END

		ELSE IF @m_avg_ph_v_status = '2'

		--- select * from [ems_basic].[exi_trans].[exi_sys_traps_info] 
		BEGIN
			-- Use the MERGE statement for better readability and performance
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 247
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 247, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
           
            
        END
		
		
End

IF @m_avg_ph_i_status IN ('0', '1','2')
 BEGIN

        IF @m_avg_ph_i_status = '2'
        BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 248;
		end

		IF @m_avg_ph_i_status = '1'
        BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 249;
		end
		


		  IF @m_avg_ph_i_status = '0'
        BEGIN

		IF EXISTS (
                SELECT 'X'
                FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
                WHERE site_id = @site_id
                    AND alarm_status = 1
                    AND (alarm_id = 248 OR alarm_id = 249)
            )
            -- Update existing record
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                alarm_status = 0,
                is_resolved = 1,
                updated_on = GETDATE(),        
                received_on_utc = @utcdatetime,
                received_time_resolved = @received_on
            WHERE 
                site_id = @site_id
                AND (alarm_id = 248 OR alarm_id = 249)
                AND received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip3';
        END
        ELSE IF @m_avg_ph_i_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 249
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity,alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 249, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END


ELSE IF @m_avg_ph_i_status = '2'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 248
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity,alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 248, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
End

IF @m_tot_pf_status IN ('0', '1')
 BEGIN
 
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 250;
   
		

		IF @m_tot_pf_status = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 250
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
                alarm_id = 250 and resolved_on IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip4';
        END
        ELSE IF @m_tot_pf_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 250
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 250, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
End

----IF @MIp5 IN ('0', '1')

---- BEGIN
----        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
----        FROM [ems_shared].[mas].[alert_info]
----        WHERE alert_id = 256;

----End


----IF @MIp6 IN ('0', '1')
---- BEGIN
----        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
----        FROM [ems_shared].[mas].[alert_info]
----        WHERE alert_id = 256;
----End

--IF @MIp7 IN ('0', '1')
-- BEGIN
--        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
--        FROM [ems_shared].[mas].[alert_info]
--        WHERE alert_id = 253;

		

--		IF @MIp7 = '0'
--        BEGIN

--		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
--		where site_id = @site_id and alarm_id = 253
--		and alarm_status = 1)
--            -- Update existing record
--            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
--            SET 
--                alarm_status = 0,
--                is_resolved = 1,
--                alarm_desc = @alert_desc,
--                resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
--                updated_on = GETDATE(),
--                alarm_severity = @alarm_severity,
--                site_code = @site_code,
--                site_id_name = @site_name,
--                ref_gateway = @gateway_id,
--                received_on_utc = @utcdatetime,
--                received_time_resolved = @received_on
--            WHERE 
--                site_id = @site_id AND
--                alarm_id = 253 and resolved_on IS NULL;

--            SET @MsgId = 1
--            SET @Msg = 'Successfully updated mip7';
--        END
--        ELSE IF @MIp7 = '1'
--		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
--		where site_id = @site_id and alarm_id = 253
--		and alarm_status = 1)
--            BEGIN
--                -- Update the existing record for mip1
--                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
--                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
--                VALUES 
--                    (@gateway_code, @gateway_id, @site_code, @site_name, 253, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

--                SET @MsgId = 1;
--                SET @Msg = 'Successfully Inserted mip1';

--            END
--End

--IF @MIp8 IN ('0', '1')
-- BEGIN
--        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
--        FROM [ems_shared].[mas].[alert_info]
--        WHERE alert_id = 254;

		

--		IF @MIp8 = '0'
--        BEGIN
--            -- Update existing record
--			if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
--		where site_id = @site_id and alarm_id = 254
--		and alarm_status = 1)
--            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
--            SET 
--                alarm_status = 0,
--                is_resolved = 1,
--                alarm_desc = @alert_desc,
--                resolved_on =FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
--                updated_on = GETDATE(),
--                alarm_severity = @alarm_severity,
--                site_code = @site_code,
--                site_id_name = @site_name,
--                ref_gateway = @gateway_id,
--                received_on_utc = @utcdatetime,
--                received_time_resolved = @received_on
--            WHERE 
--                site_id = @site_id AND
--                alarm_id = 254 and resolved_on IS NULL;

--            SET @MsgId = 1
--            SET @Msg = 'Successfully updated mip8';
--        END
--        ELSE IF @MIp8 = '1'
--		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
--		where site_id = @site_id and alarm_id = 254
--		and alarm_status = 1)
--            BEGIN
--                -- Update the existing record for mip1
--                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
--                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
--                VALUES 
--                    (@gateway_code, @gateway_id, @site_code, @site_name, 254, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

--                SET @MsgId = 1;
--                SET @Msg = 'Successfully Inserted mip8';

--            END


--End

        COMMIT TRAN
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN
        SET @MsgId = ERROR_LINE()
        SET @Msg = ERROR_MESSAGE()
    END CATCH

    SELECT @MsgId AS [MsgId], @Msg AS [Msg]
END
