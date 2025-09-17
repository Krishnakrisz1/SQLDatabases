
-- Exec [trans].[Execution_cron_job_aircon_gpio_secondary_history_and_alert]
CREATE PROCEDURE [trans].[Execution_cron_job_aircon_gpio_secondary_history_and_alert]
    @site_code varchar(10),
    @MR1 varchar(10) ,
    @MR2 varchar(10) ,
    @MR3 varchar(10) ,
    @MR4 varchar(10),
	@site_id INT,
	@CURR_TMP decimal(18,2),
   @received_on varchar(30)
AS
BEGIN 
   
   
     DECLARE @MsgId INT, @Msg VARCHAR(350);
	    BEGIN TRY
        BEGIN TRAN
		  DECLARE @site_auto_manual int, @relay_hex varchar(16), @mod_col_id int,@gateway_type int;

		  SELECT @site_auto_manual = CASE autocontrol WHEN 1 THEN 1	WHEN 0 THEN 2 ELSE 0 END FROM [ems_gpio].[mas].[site_cabin_info] where site_id = @site_id and cabin_id = 2;

    DECLARE @cabin_id INT,  @site_name VARCHAR(15), @aircon_mode INT, @alert_desc VARCHAR(255), @alarm_severity INT,@utcdatetime DATETIME
	 ,@utcoffset VARCHAR(10) = '+08:00',@gateway_id INT, @gateway_code VARCHAR(64) = '',@cabin_type varchar(100) = 'Cabin B',@max_temp INT;
	   IF ISNULL(@utcoffset, '') = ''
            SET @utcoffset = '+08:00';
			 
			   SELECT  @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
          FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code)
    SELECT TOP 1
        @cabin_id = sci.cabin_id,
        @site_name = ai.site_name,
		 @max_temp = max_temp,
        @aircon_mode = sci.autocontrol
    FROM [ems_gpio].[mas].[site_cabin_info] sci WITH(NOLOCK)
    LEFT JOIN [ems_gpio].[mas].[site_aircon_info] ai  WITH(NOLOCK)
        ON sci.site_id = ai.ref_site_id
        AND ai.is_deleted = 0  
    WHERE sci.site_code = @site_code
        AND sci.is_deleted = 0 
        AND sci.cabin_id = 2;

		

		    SELECT @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);
			SELECT 
				@MR1 = CASE 
						   WHEN EXISTS (
							   SELECT 1 
							   FROM [ems_gpio].[mas].[site_aircon_info] WITH(NOLOCK)
							   WHERE ref_site_id = @site_id 
								 AND ref_aircon_id = 1 
								 AND aircon_condition = 'B'
								 AND elmnt_ctrl_type = 'io2'
						   ) THEN NULL 
						   ELSE @MR1 
					   END,
				@MR2 = CASE 
						   WHEN EXISTS (
							   SELECT 1  
							   FROM [ems_gpio].[mas].[site_aircon_info]WITH(NOLOCK)
							   WHERE ref_site_id = @site_id 
								 AND ref_aircon_id = 2 
								 AND aircon_condition = 'B'
								 AND elmnt_ctrl_type = 'io2'
						   ) THEN NULL 
						   ELSE @MR2 
					   END,
				@MR3 = CASE 
						   WHEN EXISTS (
							   SELECT 1 
							   FROM [ems_gpio].[mas].[site_aircon_info] WITH(NOLOCK)
							   WHERE ref_site_id = @site_id 
								 AND ref_aircon_id = 3 
								 AND aircon_condition = 'B'
								 AND elmnt_ctrl_type = 'io2'
						   ) THEN NULL 
						   ELSE @MR3 
					   END,
				@MR4 = CASE 
						   WHEN EXISTS (
							   SELECT 1 
							   FROM [ems_gpio].[mas].[site_aircon_info] WITH(NOLOCK)
							   WHERE ref_site_id = @site_id 
								 AND ref_aircon_id = 4 
								 AND aircon_condition = 'B'
								 AND elmnt_ctrl_type = 'io2'
						   ) THEN NULL 
						   ELSE @MR4 
					   END;

			
			

		
		

		
		
    
    IF(@MR1 = '0')
    BEGIN
       IF NOT EXISTS (
            SELECT 1 
            FROM [ems_gpio].[mas].[site_aircon_history] WITH(NOLOCK)
            WHERE ref_site_id = @site_id 
              AND ref_aircon_id = 1 
			   AND elmnt_ctrl_type = 'io2'
              AND off_time IS NULL
        )
        BEGIN
           INSERT INTO [ems_gpio].[mas].[site_aircon_history] (
			[ref_site_id],[site_code],[site_name],[cabin_id],[ref_aircon_id],[aircon_status],[running_minutes],[on_time],
			[off_time],
			[elmnt_ctrl_type],
			[created_date],
			[aircon_mode],
			[logged_on],
			[received_on]
			)
			VALUES (
			@site_id,@site_code, @site_name, @cabin_id,1,'on', 0, GETDATE(),NULL,'io2',GETDATE(),
			CASE
			WHEN @aircon_mode = 1 THEN 'Auto'
			WHEN @aircon_mode = 0 THEN 'Manual'
			ELSE CAST(@aircon_mode AS VARCHAR)
			END,getdate(),@received_on
			);
        END
		 SET @Msg = 'Successfully Inserted  AIRCON 1 ON';
		 if(@aircon_mode = 0)
			begin
			update ems_gpio.mas.site_aircon_info
			set start_on = GETDATE()
			where ref_site_id = @site_id and ref_aircon_id = 1 and elmnt_ctrl_type = 'io2' and start_on is null
			end
    END
	ELSE IF(@MR1 = '1')
	BEGIN
	update  [ems_gpio].[mas].[site_aircon_history] 
	set off_time =getdate(),running_minutes = DATEDIFF(MINUTE, on_time, GETDATE())
	where ref_site_id = @site_id and ref_aircon_id =1  AND elmnt_ctrl_type = 'io2' and  off_time IS NULL; 

	 SET @Msg = 'Successfully updated  AIRCON 1 OFF';
	END

	  IF(@MR2 = '0')
    BEGIN
       IF NOT EXISTS (
            SELECT 1 
            FROM [ems_gpio].[mas].[site_aircon_history] WITH(NOLOCK)
            WHERE ref_site_id = @site_id 
              AND ref_aircon_id = 2
			  AND elmnt_ctrl_type = 'io2'
              AND off_time IS NULL
        )
        BEGIN
           INSERT INTO [ems_gpio].[mas].[site_aircon_history] (
			[ref_site_id],[site_code],[site_name],[cabin_id],[ref_aircon_id],[aircon_status],[running_minutes],[on_time],
			[off_time],
			[elmnt_ctrl_type],
			[created_date],
			[aircon_mode],
			[logged_on],
			[received_on]
			)
			VALUES (
			@site_id, @site_code,@site_name, @cabin_id,2,'on', 0, GETDATE(),NULL,'io2',GETDATE(),
			CASE
			WHEN @aircon_mode = 1 THEN 'Auto'
			WHEN @aircon_mode = 0 THEN 'Manual'
			ELSE CAST(@aircon_mode AS VARCHAR)
			END,getdate(),@received_on
			);
        END
		 SET @Msg = 'Successfully Inserted  AIRCON 2 ON';
		 if(@aircon_mode = 0)
			begin
			update ems_gpio.mas.site_aircon_info
			set start_on = GETDATE()
			where ref_site_id = @site_id and ref_aircon_id = 2 and elmnt_ctrl_type = 'io2' and start_on is null
			end
    END
	ELSE IF(@MR2 = '1')
	BEGIN
	update  [ems_gpio].[mas].[site_aircon_history] 
	set off_time =getdate(),running_minutes = DATEDIFF(MINUTE, on_time, GETDATE())
	where ref_site_id = @site_id and ref_aircon_id = 2   AND elmnt_ctrl_type = 'io2' and  off_time IS NULL; 

	 SET @Msg = 'Successfully updated  AIRCON 2 OFF';
	END

	  IF(@MR3 = '0')
    BEGIN
       IF NOT EXISTS (
            SELECT 1 
            FROM [ems_gpio].[mas].[site_aircon_history] WITH(NOLOCK)
            WHERE ref_site_id = @site_id 
              AND ref_aircon_id = 3
			   AND elmnt_ctrl_type = 'io2'
              AND off_time IS NULL
        )
        BEGIN
           INSERT INTO [ems_gpio].[mas].[site_aircon_history] (
			[ref_site_id],[site_code],[site_name],[cabin_id],[ref_aircon_id],[aircon_status],[running_minutes],[on_time],
			[off_time],
			[elmnt_ctrl_type],
			[created_date],
			[aircon_mode],
			[logged_on],
			[received_on]
			)
			VALUES (
			@site_id, @site_code,@site_name, @cabin_id,3,'on', 0, GETDATE(),NULL,'io2',GETDATE(),
			CASE
			WHEN @aircon_mode = 1 THEN 'Auto'
			WHEN @aircon_mode = 0 THEN 'Manual'
			ELSE CAST(@aircon_mode AS VARCHAR)
			END,getdate(),@received_on
			);
        END
		 SET @Msg = 'Successfully Inserted  AIRCON 3 ON';
		 if(@aircon_mode = 0)
			begin
			update ems_gpio.mas.site_aircon_info
			set start_on = GETDATE()
			where ref_site_id = @site_id and ref_aircon_id = 3 and elmnt_ctrl_type = 'io2' and start_on is null
			end
    END
	ELSE IF(@MR3 = '1')
	BEGIN
	update  [ems_gpio].[mas].[site_aircon_history] 
	set off_time =getdate(),running_minutes = DATEDIFF(MINUTE, on_time, GETDATE())
	where ref_site_id = @site_id and ref_aircon_id = 3   AND elmnt_ctrl_type = 'io2' and  off_time IS NULL; 

	 SET @Msg = 'Successfully updated  AIRCON 3 OFF';
	END

	  IF(@MR4 = '0')
    BEGIN
       IF NOT EXISTS (
            SELECT 1 
            FROM [ems_gpio].[mas].[site_aircon_history] WITH(NOLOCK)
            WHERE ref_site_id = @site_id 
              AND ref_aircon_id = 4
			  AND elmnt_ctrl_type = 'io2'
              AND off_time IS NULL
        )
        BEGIN
           INSERT INTO [ems_gpio].[mas].[site_aircon_history] (
			[ref_site_id],[site_code],[site_name],[cabin_id],[ref_aircon_id],[aircon_status],[running_minutes],[on_time],
			[off_time],
			[elmnt_ctrl_type],
			[created_date],
			[aircon_mode],
			[logged_on],
			[received_on]
			)
			VALUES (
			@site_id, @site_code,@site_name, @cabin_id,4,'on', 0, GETDATE(),NULL,'io2',GETDATE(),
			CASE
			WHEN @aircon_mode = 1 THEN 'Auto'
			WHEN @aircon_mode = 0 THEN 'Manual'
			ELSE CAST(@aircon_mode AS VARCHAR)
			END,getdate(),@received_on
			);
        END
		 SET @Msg = 'Successfully Inserted  AIRCON 4 ON';
		 if(@aircon_mode = 0)
			begin
			update ems_gpio.mas.site_aircon_info
			set start_on = GETDATE()
			where ref_site_id = @site_id and ref_aircon_id = 4 and elmnt_ctrl_type = 'io2' and start_on is null
			end
    END
	ELSE IF(@MR4 = '1')
	BEGIN
	update  [ems_gpio].[mas].[site_aircon_history] 
	set off_time =getdate(),running_minutes = DATEDIFF(MINUTE, on_time, GETDATE())
	where ref_site_id = @site_id and ref_aircon_id =4   AND elmnt_ctrl_type = 'io2' and  off_time IS NULL; 
	 SET @Msg = 'Successfully updated  AIRCON 4 OFF';
	END
	 


	  IF(@MR1 IS NULL)
	   BEGIN
	    update  [ems_gpio].[mas].[site_aircon_history] 
	  set off_time =getdate(),running_minutes = DATEDIFF(MINUTE, on_time, GETDATE())
	  where ref_site_id = @site_id and ref_aircon_id = 1 and elmnt_ctrl_type = 'io2'  and  off_time IS NULL; 
	   

	   
        END
	      IF(@MR2 IS NULL)
	   BEGIN
	    update  [ems_gpio].[mas].[site_aircon_history] 
	  set off_time =getdate(),running_minutes = DATEDIFF(MINUTE, on_time, GETDATE())
	  where ref_site_id = @site_id and ref_aircon_id = 2 and elmnt_ctrl_type = 'io2' and  off_time IS NULL; 
	  
	   END

	    IF(@MR3 IS NULL)
	   BEGIN
	    update  [ems_gpio].[mas].[site_aircon_history] 
	  set off_time =getdate(),running_minutes = DATEDIFF(MINUTE, on_time, GETDATE())
	  where ref_site_id = @site_id and ref_aircon_id = 3 and elmnt_ctrl_type = 'io2' and   off_time IS NULL; 
	  
	   END

	      IF(@MR4 IS NULL)
	   BEGIN
	    update  [ems_gpio].[mas].[site_aircon_history] 
	  set off_time =getdate(),running_minutes = DATEDIFF(MINUTE, on_time, GETDATE())
	  where ref_site_id = @site_id and ref_aircon_id = 4 and elmnt_ctrl_type = 'io2' and off_time IS NULL; 
	  	
	   END


	 -- Events Log

	 IF (@aircon_mode = 1)
	 BEGIN
	 
		IF @MR1 IN ('0', '1')
			BEGIN
			--SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
			--FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
			--WHERE alert_id = 646;
			SELECT @relay_hex = case when @MR1 = 1 then relay_hexa_off else relay_hexa_on end from [mas].[site_remote_control_commands]  WITH(NOLOCK) where site_elmt_ctrlr_type_id = 9;  

			SELECT @mod_col_id = mod_column_id from [ems_shared].[mas].[module_columns_info]  WITH(NOLOCK) where ref_module = 4 and col_name = 'm_r1';		

			IF @MR1 = '1'
			BEGIN
				-- Update existing record
			--	if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] WITH(NOLOCK) 
			--where site_id = @site_id and alarm_id = 646
			--and alarm_status = 1)
		--          UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
		--          SET 
		--              alarm_status = 0,
		--              is_resolved = 1,
		--              updated_on = GETDATE(),
		--              received_on_utc = @utcdatetime,
		--              received_time_resolved = @received_on
		--          WHERE 
		--              site_id = @site_id AND
		--              alarm_id = 646 and received_time_resolved IS NULL;

				IF NOT EXISTS (SELECT 1 FROM (SELECT TOP 1 is_status FROM [trans].[site_remote_control_log] WITH(NOLOCK) WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 9 ORDER BY created_date DESC) AS t WHERE is_status = 0)
					BEGIN
						INSERT INTO [trans].[site_remote_control_log]
							([ref_site_elmt_ctrlr_type_id], [site_id], [site_code], 
								[is_status], [is_mode_of_operate], [relay_hexa_cmd], 
								[is_deleted], [created_by], [created_date], [last_update_dt_utc], 
								[mod_column_id], [elemnt_ctrl_type])
						values (9, @site_id, @site_code, 0, @site_auto_manual, @relay_hex, 0, 0, GETDATE(), GETUTCDATE(),@mod_col_id, 'io2');

						SET @MsgId = 1
						SET @Msg = 'Successfully updated m_r1 - AIRCON 1';
					END
			END
			ELSE IF @MR1 = '0'
			--if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info]  WITH(NOLOCK)
			--where site_id = @site_id and alarm_id = 646
			--and alarm_status = 1)
				BEGIN
					-- Update the existing record for mip1
					--INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
					--    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
					--VALUES 
					--    (@gateway_code, @gateway_id, @site_code, @site_name, 646, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

					IF NOT EXISTS (SELECT 1 FROM (SELECT TOP 1 is_status FROM [trans].[site_remote_control_log] WITH(NOLOCK) WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 9 ORDER BY created_date DESC) AS t WHERE is_status = 1)
					BEGIN
						INSERT INTO [trans].[site_remote_control_log]
							([ref_site_elmt_ctrlr_type_id], [site_id], [site_code], 
								[is_status], [is_mode_of_operate], [relay_hexa_cmd], 
								[is_deleted], [created_by], [created_date], [last_update_dt_utc], 
								[mod_column_id], [elemnt_ctrl_type])
							values (9, @site_id, @site_code, 1, @site_auto_manual, @relay_hex, 0, 0, GETDATE(), GETUTCDATE(),@mod_col_id, 'io2');

						SET @MsgId = 1;
						SET @Msg = 'Successfully Inserted m_r1 - AIRCON 1';
					END
				END
			End

			IF @MR2 IN ('0', '1')
				BEGIN
			--SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
			--FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
			--WHERE alert_id = 647;
			SELECT @relay_hex = case when @MR2 = 1 then relay_hexa_off else relay_hexa_on end from [mas].[site_remote_control_commands]  WITH(NOLOCK) where site_elmt_ctrlr_type_id = 10;  

			SELECT @mod_col_id = mod_column_id from [ems_shared].[mas].[module_columns_info]  WITH(NOLOCK) where ref_module = 4 and col_name = 'm_r2';

			IF @MR2 = '1'
			BEGIN
				-- Update existing record
			--	if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info]  WITH(NOLOCK)
			--where site_id = @site_id and alarm_id = 647
			--and alarm_status = 1)
		--          UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
		--          SET 
		--              alarm_status = 0,
		--              is_resolved = 1,
		--              updated_on = GETDATE(),
		--              received_on_utc = @utcdatetime,
		--              received_time_resolved = @received_on
		--          WHERE 
		--              site_id = @site_id AND
		--              alarm_id = 647 and received_time_resolved IS NULL;

				IF NOT EXISTS (SELECT 1 FROM (SELECT TOP 1 is_status FROM [trans].[site_remote_control_log] WITH(NOLOCK) WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 10 ORDER BY created_date DESC) AS t WHERE is_status = 0)
					BEGIN
						INSERT INTO [trans].[site_remote_control_log]
							([ref_site_elmt_ctrlr_type_id], [site_id], [site_code], 
								[is_status], [is_mode_of_operate], [relay_hexa_cmd], 
								[is_deleted], [created_by], [created_date], [last_update_dt_utc], 
								[mod_column_id], [elemnt_ctrl_type])
						values (10, @site_id, @site_code, 0, @site_auto_manual, @relay_hex, 0, 0, GETDATE(), GETUTCDATE(),@mod_col_id, 'io2');

						SET @MsgId = 1
						SET @Msg = 'Successfully updated m_r2 - AIRCON 2';
					END
			END
			ELSE IF @MR2 = '0'
			--if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info]  WITH(NOLOCK)
			--where site_id = @site_id and alarm_id = 647
			--and alarm_status = 1)
				BEGIN
					-- Update the existing record for mip1
					--INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
					--    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
					--VALUES 
					--    (@gateway_code, @gateway_id, @site_code, @site_name, 647, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

					IF NOT EXISTS (SELECT 1 FROM (SELECT TOP 1 is_status FROM [trans].[site_remote_control_log] WITH(NOLOCK) WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 10 ORDER BY created_date DESC) AS t WHERE is_status = 1)
						BEGIN
							INSERT INTO [trans].[site_remote_control_log]
								([ref_site_elmt_ctrlr_type_id], [site_id], [site_code], 
									[is_status], [is_mode_of_operate], [relay_hexa_cmd], 
									[is_deleted], [created_by], [created_date], [last_update_dt_utc], 
									[mod_column_id], [elemnt_ctrl_type])
							values (10, @site_id, @site_code, 1, @site_auto_manual, @relay_hex, 0, 0, GETDATE(), GETUTCDATE(),@mod_col_id, 'io2');

							SET @MsgId = 1;
							SET @Msg = 'Successfully Inserted m_r2 - AIRCON 2';
						END
				END
			End

			IF @MR3 IN ('0', '1')
				BEGIN
			--SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
			--FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
			--WHERE alert_id = 648;		
			SELECT @relay_hex = case when @MR3 = 1 then relay_hexa_off else relay_hexa_on end from [mas].[site_remote_control_commands]  WITH(NOLOCK) where site_elmt_ctrlr_type_id = 11;  

			SELECT @mod_col_id = mod_column_id from [ems_shared].[mas].[module_columns_info]  WITH(NOLOCK) where ref_module = 4 and col_name = 'm_r3';

			IF @MR3 = '1'
			BEGIN
				-- Update existing record
			--	if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] WITH(NOLOCK)
			--where site_id = @site_id and alarm_id = 648
			--and alarm_status = 1)
		--          UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
		--          SET 
		--              alarm_status = 0,
		--              is_resolved = 1,
		--              updated_on = GETDATE(),
		--              received_on_utc = @utcdatetime,
		--              received_time_resolved = @received_on
		--          WHERE 
		--              site_id = @site_id AND
		--              alarm_id = 648 and received_time_resolved IS NULL;

				IF NOT EXISTS (SELECT 1 FROM (SELECT TOP 1 is_status FROM [trans].[site_remote_control_log] WITH(NOLOCK) WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 11 ORDER BY created_date DESC) AS t WHERE is_status = 0)
					BEGIN
						INSERT INTO [trans].[site_remote_control_log]
							([ref_site_elmt_ctrlr_type_id], [site_id], [site_code], 
								[is_status], [is_mode_of_operate], [relay_hexa_cmd], 
								[is_deleted], [created_by], [created_date], [last_update_dt_utc], 
								[mod_column_id], [elemnt_ctrl_type])
						values (11, @site_id, @site_code, 0, @site_auto_manual, @relay_hex, 0, 0, GETDATE(), GETUTCDATE(),@mod_col_id, 'io2');

						SET @MsgId = 1
						SET @Msg = 'Successfully updated m_r3 - AIRCON 3';
					END
			END
			ELSE IF @MR3 = '0'
			--if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info]  WITH(NOLOCK)
			--where site_id = @site_id and alarm_id = 648
			--and alarm_status = 1)
				BEGIN
					-- Update the existing record for mip1
					--INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
					--    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
					--VALUES 
					--    (@gateway_code, @gateway_id, @site_code, @site_name, 648, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);

					IF NOT EXISTS (SELECT 1 FROM (SELECT TOP 1 is_status FROM [trans].[site_remote_control_log] WITH(NOLOCK) WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 11 ORDER BY created_date DESC) AS t WHERE is_status = 1)
						BEGIN
							INSERT INTO [trans].[site_remote_control_log]
								([ref_site_elmt_ctrlr_type_id], [site_id], [site_code], 
									[is_status], [is_mode_of_operate], [relay_hexa_cmd], 
									[is_deleted], [created_by], [created_date], [last_update_dt_utc], 
									[mod_column_id], [elemnt_ctrl_type])
							values (11, @site_id, @site_code, 1, @site_auto_manual, @relay_hex, 0, 0, GETDATE(), GETUTCDATE(),@mod_col_id, 'io2');

							SET @MsgId = 1;
							SET @Msg = 'Successfully Inserted m_r3 - AIRCON 3';
						END
				END
			End

			IF @MR4 IN ('0', '1')
				BEGIN
			--SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
			--FROM [ems_shared].[mas].[alert_info] WITH(NOLOCK)
			--WHERE alert_id = 649;
			SELECT @relay_hex = case when @MR4 = 1 then relay_hexa_off else relay_hexa_on end from [mas].[site_remote_control_commands]  WITH(NOLOCK) where site_elmt_ctrlr_type_id = 12;

			SELECT @mod_col_id = mod_column_id from [ems_shared].[mas].[module_columns_info]  WITH(NOLOCK) where ref_module = 4 and col_name = 'm_r4';

			IF @MR4 = '1'
			BEGIN
				-- Update existing record
			--	if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] WITH(NOLOCK)
			--where site_id = @site_id and alarm_id = 649
			--and alarm_status = 1)
		--          UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
		--          SET 
		--              alarm_status = 0,
		--              is_resolved = 1,
		--              updated_on = GETDATE(),
		--              received_on_utc = @utcdatetime,
		--              received_time_resolved = @received_on
		--          WHERE 
		--              site_id = @site_id AND
		--              alarm_id = 649 and received_time_resolved IS NULL;

				IF NOT EXISTS (SELECT 1 FROM (SELECT TOP 1 is_status FROM [trans].[site_remote_control_log] WITH(NOLOCK) WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 12 ORDER BY created_date DESC) AS t WHERE is_status = 0)
					BEGIN
						INSERT INTO [trans].[site_remote_control_log]
							([ref_site_elmt_ctrlr_type_id], [site_id], [site_code], 
								[is_status], [is_mode_of_operate], [relay_hexa_cmd], 
								[is_deleted], [created_by], [created_date], [last_update_dt_utc], 
								[mod_column_id], [elemnt_ctrl_type])
						values (12, @site_id, @site_code, 0, @site_auto_manual, @relay_hex, 0, 0, GETDATE(), GETUTCDATE(),@mod_col_id, 'io2');

						SET @MsgId = 1
						SET @Msg = 'Successfully updated m_r4 - AIRCON 4';
					END
			END
			ELSE IF @MR4 = '0'
			--if NOT exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] WITH(NOLOCK)
			--where site_id = @site_id and alarm_id = 649
			--and alarm_status = 1)
				BEGIN
					-- Update the existing record for mip1
					--INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
					--    (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
					--VALUES 
					--    (@gateway_code, @gateway_id, @site_code, @site_name, 649, @alert_desc, 1, @site_id,@alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss') , @received_on,@cabin_type);
				
					IF NOT EXISTS (SELECT 1 FROM (SELECT TOP 1 is_status FROM [trans].[site_remote_control_log] WITH(NOLOCK) WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 12 ORDER BY created_date DESC) AS t WHERE is_status = 1)
						BEGIN
							INSERT INTO [trans].[site_remote_control_log]
								([ref_site_elmt_ctrlr_type_id], [site_id], [site_code], 
									[is_status], [is_mode_of_operate], [relay_hexa_cmd], 
									[is_deleted], [created_by], [created_date], [last_update_dt_utc], 
									[mod_column_id], [elemnt_ctrl_type])
							values (12, @site_id, @site_code, 1, @site_auto_manual, @relay_hex, 0, 0, GETDATE(), GETUTCDATE(),@mod_col_id, 'io2');

							SET @MsgId = 1;
							SET @Msg = 'Successfully Inserted m_r4 - AIRCON 4';
						END
				END
	End
     
	 END


	  
		

	
				-- Create temp table for MR values
			SELECT * INTO #TempResults 
			FROM (VALUES 
				('MR1', @MR1), 
				('MR2', @MR2), 
				('MR3', @MR3), 
				('MR4', @MR4)
			) AS T(MR_ID, Value) 
			WHERE Value IS NOT NULL;

			-- Check if all non-null MRs are '0' AND current temp >= max temp
			IF ((SELECT COUNT(*) FROM #TempResults WHERE Value = '0') = (SELECT COUNT(*) FROM #TempResults) 
				AND @CURR_TMP >= @max_temp)
			BEGIN
				-- Get alert info with gateway type filtering and is_active check
  

			  SELECT 
						@gateway_type = ref_gateway_type
					FROM [ems_shared].[mas].[site_info]  WITH(NOLOCK)
					WHERE site_short_name = @site_code;
				SELECT TOP 1 
					@alert_desc = B.alert_desc, 
					@alarm_severity = B.ref_alert_severity
				FROM (SELECT 68 AS AlertID) A
				JOIN [ems_shared].[mas].[alert_info] B  WITH(NOLOCK) ON A.AlertID = B.alert_id
				AND EXISTS (
					SELECT 1 
					FROM STRING_SPLIT(B.gateway_type_list, ',') s 
					WHERE TRY_CAST(s.value AS INT) = @gateway_type
				)
				AND B.is_active = 0;

				-- Insert high temperature alert if active and not already open
				IF @@ROWCOUNT > 0
				BEGIN
					IF NOT EXISTS (
						SELECT 1 
						FROM [ems_basic].[exi_trans].[exi_sys_traps_info]  WITH(NOLOCK)
						WHERE site_id = @site_id 
						  AND alarm_id = 68 
						  AND alarm_status = 1 
						  AND cabin_type = @cabin_type
					)
					BEGIN
						INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] (
							ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, 
							alarm_status, site_id, alarm_severity, alarm_datetime, received_on, cabin_type, alert_type
						)
						VALUES (
							@gateway_code, @gateway_id, @site_code, @site_name, 68, @alert_desc,
							1, @site_id, @alarm_severity, FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
							@received_on, @cabin_type, 'Reactive'
						);

						SET @MsgId = 1;
						SET @Msg = 'Successfully Inserted High Temperature Alarm';
					END
				END
			END
			ELSE
			BEGIN
				-- Resolve existing high temp alarm if open
				UPDATE t
				SET 
					alarm_status = 0,
					is_resolved = 1,
					updated_on = GETDATE(),
					received_on_utc = @utcdatetime,
					received_time_resolved = @received_on
				FROM [ems_basic].[exi_trans].[exi_sys_traps_info] t
				WHERE t.site_id = @site_id 
				  AND t.alarm_id = 68 
				  AND t.alarm_status = 1 
				  AND t.cabin_type = @cabin_type
				  AND t.received_time_resolved IS NULL;
			END
			
        COMMIT TRAN
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN
        SET @MsgId = ERROR_LINE()
        SET @Msg = ERROR_MESSAGE()
    END CATCH

    SELECT @MsgId AS [MsgId], @Msg AS [Msg]

END
