-- EXEC [ems_advance].[trans].[Execution_jobs_cron_DGdata]'EMS101956','1','1','1','1','1','1','1','1','1','1','2024-01-02 11:20:49.997'

-- DELETE FROM [ems_basic].[exi_trans].[exi_sys_traps_info] WHERE alarm_id=256 ;


-- select * from [ems_basic].[exi_trans].[exi_sys_traps_info]


-- select *  FROM [ems_shared].[mas].[alert_info]

CREATE PROCEDURE [trans].[Execution_jobs_cron_DGdata] 
(
    @site_code varchar(10),


     @gu_status VARCHAR(255),
	 @m_avg_curr_status VARCHAR(255),
	 @m_tot_pf_status VARCHAR(255),
	 @gFreq_status VARCHAR(255),
	 @colt_pressure_status VARCHAR(255),
	 @m_hwt_status VARCHAR(255),
	 @m_dg_rpm_status VARCHAR(255),
	 @earth_curr_status VARCHAR(255),
	 @m_batt_volt_status VARCHAR(255),
	 @m_batt_lost_status VARCHAR(255),
	 @ls_val_status VARCHAR(255),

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


IF @gu_status IN ('0', '1','2')
 BEGIN
		  IF @gu_status = '1'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 269;
		   end

		  IF @gu_status = '2'
		  BEGIN
				SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
				FROM [ems_shared].[mas].[alert_info]
				WHERE alert_id = 270;
		   end
		

		  IF @gu_status = '0'
        BEGIN

		 IF EXISTS (
                SELECT 'X'
                FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
                WHERE site_id = @site_id
                    AND alarm_status = 1
                    AND (alarm_id = 269 OR alarm_id = 270)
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
                AND (alarm_id = 269 OR alarm_id = 270)
                AND received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated Genset output voltage';
        END
        ELSE IF @gu_status = '1'

		--- select * from [ems_basic].[exi_trans].[exi_sys_traps_info] 
		BEGIN
			-- Use the MERGE statement for better readability and performance
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 269
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 269, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted Genset output voltage';

            END
           
            
        END

		ELSE IF @gu_status = '2'

		--- select * from [ems_basic].[exi_trans].[exi_sys_traps_info] 
		BEGIN
			-- Use the MERGE statement for better readability and performance
 if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 270
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
               INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 270, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted Genset output voltage';

            END
           
            
        END
		
		
End


IF @m_avg_curr_status IN ('0', '1')
 BEGIN
 
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 271;
   
		

		IF @m_avg_curr_status = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 271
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
                alarm_id = 271 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated Genset output voltage';
        END
        ELSE IF @m_avg_curr_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 271
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 271, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted Genset output voltage';

            END
End


IF @m_tot_pf_status IN ('0', '1')
 BEGIN
 
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 272;
   
		

		IF @m_tot_pf_status = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 272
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
                alarm_id = 272 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated Genset Power Factor';
        END
        ELSE IF @m_tot_pf_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 272
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 272, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted Genset Power Factor';

            END
End


IF @gFreq_status IN ('0', '1','2')
 BEGIN

        IF @gFreq_status = '1'
        BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 273;
		end

		IF @gFreq_status = '2'
        BEGIN
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 274;
		end
		


		  IF @gFreq_status = '0'
        BEGIN

		IF EXISTS (
                SELECT 'X'
                FROM [ems_basic].[exi_trans].[exi_sys_traps_info]
                WHERE site_id = @site_id
                    AND alarm_status = 1
                    AND (alarm_id = 273 OR alarm_id = 274)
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
                AND (alarm_id = 273 OR alarm_id = 274)
                AND received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip3';
        END
        ELSE IF @gFreq_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 273
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity,alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 273, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END


ELSE IF @gFreq_status = '2'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 274
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity,alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 274, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
End


IF @colt_pressure_status IN ('0', '1')
 BEGIN
 
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 276;
   
		

		IF @m_hwt_status = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 276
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
                alarm_id = 276 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip4';
        END
        ELSE IF @m_tot_pf_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 276
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 276, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
End


IF @m_hwt_status IN ('0', '1')
 BEGIN
 
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 277;
   
		

		IF @m_hwt_status = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 277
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
                alarm_id = 277 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip4';
        END
        ELSE IF @m_hwt_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 277
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 277, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
End


IF @m_dg_rpm_status IN ('0', '1')
 BEGIN
 
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 278;
   
		

		IF @m_dg_rpm_status = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 278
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
                alarm_id = 278 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip4';
        END
        ELSE IF @m_dg_rpm_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 278
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 278, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
End


IF @earth_curr_status IN ('0', '1')
 BEGIN
 
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 280;
   
		

		IF @earth_curr_status = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 280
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
                alarm_id = 280 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip4';
        END
        ELSE IF @earth_curr_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 280
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 280, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
End


IF @m_batt_volt_status IN ('0', '1')
 BEGIN
 
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 282;
   
		

		IF @m_batt_volt_status = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 282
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
                alarm_id = 282 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip4';
        END
        ELSE IF @m_batt_volt_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 282
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 282, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
End

IF @m_batt_lost_status IN ('0', '1')
 BEGIN
 
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 283;
   
		

		IF @m_batt_lost_status = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 283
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
                alarm_id = 283 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip4';
        END
        ELSE IF @m_batt_lost_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 283
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 283, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

                SET @MsgId = 1;
                SET @Msg = 'Successfully Inserted mip1';

            END
End

IF @ls_val_status IN ('0', '1')
 BEGIN
 
        SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
        FROM [ems_shared].[mas].[alert_info]
        WHERE alert_id = 284;
   
		

		IF @ls_val_status = '0'
        BEGIN

		if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 284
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
                alarm_id = 284 and received_time_resolved IS NULL;

            SET @MsgId = 1
            SET @Msg = 'Successfully updated mip4';
        END
        ELSE IF @ls_val_status = '1'

		if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_id = 284
		and alarm_status = 1)
            BEGIN
                -- Update the existing record for mip1
                INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on)
                VALUES 
                    (@gateway_code, @gateway_id, @site_code, @site_name, 284, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on);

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
