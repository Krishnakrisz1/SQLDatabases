--- select * from ems_advance.trans.site_element_controller_info
 ---- select * from  ems_advance.trans.site_element_controller_info where  ref_site_elmt_ctrlr_type_id=2
-- Exec [mas].[usp_update_element_control]   
-- Exec [mas].[usp_update_element_control] 8,11,0,2,142,0 ,'io2'
CREATE Procedure [mas].[usp_update_element_control]  
(  
 @site_id  int = 0,  
 @site_elmt_ctrlr_type_id int = 0,  
 @is_status bit = 0,  
 @is_mode_of_operate int = 0,  
 @mod_column_id int = 0,  
 @user_id int = 0,
 @elemnt_ctrl_type varchar(10) = ''
)  
As  
Begin  
BEGIN TRY
		BEGIN TRANSACTION
  
DECLARE @MsgId INT,@Msg VARCHAR(350)  , @MsgId1 INT,@Msg1 VARCHAR(350)  
  
  Declare @relay_hexa_val varchar(64),@cabin_type varchar(10),@m_rtd1 decimal(5,1);  

  DECLARE @mapped_aircon_id INT;

-- Map values 9, 10, 11, 12 to 1, 2, 3, 4

  ---new method start 
--  IF @site_elmt_ctrlr_type_id IN (1, 2, 3, 4)
--BEGIN
--    SELECT @relay_hexa_val = 
--        CASE 
--            WHEN @is_status = 1 THEN relay_hexa_off 
--            ELSE relay_hexa_on 
--        END
--    FROM mas.site_element_controller_type  
--    WHERE site_elmt_ctrlr_type_id = @site_elmt_ctrlr_type_id;
--END
--ELSE
--BEGIN
--    SELECT @relay_hexa_val = 
--        CASE 
--            WHEN @is_status = 0 THEN relay_hexa_off 
--            ELSE relay_hexa_on 
--        END
--    FROM mas.site_element_controller_type  
--    WHERE site_elmt_ctrlr_type_id = @site_elmt_ctrlr_type_id;
--END
---new method end

--old
   Select @relay_hexa_val = case when @is_status = 0 then relay_hexa_off else relay_hexa_on end from mas.site_element_controller_type  
   where site_elmt_ctrlr_type_id = @site_elmt_ctrlr_type_id;  
--old

IF(@elemnt_ctrl_type = 'io1')
BEGIN
	SET @cabin_type = 'Cabin A';
	SELECT top 1 @m_rtd1 = m_rtd1 FROM [ems_advance].[trans].[meter_data_mio] WHERE site_id = @site_id AND m_rtd1 <> 0.0 AND m_rtd3 = 0.0 order by received_on desc;
END
ELSE IF(@elemnt_ctrl_type = 'io2')
BEGIN
	SET @cabin_type = 'Cabin B';
	SELECT top 1 @m_rtd1 = m_rtd1 FROM [ems_advance].[trans].[meter_data_io] WHERE site_id = @site_id AND m_rtd1 <> 0.0 AND m_rtd3 = 0.0 order by received_on desc;
END

    Declare @site_code varchar(64) = '', @gateway_id int, @gateway_code varchar(64) = '',  
 @utcoffset varchar(10) = '+08:00', @utcdatetime datetime, @stddatetime datetime,@site_name varchar(64),@alert_desc VARCHAR(255), @alarm_severity INT,@alarm_id int,@alarmtext varchar(64),
  @aircon1_currentmode varchar(20);  
	
   SELECT @site_code = site_short_name, @gateway_id = ref_gateway, @utcoffset = country_utc_offset,@site_name = site_name 
   from [mas].[site_info] where site_id = @site_id;  
  
   if(Isnull(@utcoffset,'') = '')  
  set @utcoffset = '+08:00';  
  
  Select @utcdatetime = [mas].[fn_StdToUtcDatetime](GETUTCDATE(),@utcoffset);  
  Select @stddatetime = [mas].[fn_UtcToStdDatetime](GETUTCDATE(),@utcoffset);  
  
  --Select @utcdatetime as utcoff, @stddatetime as stdoff  
  
  ---=======  Check Site_id and Element Controller and (mod_column_id two aircon, elcp for maintaining  
   print @site_id;
  if(@site_id != 0 or ISNULL(@site_id,0) != 0)  
  begin    
  print @mod_column_id;
   if Exists( Select * from ems_advance.trans.site_element_controller_info where site_id = @site_id   
   and ref_site_elmt_ctrlr_type_id = @site_elmt_ctrlr_type_id and mod_column_id = @mod_column_id)  
   begin  
            
	  IF EXISTS(SELECT 'X' FROM ems_shared.mas.site_element_control_operate_mode 
	   WHERE site_id = @site_id AND  operate_mode_id = 2 AND ref_site_elmt_ctrlr_type_id = @site_elmt_ctrlr_type_id )
	   BEGIN
			UPDATE ems_advance.trans.site_element_controller_info SET attempt = 0 , elemnt_ctrl_type = @elemnt_ctrl_type, mod_column_id = @mod_column_id
			WHERE ref_site_elmt_ctrlr_type_id = @site_elmt_ctrlr_type_id AND site_id = @site_id;

		--	  Select @site_elmt_ctrlr_type_id, @site_id, @site_code,@is_status,@is_mode_of_operate,  
  --@relay_hexa_val,0,@user_id,@stddatetime,@utcdatetime,@mod_column_id,@elemnt_ctrl_type;
	   END;
   
   Update seci set seci.relay_hexa_val = @relay_hexa_val, seci.is_status = @is_status,  
    seci.mod_column_id = @mod_column_id, seci.is_mode_of_operate = @is_mode_of_operate,  
    seci.updated_date = @stddatetime, seci.updated_by = @user_id,  
    seci.last_update_dt_utc = @utcdatetime , seci.is_deleted = 0
	from ems_advance.trans.site_element_controller_info as seci  
    where seci.site_id = @site_id   
    and seci.ref_site_elmt_ctrlr_type_id = @site_elmt_ctrlr_type_id;  
	
	update [ems_aircon].[mas].[site_aircon_info]
	set aircon_action = 0
	where ref_site_id = @site_id and ref_site_elmt_ctrlr_type_id = @site_elmt_ctrlr_type_id

	 -- Select @site_elmt_ctrlr_type_id, @site_id, @site_code,@is_status,@is_mode_of_operate,  
  --@relay_hexa_val,0,@user_id,@stddatetime,@utcdatetime,@mod_column_id,@elemnt_ctrl_type;
	--if (@site_elmt_ctrlr_type_id in (5,6,8))
	--begin
	--	Update seci set seci.attempt = 0
	--	from ems_advance.trans.site_element_controller_info as seci  
	--	where seci.site_id = @site_id and seci.ref_site_elmt_ctrlr_type_id = @site_elmt_ctrlr_type_id;
	--end
  
    Insert into ems_advance.trans.site_element_controller_log(  
  ref_site_elmt_ctrlr_type_id,site_id,site_code,is_status,is_mode_of_operate,  
  relay_hexa_cmd,is_deleted,created_by,created_date,last_update_dt_utc,mod_column_id,elemnt_ctrl_type)  
  
  Select @site_elmt_ctrlr_type_id, @site_id, @site_code,@is_status,@is_mode_of_operate,  
  @relay_hexa_val,0,@user_id,@stddatetime,@utcdatetime,@mod_column_id,@elemnt_ctrl_type;  
  
   SET @MsgId = 1  
   SET @Msg = 'Successfully Updated.'  
  
   end  
   else if not Exists( Select * from ems_advance.trans.site_element_controller_info where site_id = @site_id   
   and ref_site_elmt_ctrlr_type_id = @site_elmt_ctrlr_type_id and mod_column_id = @mod_column_id)  
   begin  
         
    Insert into ems_advance.trans.site_element_controller_info(  
  ref_site_elmt_ctrlr_type_id,site_id,site_code,is_status,is_mode_of_operate,  
  relay_hexa_val,is_deleted,created_by,created_date,last_update_dt_utc,mod_column_id,elemnt_ctrl_type)  
  
  Select @site_elmt_ctrlr_type_id, @site_id, @site_code,@is_status,@is_mode_of_operate,  
  @relay_hexa_val,0,@user_id,@stddatetime,@utcdatetime,@mod_column_id,@elemnt_ctrl_type;  
    
    Insert into ems_advance.trans.site_element_controller_log(  
  ref_site_elmt_ctrlr_type_id,site_id,site_code,is_status,is_mode_of_operate,  
  relay_hexa_cmd,is_deleted,created_by,created_date,last_update_dt_utc,mod_column_id,elemnt_ctrl_type)  
  
  Select @site_elmt_ctrlr_type_id, @site_id, @site_code,@is_status,@is_mode_of_operate,  
  @relay_hexa_val,0,@user_id,@stddatetime,@utcdatetime,@mod_column_id,@elemnt_ctrl_type;  
  
   SET @MsgId = 1  
   SET @Msg = 'Successfully Inserted.'  
  
   end  
   else  
   begin  
     
   SET @MsgId = 0  
   SET @Msg = 'Record not found.'  
   end  
  
   end  
   else  
   begin  
     
   SET @MsgId = 0  
   SET @Msg = 'Site is empty.'  
   end  
       
  SELECT @MsgId as [MsgId],@Msg as [Msg]  
  
  If (@site_elmt_ctrlr_type_id in (1,2,3,4,9,10,11,12))
  BEGIN

	IF (@site_elmt_ctrlr_type_id = 1)
	BEGIN
		 set @alarm_id = 290
		 set @alarmtext = 'AIRCON 1'
		 SET @mapped_aircon_id = 1
	END
	ELSE IF (@site_elmt_ctrlr_type_id = 2)
	BEGIN
		 set @alarm_id = 291;
		 set @alarmtext = 'AIRCON 2';
		 SET @mapped_aircon_id = 2
	END
	ELSE IF (@site_elmt_ctrlr_type_id = 3)
	BEGIN

		 set @alarm_id = 292
		 set @alarmtext = 'AIRCON 3'
		 SET @mapped_aircon_id = 3
	END
	ELSE IF (@site_elmt_ctrlr_type_id = 4)
	BEGIN
		 set @alarm_id = 638
		 set @alarmtext = 'AIRCON 4'
		 SET @mapped_aircon_id = 4
	END
	ELSE IF (@site_elmt_ctrlr_type_id = 9)
	BEGIN
		 set @alarm_id = 646
		 set @alarmtext = 'AIRCON 1'
		 SET @mapped_aircon_id = 1
	END
	ELSE IF (@site_elmt_ctrlr_type_id = 10)
	BEGIN
		 set @alarm_id = 647;
		 set @alarmtext = 'AIRCON 2';
		 SET @mapped_aircon_id = 2
	END
	ELSE IF (@site_elmt_ctrlr_type_id = 11)
	BEGIN

		 set @alarm_id = 648
		 set @alarmtext = 'AIRCON 3'
		 SET @mapped_aircon_id = 3
	END
	ELSE IF (@site_elmt_ctrlr_type_id = 12)
	BEGIN
		 set @alarm_id = 649
		 set @alarmtext = 'AIRCON 4'
		 SET @mapped_aircon_id = 4
	END

    IF EXISTS(SELECT 'X' FROM ems_shared.mas.site_element_control_operate_mode 
    WHERE site_id = @site_id AND  operate_mode_id = 2 AND ref_site_elmt_ctrlr_type_id = @site_elmt_ctrlr_type_id )
	BEGIN
	    SELECT @alert_desc = alert_desc, @alarm_severity = ref_alert_severity
		FROM [ems_shared].[mas].[alert_info]
		WHERE alert_id = @alarm_id;

		select @gateway_code = gateway_serial_no FROM [ems_shared].[mas].[gateway_info]
		WHERE gateway_id = @gateway_id;

		
		
			
		  
		
		IF(@is_status = 1)
		BEGIN
			/*
			IF NOT EXISTS(SELECT 'X' FROM [ems_basic].[exi_trans].[exi_sys_traps_info] 
			where site_id = @site_id and alarm_id = @alarm_id
			and alarm_status = 1)
			BEGIN
				INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
							(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
				
					VALUES 	(@gateway_code, @gateway_id, @site_code, @site_name, @alarm_id, @alert_desc, 1, @site_id,@alarm_severity,  FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss')  , GETDATE(),@cabin_type);
					--select @gateway_code,@gateway_id,@site_code,@site_name,@alarm_id,@alert_desc,@alarmtext,@site_id,@alarmtext;
					--select FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') ;
					SET @MsgId1 = 1;
					SET @Msg1 = 'Successfully Inserted '+ @alarmtext;

			END
			*/
			IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
			where ref_site_id = @site_id and ref_aircon_id = @mapped_aircon_id   and aircon_status = 1 and cabin_type = @cabin_type)
			Begin
										
					SELECT @aircon1_currentmode = [aircon_working_type] 
					FROM [ems_shared].[mas].[site_aircon_map_info]
					WHERE ref_site_id = @site_id AND ref_site_elmt_ctrlr_type_id = @site_elmt_ctrlr_type_id;
					print @aircon1_currentmode;
					print @m_rtd1;
														
				-- Aircon1 History inserting
				Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
				(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
				values(@alarmtext, @aircon1_currentmode, @mapped_aircon_id, @site_id, @site_name, 1,'Cyclic', @m_rtd1, GetDate(), null, null, GetDate(),'Manual',@cabin_type);

			End
		END
		ELSE IF (@is_status = 0)
		BEGIN
		/*
			IF  EXISTS (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
			where site_id = @site_id and alarm_id = @alarm_id
			and alarm_status = 1)
			BEGIN
			UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
					SET 
						alarm_status = 0,
						is_resolved = 1,
						updated_on = GETDATE(),
						received_on_utc = @utcdatetime,
						received_time_resolved = GETDATE(),
						cabin_type = @cabin_type
					WHERE 
						site_id = @site_id AND
						alarm_id = @alarm_id and received_time_resolved IS NULL;

						 SET @MsgId1 = 1;
						 SET @Msg1 = 'Successfully Updated '+ @alarmtext;
			END
			*/
			IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
			where ref_site_id = @site_id and ref_aircon_id = @mapped_aircon_id and aircon_status = 1 and cabin_type = @cabin_type)
			Begin
				UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
				set
				aircon_status = 0,
				end_datetime = GetDate(),
				received_on = GetDate(),
				cabin_type = @cabin_type
				where ref_site_id = @site_id and ref_aircon_id = @mapped_aircon_id and aircon_status = 1 and cabin_type = @cabin_type;
				print 'updated history'
			End
			IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
				where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = @mapped_aircon_id and cabin_type = @cabin_type and  running_duration is null)
			Begin
				update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
				where aircon_status = 0 and ref_aircon_id = @mapped_aircon_id and cabin_type = @cabin_type and ref_site_id = @site_id and running_duration is null;
				print 'updated history time'

			End
		END

	  END
  
 -- select  @MsgId1,@Msg1
  END

    
COMMIT TRANSACTION
		END TRY
     BEGIN CATCH
        IF (XACT_STATE() <> 0)
            BEGIN
                ROLLBACK TRANSACTION
            END
		--declare @MsgId int, @Msg varchar(255);
        SET @MsgId= -1 --ERROR_NUMBER()
		SET @Msg=ERROR_MESSAGE()	
 
   SELECT @MsgId [MsgId],@Msg [Msg]
     END CATCH
END 

