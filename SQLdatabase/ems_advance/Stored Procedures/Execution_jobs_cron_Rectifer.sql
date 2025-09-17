-- EXEC [ems_advance].[trans].[Execution_jobs_cron_Rectifer]'EMS101956','1','1','1','1','1','1','1','1','1','1','2024-01-02 11:20:49.997'

-- DELETE FROM [ems_basic].[exi_trans].[exi_sys_traps_info] WHERE alarm_id=256 ;


-- select * from [ems_basic].[exi_trans].[exi_sys_traps_info]

-- EXEC [ems_advance].[trans].[Cron_job_getdata_Rectifer]
-- select *  FROM [ems_shared].[mas].[alert_info]


CREATE PROCEDURE [trans].[Execution_jobs_cron_Rectifer] 
(
    @site_code varchar(10),
	--@controller_code varchar(15),
    @rec_output_status VARCHAR(255),
	@rec_l_status VARCHAR(255),
	@Acfail_rec_l_status VARCHAR(255),
	@Mainfail_rec_l_status VARCHAR(255),
	@total_rectifier_current_status VARCHAR(255),
	@rec_output_power_status VARCHAR(255),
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



IF @rec_output_status IN ('0', '1','2')
 BEGIN
		  IF @rec_output_status = '1'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 203;
		   end

		  IF @rec_output_status = '2'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 204;
		   end
		

		  IF @rec_output_status = '0'
        BEGIN

		 IF EXISTS (
                SELECT 'X'
                FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
                WHERE site_id = @site_id
                    AND alarm_status = 1
                    AND (alarm_id = 203 OR alarm_id = 204)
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
                AND (alarm_id = 203 OR alarm_id = 204)
                AND received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated Genset output voltage';
        END
        ELSE IF @rec_output_status = '1'

		--- select * from [ems_basic].[exi_trans].[exi_sys_traps_info] 
		BEGIN
			-- Use the MERGE statement for better readability and performance
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 203
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 203, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted Genset output voltage';

            END
           
            
        END

		ELSE IF @rec_output_status = '2'

		--- select * from [ems_basic].[exi_trans].[exi_sys_traps_info] 
		BEGIN
			-- Use the MERGE statement for better readability and performance
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 204
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 204, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted Genset output voltage';

            END
           
            
        END
		
		
End


IF @rec_l_status IN ('0', '1','2')
 BEGIN
		  IF @rec_l_status = '1'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 211;
		   end

		  IF @rec_l_status = '2'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 212;
		   end
		

		  IF @rec_l_status = '0'
        BEGIN

		 IF EXISTS (
                SELECT 'X'
                FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
                WHERE site_id = @site_id
                    AND alarm_status = 1
                    AND (alarm_id = 211 OR alarm_id = 212)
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
                AND (alarm_id = 211 OR alarm_id = 212)
                AND received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated Genset output voltage';
        END
        ELSE IF @rec_l_status = '1'

		--- select * from [ems_basic].[exi_trans].[exi_sys_traps_info] 
		BEGIN
			-- Use the MERGE statement for better readability and performance
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 211
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 211, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted Genset output voltage';

            END
           
            
        END

		ELSE IF @rec_l_status = '2'

		--- select * from [ems_basic].[exi_trans].[exi_sys_traps_info] 
		BEGIN
			-- Use the MERGE statement for better readability and performance
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 212
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 212, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted Genset output voltage';

            END
           
            
        END
		
		
End


IF @Acfail_rec_l_status IN ('0', '1')
 BEGIN
 
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 213;
   
		

		IF @Acfail_rec_l_status = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 213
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
                alarm_id = 213 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated Genset output voltage';
        END
        ELSE IF @Acfail_rec_l_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 213
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 213, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted Genset output voltage';

            END
End


IF @Mainfail_rec_l_status IN ('0', '1')
 BEGIN
 
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 214;
   
		

		IF @Mainfail_rec_l_status = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 214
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
                alarm_id = 214 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated Genset Power Factor';
        END
        ELSE IF @Mainfail_rec_l_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 214
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 214, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted Genset Power Factor';

            END
End



IF @total_rectifier_current_status IN ('0', '1')
 BEGIN
 
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 210;
   
		

		IF @total_rectifier_current_status = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 210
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
                alarm_id = 210 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip4';
        END
        ELSE IF @total_rectifier_current_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 210
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 210, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
End


IF @rec_output_power_status IN ('0', '1')
 BEGIN
 
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 206;
   
		

		IF @rec_output_power_status = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 206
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
                alarm_id = 206 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip4';
        END
        ELSE IF @rec_output_power_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 206
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 206, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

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
