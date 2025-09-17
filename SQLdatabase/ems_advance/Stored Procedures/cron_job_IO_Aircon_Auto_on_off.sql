--	EXEC [trans].[cron_job_IO_Aircon_Auto_on_off]
CREATE PROCEDURE [trans].[cron_job_IO_Aircon_Auto_on_off]
AS
BEGIN 
   SET NOCOUNT ON;
   Declare @MsgId INT, @Msg VARCHAR(350); 
	BEGIN TRY
		BEGIN TRANSACTION
 
	DECLARE  @tmptblGetLastTenMinsData varchar(255), @tmptblMasterData varchar(255),@tmptblFilterCyclicData varchar(255), @tmptblGroupedsiteData varchar(255), @currentSiteTmpTable VARCHAR(255),
	@bkptmptblData varchar(255);
	Declare  @tmptbllastData varchar(255), @tmptblFinalDatastaus varchar(255);
	
	Declare @CyclicCounter int,	@CyclicMaxID int, @sqlQuery NVARCHAR(MAX);
	Declare @site_id int, @site_code varchar(30), @ref_aircon_id int, @Aircon_status int, @gateway_id INT, @gateway_code VARCHAR(64) = '',@site_name VARCHAR(64) = '', 
	@utcoffset VARCHAR(10) = '+08:00', @utcdatetime DATETIME, @alert_desc VARCHAR(255), @alarm_severity INT,@received_on varchar(30) = GETDATE(),
	@total_running_mins int, @curr_running_mins int, @current_mins int, @added_current_mins int, @calculated_current_mins int,  @calculated_running_mins int, @Aircon_start_on datetime, @Aircon_Cyclic_status int, @mod_column_id int, @m_rtd1 decimal(5,1),
	@Aircon_off_temp decimal(5,1), @Aircon_on_temp decimal(5,1),@delta_on_temp decimal(5,1),@delta_off_temp decimal(5,1), @Reset_Cyclic_status int, @no_of_Cyclic_Aircon int, @balance_mins int, @Aircon_Running_Count int,
	@delta_off_aircon int, @bkp_aircon_id int, @bkp_Aircon_status int, @bkp_mod_column_id int, @bkp_aircon_name varchar(30), @bkp_aircon_alarm_id int, @bkp_aircon_off_temp decimal(5,1),
	@bkp_aircon_on_temp decimal(5,1), @IB_aircon_id int, @IB_ref_elmnt_ctrl_type_id int, @Incomplete_aircon_id int,  @Incomplete_aircon_alarm_id int,  @Incomplete_aircon_name varchar(30),  @total_running_mins1 int, @curr_running_mins1 int ;

	--Aircon History
	Declare @aircon1_currentmode varchar(20),@aircon2_currentmode varchar(20),@aircon3_currentmode varchar(20), @aircon4_currentmode varchar(20),@aircon_currentmode varchar(20),@airconrunning_currentmode varchar(20),@aircon_name varchar(20),
	@delta_aircon_id int,@delta_aircon_name varchar(20),@aircon_id INT, @ref_site_elmt_ctrlr_type_id int, @bkp_aircon_ref_elmnt_ctrl_type_id int;
	 DECLARE @ref_aircon_id_list TABLE (ref_aircon_id INT, aircon_name NVARCHAR(20));
									
	DECLARE @cabin_type varchar(10) = 'Cabin B',@elemnt_ctrl_type varchar(10) = 'io2';
	
		
		WITH RankedData AS (
			SELECT
			   site_id, m_rtd1, site_code,
				ROW_NUMBER() OVER (PARTITION BY site_code ORDER BY received_on DESC) AS RowNum
			FROM
				[ems_advance].[trans].[meter_data_io]
			WHERE
				received_on >= DATEADD(minute, -10, GETDATE())
				AND m_rtd3 = 0.0 AND m_rtd1 <> 0.0
		)
		SELECT
			site_id, m_rtd1, site_code
			into #@tmptblGetLastTenMinsData
		FROM
			RankedData
		WHERE
			RowNum = 1;
		SELECT  ROW_NUMBER() OVER (ORDER BY site_id, ref_aircon_id) AS s_no, site_id, m_rtd1, site_code,sai.site_name, sai.ref_aircon_id, sai.aircon_working_type, sai.aircon_on_temp, sai.aircon_off_temp, 
		sai.delta_on_temp, sai.delta_off_temp, sai.total_running_mins,	sai.curr_running_mins, sai.calculated_running_mins, sai.Aircon_start_on, sai.Aircon_status, sai.Aircon_Cyclic_status, sai.ref_site_elmt_ctrlr_type_id,
		sai.elmnt_ctrl_type
		INTO #@tmptblMasterData
		FROM #@tmptblGetLastTenMinsData
		INNER JOIN 	[ems_shared].[mas].[site_aircon_map_info] AS sai with(nolock) ON sai.ref_site_id = site_id 
		WHERE is_deleted = 0 and sai.aircon_working_type <> 'NA'and elmnt_ctrl_type = @elemnt_ctrl_type;

 

		--SELECT * FROM #@tmptblMasterData
		
		IF EXISTS (SELECT 'X' FROM #@tmptblMasterData WHERE aircon_working_type = 'C')
		BEGIN
			SELECT * into #@tmptblFilterCyclicData
			FROM #@tmptblMasterData
			WHERE aircon_working_type = 'C';
			
			SELECT site_code INTO #@tmptblGroupedsiteData FROM #@tmptblMasterData GROUP BY site_code;
			
			While EXISTS (SELECT TOP 1 site_code FROM #@tmptblGroupedsiteData)
			BEGIN 
				SELECT TOP 1 @site_code = site_code FROM #@tmptblGroupedsiteData;

				SELECT ROW_NUMBER() OVER (ORDER BY site_id, ref_aircon_id) AS s_no1,* INTO #@currentSiteTmpTable 
				FROM #@tmptblFilterCyclicData
				WHERE site_code = @site_code;
										
				 			
						
				Select @CyclicMaxID = COUNT(*) FROM #@currentSiteTmpTable;
				
				SET @CyclicCounter = 1;

				WHILE(@CyclicCounter <= @CyclicMaxID)
				BEGIN
					SELECT @site_id = site_id FROM #@currentSiteTmpTable	where s_no1 = @CyclicCounter;
					
					--IF EXISTS (SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND )


					IF EXISTS(	SELECT curr_running_mins, STRING_AGG(CONVERT(VARCHAR(255), ref_aircon_id), ', ') AS ref_aircon_ids
					FROM #@currentSiteTmpTable where site_id = @site_id AND Aircon_Cyclic_status = 1
					GROUP BY curr_running_mins
					HAVING COUNT(DISTINCT ref_aircon_id) > 1)	

					BEGIN
						DECLARE @min_ref_aircon_id INT;

						WITH CTE AS (
							SELECT curr_running_mins, 
								   MIN(ref_aircon_id) AS min_ref_aircon_id
							FROM #@currentSiteTmpTable
							WHERE site_id = @site_id  AND Aircon_Cyclic_status = 1
							GROUP BY curr_running_mins
							HAVING COUNT(DISTINCT ref_aircon_id) > 1
						)

						SELECT @min_ref_aircon_id = min_ref_aircon_id
						FROM CTE;

						-- Update curr_running_mins for the smallest ref_aircon_id
						UPDATE ems_shared.mas.site_aircon_map_info
						SET curr_running_mins = curr_running_mins + 1
						WHERE ref_site_id = @site_id and ref_aircon_id = @min_ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

						UPDATE #@currentSiteTmpTable
						SET curr_running_mins = curr_running_mins + 1
						WHERE site_id = @site_id and ref_aircon_id = @min_ref_aircon_id;
					END
					



					SELECT @Reset_Cyclic_status = COUNT(*) FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND Aircon_Cyclic_status = 2 and elmnt_ctrl_type = @elemnt_ctrl_type;
					SELECT @no_of_Cyclic_Aircon = COUNT(*) FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND aircon_working_type = 'C' and elmnt_ctrl_type = @elemnt_ctrl_type;
					
					IF(@no_of_Cyclic_Aircon = @Reset_Cyclic_status)
					BEGIN

						UPDATE ems_shared.mas.site_aircon_map_info SET Aircon_Cyclic_status = 0, curr_running_mins = 0, Aircon_start_on = null where ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
						UPDATE #@currentSiteTmpTable SET Aircon_Cyclic_status = 0, curr_running_mins = 0, Aircon_start_on = null where site_id = @site_id;
					
					END

					
					
					SELECT @site_id = site_id, @site_name = site_name, @ref_aircon_id = ref_aircon_id, @total_running_mins = total_running_mins, @calculated_running_mins = calculated_running_mins, @Aircon_status = Aircon_status,
					@Aircon_start_on = Aircon_start_on, @Aircon_Cyclic_status = Aircon_Cyclic_status, @curr_running_mins = curr_running_mins, @m_rtd1 = m_rtd1,
					@Aircon_off_temp = aircon_off_temp, @Aircon_on_temp = aircon_on_temp, @delta_on_temp = delta_on_temp, @delta_off_temp = delta_off_temp,
					@ref_site_elmt_ctrlr_type_id = ref_site_elmt_ctrlr_type_id
					FROM #@currentSiteTmpTable	where s_no1 = @CyclicCounter;

					--SELECT * FROM #@currentSiteTmpTable		

					--SELECT @site_id, @site_name , @ref_aircon_id, @total_running_mins, @Aircon_status, @Aircon_start_on, @Aircon_Cyclic_status, @curr_running_mins, @m_rtd1 ,
					--@Aircon_off_temp , @Aircon_on_temp, @delta_on_temp , @delta_off_temp,@ref_site_elmt_ctrlr_type_id, @elemnt_ctrl_type 

					--IF (@m_rtd1 > @delta_on_temp)
					--BEGIN
					--	PRINT @m_rtd1
					--	print @delta_on_temp
					--	PRINT 'TRUE TEMP';
					--END
					--ELSE
					--BEGIN
					--	PRINT @m_rtd1
					--	print @delta_on_temp
					--	PRINT 'FALSE TEMP';
					--END

					SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
					FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

					 IF ISNULL(@utcoffset, '') = ''
						SET @utcoffset = '+08:00';

					SELECT @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

					IF EXISTS (SELECT 'X' FROM #@currentSiteTmpTable WHERE Aircon_status = 1 and ref_aircon_id = @ref_aircon_id)
					BEGIN
						IF EXISTS (SELECT 'X' FROM #@currentSiteTmpTable
						WHERE @m_rtd1 > @Aircon_off_temp  )
						BEGIN
							--============================== BACKUP OFF SCENEARIO ==============================

							IF EXISTS (SELECT 'X' FROM ems_shared.mas.site_aircon_map_info where ref_site_id = @site_id AND aircon_working_type = 'B' AND Aircon_status = 1 and elmnt_ctrl_type = @elemnt_ctrl_type)
							BEGIN
								IF EXISTS (SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND aircon_working_type = 'B' AND  @m_rtd1 <= aircon_off_temp and elmnt_ctrl_type = @elemnt_ctrl_type)
								BEGIN
									SELECT @bkp_aircon_id = ref_aircon_id,@bkp_aircon_ref_elmnt_ctrl_type_id = ref_site_elmt_ctrlr_type_id  FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND aircon_working_type = 'B' and elmnt_ctrl_type = @elemnt_ctrl_type;
									IF(@bkp_aircon_id = 1)
									BEGIN
									   
									    SET @aircon_name = 'AIRCON 1';
										SET @airconrunning_currentmode = 'Backup';
										SET @bkp_aircon_alarm_id = 646;
										SET @bkp_mod_column_id = 139;
									END
									ELSE IF(@bkp_aircon_id = 2)
									BEGIN
									    SET @aircon_name = 'AIRCON 2';
										SET @airconrunning_currentmode = 'Backup';
										SET @bkp_aircon_alarm_id = 647;
										SET @bkp_mod_column_id = 140;
									END
									ELSE IF(@bkp_aircon_id = 3)
									BEGIN
									    SET @aircon_name = 'AIRCON 3';
										SET @airconrunning_currentmode = 'Backup';
										SET @bkp_aircon_alarm_id = 648;
										SET @bkp_mod_column_id = 141;
									END
									ELSE IF(@bkp_aircon_id = 4)
									BEGIN
									    SET @aircon_name = 'AIRCON 4';
										SET @airconrunning_currentmode = 'Backup';
										SET @bkp_aircon_alarm_id = 649;
										SET @bkp_mod_column_id = 142;
									END

									Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@bkp_aircon_ref_elmnt_ctrl_type_id,0,2,@bkp_mod_column_id,0,@elemnt_ctrl_type
									--SELECT @site_code,@bkp_aircon_id  'BACKUP AIRCON OFF' ;

									UPDATE ems_advance.trans.site_element_controller_info SET attempt = 0 WHERE ref_site_elmt_ctrlr_type_id = @bkp_aircon_ref_elmnt_ctrl_type_id AND site_id = @site_id;
									UPDATE ems_shared.mas.site_aircon_map_info SET Aircon_status = 0 WHERE ref_site_id =  @site_id AND ref_aircon_id = @bkp_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
									/*
									IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
									WHERE site_id = @site_id and alarm_id = @bkp_aircon_alarm_id
									and alarm_status = 1)
									BEGIN
										UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
										SET 
											alarm_status = 0,
											is_resolved = 1,												
											resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
											updated_on = GETDATE(),
											received_on_utc = @utcdatetime,
											received_time_resolved = @received_on
										WHERE 
											site_id = @site_id AND
											alarm_id = @bkp_aircon_alarm_id and resolved_on IS NULL;

										--SELECT @site_code ' Aircon I Alarm Updated. ';
									END
									*/

										SET @aircon_id = @bkp_aircon_id;

									INSERT INTO @ref_aircon_id_list (ref_aircon_id,aircon_name)
									SELECT ref_aircon_id,
									  CASE 
										WHEN ref_aircon_id = 1 THEN 'AIRCON 1'
									    WHEN ref_aircon_id = 2 THEN 'AIRCON 2'
										WHEN ref_aircon_id = 3 THEN 'AIRCON 3'
										WHEN ref_aircon_id = 4 THEN 'AIRCON 4'
									END as aircon_name
									FROM [ems_shared].[mas].[site_aircon_map_info]
									WHERE ref_site_id = @site_id
									AND ref_aircon_id != @aircon_id
									AND Aircon_status = 1
									AND is_deleted = 0 and elmnt_ctrl_type = @elemnt_ctrl_type;

									UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
										SET  aircon_status = 0,
											 end_datetime = GETDATE(),
											 received_on = GETDATE()
										WHERE ref_aircon_id IN (SELECT ref_aircon_id FROM @ref_aircon_id_list)
										AND aircon_status = 1 AND ref_site_id = @site_id  and cabin_type = @cabin_type;
										

									update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
									where aircon_status = 0 and ref_aircon_id IN (SELECT ref_aircon_id FROM @ref_aircon_id_list) and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null; 

									

									
									IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
									where ref_site_id = @site_id and ref_aircon_id = @bkp_aircon_id and aircon_status = 1 and cabin_type = @cabin_type)
										Begin
											UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
											set
											aircon_status = 0,
											end_datetime = GetDate(),
											received_on = GetDate()
											where ref_site_id = @site_id and ref_aircon_id = @bkp_aircon_id and aircon_status = 1 and cabin_type = @cabin_type;

											
										End

										IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
									    where ref_site_id = @site_id and ref_aircon_id = @bkp_aircon_id and cabin_type = @cabin_type and  running_duration is null)
										Begin
											update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
										   where aircon_status = 0 and ref_aircon_id = @bkp_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										End
										
										IF Not EXISTS (SELECT ('X') FROM [ems_shared].[mas].[site_aircon_map_history_info]
									   WHERE ref_site_id = @site_id
									   AND ref_aircon_id IN (SELECT ref_aircon_id FROM @ref_aircon_id_list)
									   AND aircon_status = 1 and cabin_type = @cabin_type)
										BEGIN
											
											SELECT  @aircon_currentmode = aircon_working_type
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id
											AND ref_aircon_id IN (SELECT ref_aircon_id FROM @ref_aircon_id_list) and elmnt_ctrl_type = @elemnt_ctrl_type;

											
											INSERT INTO [ems_shared].[mas].[site_aircon_map_history_info] 
											(aircon_name, aircon_type, ref_aircon_id, ref_site_id, site_name, aircon_status, currnt_ruuning_mode, aircon_temperature, start_datetime, end_datetime, running_duration, received_on, auto_manual_mode, cabin_type)
											SELECT 
												aircon_name,@aircon_currentmode,ref_aircon_id,@site_id,@site_name,1,'Delta',@m_rtd1,GETDATE(),NULL,	NULL,GETDATE(),'Auto', 'Cabin A'
											FROM @ref_aircon_id_list;

										END

										
									
								END
								
							END


							

							--======================== WHILE DELTA ON CONTINUOUS RUNNING SCENARIO =============================
							IF(@total_running_mins <= @curr_running_mins)
							BEGIN

							

								IF EXISTS (SELECT 'X' FROM #@currentSiteTmpTable WHERE @m_rtd1 >= @delta_on_temp OR @m_rtd1 BETWEEN @delta_off_temp AND @delta_on_temp  AND @m_rtd1 <> @delta_off_temp)
								BEGIN
																		
									UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0, Aircon_status = 1,Aircon_Cyclic_status = 0,Aircon_start_on = GETDATE(), calculated_running_mins = 0 
									WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

									UPDATE #@currentSiteTmpTable SET curr_running_mins = 0, Aircon_status = 1,Aircon_Cyclic_status = 0,Aircon_start_on = GETDATE(),	calculated_running_mins = 0 
									WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
								END

								--================================ SINGLE AIRCON CONTINUOUS RUNNING SCENARIO =======================================

								ELSE IF (@no_of_Cyclic_Aircon = 1 )
								BEGIN
									UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0, Aircon_status = 1,Aircon_Cyclic_status = 0,Aircon_start_on = GETDATE(), calculated_running_mins = 0 
									WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

									UPDATE #@currentSiteTmpTable SET curr_running_mins = 0, Aircon_status = 1,Aircon_Cyclic_status = 0,Aircon_start_on = GETDATE(),	calculated_running_mins = 0 
									WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
								END

								ELSE IF (@no_of_Cyclic_Aircon <> 1)
								BEGIN

				--==================================== AIRCON CYCLIC TEMPERATURE AUTO AIRCON ON/OFF SCENARIO =================================
				
									IF(@ref_aircon_id = 1)
										SET @mod_column_id = 139;
									ELSE IF (@ref_aircon_id = 2)
										SET @mod_column_id =  140;
									ELSE IF (@ref_aircon_id = 3)
										SET @mod_column_id =  141;
									ELSE IF (@ref_aircon_id = 4)
										SET @mod_column_id =  142;

									IF(@no_of_Cyclic_Aircon  =  4)
									BEGIN 
										UPDATE ems_shared.mas.site_aircon_map_info SET  Aircon_status = 0,Aircon_Cyclic_status = 2, calculated_running_mins = 0,curr_running_mins = @total_running_mins
										WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

										UPDATE #@currentSiteTmpTable SET  Aircon_status = 0,Aircon_Cyclic_status = 2, calculated_running_mins = 0,curr_running_mins = @total_running_mins
										WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
									END

									IF(@no_of_Cyclic_Aircon  =  3)
									BEGIN 
										UPDATE ems_shared.mas.site_aircon_map_info SET  Aircon_status = 0,Aircon_Cyclic_status = 2, calculated_running_mins = 0,curr_running_mins = @total_running_mins
										WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

										UPDATE #@currentSiteTmpTable SET  Aircon_status = 0,Aircon_Cyclic_status = 2, calculated_running_mins = 0,curr_running_mins = @total_running_mins
										WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
									END

									
									IF(@no_of_Cyclic_Aircon  =  2)
									BEGIN 
										UPDATE ems_shared.mas.site_aircon_map_info SET  Aircon_status = 0,Aircon_Cyclic_status = 2, calculated_running_mins = 0,curr_running_mins = 0
										WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

										UPDATE #@currentSiteTmpTable SET  Aircon_status = 0,Aircon_Cyclic_status = 2, calculated_running_mins = 0,curr_running_mins = 0
										WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
									END

									IF (@no_of_Cyclic_Aircon = 4 AND @Reset_Cyclic_status = 3)
									BEGIN
										PRINT 'SUCCESS';
										UPDATE ems_shared.mas.site_aircon_map_info SET Aircon_Cyclic_status = 0, curr_running_mins = 0, Aircon_start_on = null where ref_site_id = @site_id  and elmnt_ctrl_type = @elemnt_ctrl_type;
										UPDATE #@currentSiteTmpTable SET Aircon_Cyclic_status = 0, curr_running_mins = 0, Aircon_start_on = null where site_id = @site_id;
									END

									IF (@no_of_Cyclic_Aircon = 3 AND @Reset_Cyclic_status = 2)
									BEGIN
										PRINT 'SUCCESS';
										UPDATE ems_shared.mas.site_aircon_map_info SET Aircon_Cyclic_status = 0, curr_running_mins = 0, Aircon_start_on = null where ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
										UPDATE #@currentSiteTmpTable SET Aircon_Cyclic_status = 0, curr_running_mins = 0, Aircon_start_on = null where site_id = @site_id;
									END

									IF (@no_of_Cyclic_Aircon = 2 AND @Reset_Cyclic_status = 1)
									BEGIN
										--PRINT 'SUCCESS';
										UPDATE ems_shared.mas.site_aircon_map_info SET Aircon_Cyclic_status = 0, curr_running_mins = 0, Aircon_start_on = null where ref_site_id = @site_id  and elmnt_ctrl_type = @elemnt_ctrl_type;
										UPDATE #@currentSiteTmpTable SET Aircon_Cyclic_status = 0, curr_running_mins = 0, Aircon_start_on = null where site_id = @site_id;
									END

									
									IF EXISTS (SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_aircon_id <> @ref_aircon_id AND ref_site_id = @site_id AND aircon_working_type = 'C' AND Aircon_status = 0 AND (curr_running_mins = 0 OR Aircon_cyclic_status = 1)  and elmnt_ctrl_type = @elemnt_ctrl_type)
									BEGIN

										--IF(@ref_aircon_id = 1 AND @Aircon_Cyclic_status = 1)
										--BEGIN
										--	SET @IB_aircon_id = 1;
										--	SELECT @IB_aircon_id;
										--END
										--ELSE IF(@ref_aircon_id = 2 AND @Aircon_Cyclic_status = 1)
										--BEGIN
										--	SET @IB_aircon_id = 2;
										--	SELECT @IB_aircon_id;
										--END
										--ELSE IF(@ref_aircon_id = 3 AND @Aircon_Cyclic_status = 1)
										--BEGIN
										--	SET @IB_aircon_id = 3;
										--	SELECT @IB_aircon_id;
										--END
										--ELSE
										--BEGIN

										--END	
											SELECT	TOP 1 @IB_aircon_id = ref_aircon_id, @IB_ref_elmnt_ctrl_type_id = ref_site_elmt_ctrlr_type_id FROM ems_shared.mas.site_aircon_map_info WHERE ref_aircon_id <> @ref_aircon_id AND ref_site_id = @site_id AND aircon_working_type = 'C' AND Aircon_status = 0 AND (curr_running_mins = 0 OR (Aircon_cyclic_status = 0 OR Aircon_cyclic_status = 1))  AND elmnt_ctrl_type = @elemnt_ctrl_type ORDER BY ref_aircon_id ASC
											print @IB_aircon_id
											PRINT 'SUCCESS  IIII';
																	

										SELECT @total_running_mins1 = total_running_mins, @curr_running_mins1 = curr_running_mins FROM #@currentSiteTmpTable WHERE ref_aircon_id = @IB_aircon_id
										
										IF(@IB_aircon_id = 1)
										BEGIN
											UPDATE ems_advance.trans.site_element_controller_info SET attempt = 0 WHERE ref_site_elmt_ctrlr_type_id = @IB_ref_elmnt_ctrl_type_id AND site_id = @site_id

											Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@IB_ref_elmnt_ctrl_type_id,1,2,139,0,@elemnt_ctrl_type
											--SELECT @site_code,@IB_aircon_id  ' AUTO AIRCON ON' ;
											

											IF(@total_running_mins1 = @curr_running_mins1)
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												UPDATE #@currentSiteTmpTable
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id
												SET @Aircon_start_on = GETDATE();
											END
											ELSE IF (@total_running_mins1 >  @curr_running_mins1 AND @curr_running_mins1 <> 0)
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 1
												WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												UPDATE #@currentSiteTmpTable 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 1
												WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id
												SET @Aircon_start_on = GETDATE();
											END
											ELSE
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status =0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												UPDATE #@currentSiteTmpTable 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status =0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id
												SET @Aircon_start_on = GETDATE();
											END
										
										/*
											IF NOT EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
											where site_id = @site_id and alarm_id = 290
											and alarm_status = 1)
											BEGIN
								
													INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
														(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
													VALUES 
														(@gateway_code, @gateway_id, @site_code, @site_name, 646,'AIRCON 1 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(), @cabin_type);
 
													--SELECT @site_code ' Successfully Inserted Aircon I On Alarm Inserted. ' ;
 
											END	
											*/
											IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 1  and aircon_status = 1 and cabin_type =  @cabin_type)
											Begin
												SELECT @aircon1_currentmode = [aircon_working_type] 
												FROM [ems_shared].[mas].[site_aircon_map_info]
												WHERE ref_site_id = @site_id AND ref_aircon_id = 1 and elmnt_ctrl_type = @elemnt_ctrl_type;
												print @aircon1_currentmode;
												print @m_rtd1;

												-- Aircon1 History inserting
												Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										    (aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                            values('AIRCON 1',@aircon1_currentmode,1,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
											End
										END
										ELSE IF(@IB_aircon_id = 2)
										BEGIN
											UPDATE ems_advance.trans.site_element_controller_info SET attempt = 0 WHERE ref_site_elmt_ctrlr_type_id = @IB_ref_elmnt_ctrl_type_id AND site_id = @site_id;
											
											Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@IB_ref_elmnt_ctrl_type_id,1,2,140,0,@elemnt_ctrl_type
											--SELECT @site_code,@IB_aircon_id  ' AUTO AIRCON ON' ;
											
											

											IF(@total_running_mins1 = @curr_running_mins1)
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												UPDATE #@currentSiteTmpTable
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id
												SET @Aircon_start_on = GETDATE();
											END
											ELSE IF (@total_running_mins1 >  @curr_running_mins1 AND @curr_running_mins1 <> 0)
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 1
												WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												UPDATE #@currentSiteTmpTable 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 1
												WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id
												SET @Aircon_start_on = GETDATE();
											END
											ELSE
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status =0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												UPDATE #@currentSiteTmpTable 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status =0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id
												SET @Aircon_start_on = GETDATE();
											END
										
										/*
											IF NOT EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
											where site_id = @site_id and alarm_id = 291
											and alarm_status = 1)
											BEGIN
								
													INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
														(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
													VALUES 
														(@gateway_code, @gateway_id, @site_code, @site_name, 647,'AIRCON 2 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
													--SELECT @site_code ' Successfully Inserted Aircon II On Alarm Inserted. ' ;
 
											END	
											*/
											IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 2   and aircon_status = 1 and cabin_type = @cabin_type )
												Begin
												SELECT @aircon2_currentmode = [aircon_working_type] 
												FROM [ems_shared].[mas].[site_aircon_map_info]
												WHERE ref_site_id = @site_id AND ref_aircon_id = 2 and elmnt_ctrl_type = @elemnt_ctrl_type;
												print @aircon2_currentmode;
												print @m_rtd1;

												-- Aircon History inserting
												Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										      (aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                             values('AIRCON 2',@aircon2_currentmode,2,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto', @cabin_type);
											End

										END
										ELSE IF(@IB_aircon_id = 3)
										BEGIN
											UPDATE ems_advance.trans.site_element_controller_info SET attempt = 0 WHERE ref_site_elmt_ctrlr_type_id = @IB_ref_elmnt_ctrl_type_id AND site_id = @site_id;

											Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@IB_ref_elmnt_ctrl_type_id,1,2,141,0,@elemnt_ctrl_type
											--SELECT @site_code,@IB_aircon_id  ' AUTO AIRCON ON' ;

											

											IF(@total_running_mins1 = @curr_running_mins1)
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												UPDATE #@currentSiteTmpTable
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id
												SET @Aircon_start_on = GETDATE();
											END
											ELSE IF (@total_running_mins1 >  @curr_running_mins1 AND @curr_running_mins1 <> 0)
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 1
												WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												UPDATE #@currentSiteTmpTable 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 1
												WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id
												SET @Aircon_start_on = GETDATE();
											END
											ELSE
											BEGIN
												print '3 UPDATED'
												PRINT @IB_aircon_id
												UPDATE ems_shared.mas.site_aircon_map_info 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status =0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												UPDATE #@currentSiteTmpTable 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status =0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id
												SET @Aircon_start_on = GETDATE();
											END
										
										/*
											IF NOT EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
											where site_id = @site_id and alarm_id = 292
											and alarm_status = 1)
											BEGIN
								
													INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
														(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
													VALUES 
														(@gateway_code, @gateway_id, @site_code, @site_name, 648,'AIRCON 3 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
													--SELECT @site_code ' Successfully Inserted Aircon I On Alarm Inserted. ' ;
 
											END	
											*/
											IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 3    and aircon_status = 1 and cabin_type = @cabin_type )
												Begin
												SELECT @aircon3_currentmode = [aircon_working_type] 
												FROM [ems_shared].[mas].[site_aircon_map_info]
												WHERE ref_site_id = @site_id AND ref_aircon_id = 3 and elmnt_ctrl_type = @elemnt_ctrl_type;
												print @aircon3_currentmode;
												print @m_rtd1;

												-- Aircon History inserting
												Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										      (aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                             values('AIRCON 3',@aircon3_currentmode,3,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
											End
										END
										ELSE IF(@IB_aircon_id = 4)
										BEGIN
											UPDATE ems_advance.trans.site_element_controller_info SET attempt = 0 WHERE ref_site_elmt_ctrlr_type_id = @IB_ref_elmnt_ctrl_type_id AND site_id = @site_id;
											
											Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@IB_ref_elmnt_ctrl_type_id,1,2,142,0,@elemnt_ctrl_type
											--SELECT @site_code,@IB_aircon_id  ' AUTO AIRCON ON' ;
											
											

											IF(@total_running_mins1 = @curr_running_mins1)
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												UPDATE #@currentSiteTmpTable
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id;
												SET @Aircon_start_on = GETDATE();
											END
											ELSE IF (@total_running_mins1 >  @curr_running_mins1 AND @curr_running_mins1 <> 0)
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 1
												WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												UPDATE #@currentSiteTmpTable 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status = 1
												WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id
												SET @Aircon_start_on = GETDATE();
											END
											ELSE
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status =0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												UPDATE #@currentSiteTmpTable 
												SET Aircon_start_on = GETDATE(),
													Aircon_status = 1,
													Aircon_Cyclic_status =0,
													curr_running_mins = 0
												WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id
												SET @Aircon_start_on = GETDATE();
											END
										
										/*
											IF NOT EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
											where site_id = @site_id and alarm_id = 638
											and alarm_status = 1)
											BEGIN
								
													INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
														(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
													VALUES 
														(@gateway_code, @gateway_id, @site_code, @site_name, 649,'AIRCON 4 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
													--SELECT @site_code ' Successfully Inserted Aircon II On Alarm Inserted. ' ;
 
											END	
											*/
											IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 4   and aircon_status = 1 and cabin_type = @cabin_type )
												Begin
												SELECT @aircon4_currentmode = [aircon_working_type] 
												FROM [ems_shared].[mas].[site_aircon_map_info]
												WHERE ref_site_id = @site_id AND ref_aircon_id = 4 and elmnt_ctrl_type = @elemnt_ctrl_type;
												print @aircon4_currentmode;
												print @m_rtd1;

												-- Aircon History inserting
												Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										      (aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                             values('AIRCON 4',@aircon4_currentmode,4,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
											End

										END
									END

									Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,@mod_column_id,0,@elemnt_ctrl_type
									--SELECT @site_code,@ref_aircon_id  ' AUTO AIRCON OFF' ;


									IF (@ref_aircon_id = 1)
									BEGIN
									/*
										IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										WHERE site_id = @site_id and alarm_id = 646
										and alarm_status = 1)
										BEGIN
											UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
											SET 
												alarm_status = 0,
												is_resolved = 1,												
												resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
												updated_on = GETDATE(),
												received_on_utc = @utcdatetime,
												received_time_resolved = @received_on
											WHERE 
												site_id = @site_id AND
												alarm_id = 646 and resolved_on IS NULL;

											--SELECT @site_code ' Aircon I Alarm Updated. ';
										END
										*/
											IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 1 and aircon_status = 1 and cabin_type = @cabin_type)
											Begin
												UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = 1  and aircon_status = 1 and cabin_type = @cabin_type;

											End
											IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 1 and cabin_type = @cabin_type and  running_duration is null)
												Begin
													update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
												   where aircon_status = 0 and ref_aircon_id = 1 and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										      End
									END
									ELSE IF (@ref_aircon_id = 2)
									BEGIN
									/*
										IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										WHERE site_id = @site_id and alarm_id = 647
										and alarm_status = 1)
										BEGIN
											UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
											SET 
												alarm_status = 0,
												is_resolved = 1,												
												resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
												updated_on = GETDATE(),
												received_on_utc = @utcdatetime,
												received_time_resolved = @received_on
											WHERE 
												site_id = @site_id AND
												alarm_id = 647 and resolved_on IS NULL;

											--SELECT @site_code ' Aircon II Alarm Updated. ';
										END
										*/
										IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 2 and aircon_status = 1 and cabin_type = @cabin_type)
											Begin
												UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = 2 and aircon_status = 1 and cabin_type = @cabin_type;

											End

											IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 2 and cabin_type = @cabin_type and  running_duration is null)
											  Begin
													update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
												   where aircon_status = 0 and ref_aircon_id = 2 and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										      End
									END
									ELSE IF (@ref_aircon_id = 3)
									BEGIN
									/*
										IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										WHERE site_id = @site_id and alarm_id = 648
										and alarm_status = 1)
										BEGIN
											UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
											SET 
												alarm_status = 0,
												is_resolved = 1,												
												resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
												updated_on = GETDATE(),
												received_on_utc = @utcdatetime,
												received_time_resolved = @received_on
											WHERE 
												site_id = @site_id AND
												alarm_id = 648 and resolved_on IS NULL;

											--SELECT @site_code ' Aircon III Alarm Updated. ';
										END
										*/
										IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 3 and aircon_status = 1 and cabin_type = @cabin_type)
											Begin
												UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = 3 and aircon_status = 1 and cabin_type = @cabin_type;

											End
											IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = 3 and cabin_type = @cabin_type and  running_duration is null)
												Begin
													update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
												   where aircon_status = 0 and ref_aircon_id = 3 and ref_site_id = @site_id  and cabin_type = @cabin_type and running_duration is null;

										      End
									END
									ELSE IF (@ref_aircon_id = 4)
									BEGIN
									/*
										IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										WHERE site_id = @site_id and alarm_id = 649
										and alarm_status = 1)
										BEGIN
											UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
											SET 
												alarm_status = 0,
												is_resolved = 1,												
												resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
												updated_on = GETDATE(),
												received_on_utc = @utcdatetime,
												received_time_resolved = @received_on
											WHERE 
												site_id = @site_id AND
												alarm_id = 649 and resolved_on IS NULL;

											--SELECT @site_code ' Aircon IV Alarm Updated. ';
										END
										*/
										IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 4 and aircon_status = 1 and cabin_type = @cabin_type)
											Begin
												UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = 4 and aircon_status = 1 and cabin_type = @cabin_type

											End

											IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 4 and cabin_type = @cabin_type and  running_duration is null)
											  Begin
													update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
												   where aircon_status = 0 and ref_aircon_id = 4 and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										      End
									END

									
									
								END

						
							END
						
							IF(@total_running_mins > @curr_running_mins)
							BEGIN

								SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);

								SET @calculated_current_mins = @total_running_mins - @current_mins;

																		
								IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
								BEGIN

									SET @balance_mins = @total_running_mins - @curr_running_mins;

									SET @added_current_mins = @curr_running_mins + @calculated_running_mins;
									print  @added_current_mins 
									
									UPDATE ems_shared.mas.site_aircon_map_info SET calculated_running_mins = @calculated_current_mins
									WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id  and elmnt_ctrl_type = @elemnt_ctrl_type;

									UPDATE #@currentSiteTmpTable SET calculated_running_mins = @calculated_current_mins
									WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
											
									

									IF(@total_running_mins <= @added_current_mins)
									BEGIN
										--print 'uiehrewhewki'
										UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins
										WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

										UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins
										WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
									END		
							
								END											
								ELSE 
								BEGIN

									UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
									WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

									UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
									WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
																							   												 
								END
							
							END

						END
					END

					IF EXISTS (SELECT 'X' FROM #@currentSiteTmpTable WHERE @m_rtd1 BETWEEN @Aircon_off_temp AND @delta_off_temp )
					BEGIN
						PRINT  'DELTA OFF TEMP'
						SELECT @Aircon_Running_Count = COUNT(*) FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND Aircon_status = 1 AND aircon_working_type = 'C' and elmnt_ctrl_type = @elemnt_ctrl_type;
						IF (@Aircon_Running_Count >= 2)
						BEGIN

							--IF EXISTS (SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND Aircon_Cyclic_status <> 1)
							--BEGIN
							--	SELECT  ref_aircon_id FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND Aircon_Cyclic_status <> 1
							--END
							SELECT TOP 1 @delta_off_aircon = ref_aircon_id from #@currentSiteTmpTable
							where curr_running_mins = (select MIN(curr_running_mins) from #@currentSiteTmpTable WHERE Aircon_status = 1) AND Aircon_status = 1 
							--AND Aircon_Cyclic_status <> 1
							PRINT '@delta_off_aircon'
							PRINT @delta_off_aircon
							IF(@Aircon_status = 1)
							BEGIN					
															
								IF( @total_running_mins >= @curr_running_mins)
								BEGIN
									IF(@delta_off_aircon = 1  and @ref_aircon_id = 1)
									BEGIN
										SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);

										SET @calculated_current_mins = @total_running_mins - @current_mins;
							
										IF(@calculated_current_mins >=  @total_running_mins)
										BEGIN
											print 'completed'
											SET @calculated_current_mins = @total_running_mins;
											SET @Aircon_Cyclic_status = 2;
										END
										ELSE IF(@total_running_mins > @curr_running_mins AND @curr_running_mins <> 0)
										BEGIN
											SET @calculated_current_mins = @calculated_current_mins + @curr_running_mins;
											SET @Aircon_Cyclic_status = 1;
										 print 'incompleted'
										END
										ELSE 
										BEGIN
										 SET @Aircon_Cyclic_status = 0;
										 SET @calculated_current_mins = 0;
										END

										UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status,
										Aircon_start_on = null, calculated_running_mins = 0 
										WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

										UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status,
										Aircon_start_on = null, calculated_running_mins = 0 
										WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id

										Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,139,0,@elemnt_ctrl_type
										--SELECT @site_code  'DELTA OFF AIRCON I OFF' ;
										
										UPDATE ems_advance.trans.site_element_controller_info SET attempt = 0 WHERE ref_site_elmt_ctrlr_type_id = @ref_site_elmt_ctrlr_type_id AND site_id = @site_id;
										/*
										IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										WHERE site_id = @site_id and alarm_id = 646
										and alarm_status = 1)
										BEGIN
											UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
											SET 
												alarm_status = 0,
												is_resolved = 1,												
												resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
												updated_on = GETDATE(),
												received_on_utc = @utcdatetime,
												received_time_resolved = @received_on
											WHERE 
												site_id = @site_id AND
												alarm_id = 646 and resolved_on IS NULL;

											--SELECT @site_code ' Aircon I Alarm Updated. ';
										END
										*/
										IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 1 and aircon_status = 1 and cabin_type = @cabin_type)
											Begin
												UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = 1 and aircon_status = 1 and cabin_type = @cabin_type;

											End

											IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = 1 and cabin_type = @cabin_type and  running_duration is null)
												Begin
													update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
												   where aircon_status = 0 and ref_aircon_id = 1 and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										      End
									END

									ELSE IF(@delta_off_aircon = 2 and @ref_aircon_id = 2)
									BEGIN
										SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);

										SET @calculated_current_mins = @total_running_mins - @current_mins;
							
										IF(@calculated_current_mins >=  @total_running_mins)
										BEGIN
											print 'completed'
											SET @calculated_current_mins = @total_running_mins;
											SET @Aircon_Cyclic_status = 2;
										END
										ELSE IF(@total_running_mins > @curr_running_mins AND @curr_running_mins <> 0)
										BEGIN
											SET @calculated_current_mins = @calculated_current_mins + @curr_running_mins;
											SET @Aircon_Cyclic_status = 1;
										 print 'incompleted'
										END
										ELSE 
										BEGIN
										 SET @Aircon_Cyclic_status = 0;
										 SET @calculated_current_mins = 0;
										END

										UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status,
										Aircon_start_on = null, calculated_running_mins = 0 
										WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

										UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status,
										Aircon_start_on = null, calculated_running_mins = 0 
										WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id

										Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,140,0,@elemnt_ctrl_type
										--SELECT @site_code  'DELTA OFF AIRCON II OFF' ;
										
										UPDATE ems_advance.trans.site_element_controller_info SET attempt = 0 WHERE ref_site_elmt_ctrlr_type_id = @ref_site_elmt_ctrlr_type_id AND site_id = @site_id
										/*
										IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										WHERE site_id = @site_id and alarm_id = 647
										and alarm_status = 1)
										BEGIN
											UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
											SET 
												alarm_status = 0,
												is_resolved = 1,												
												resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
												updated_on = GETDATE(),
												received_on_utc = @utcdatetime,
												received_time_resolved = @received_on
											WHERE 
												site_id = @site_id AND
												alarm_id = 647 and resolved_on IS NULL;

											--SELECT @site_code ' Aircon II Alarm Updated. ';
										END
										*/
										IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 2 and aircon_status = 1 and cabin_type = @cabin_type)
											Begin
												UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = 2 and aircon_status = 1 and cabin_type = @cabin_type;
											End

											IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = 2 and cabin_type = @cabin_type and  running_duration is null)
												Begin
													update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
												   where aircon_status = 0 and ref_aircon_id = 2 and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										      End
									END	
									ELSE IF(@delta_off_aircon = 3 and @ref_aircon_id = 3)
									BEGIN
										SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);

										SET @calculated_current_mins = @total_running_mins - @current_mins;
							
										IF(@calculated_current_mins >=  @total_running_mins)
										BEGIN
											print 'completed'
											SET @calculated_current_mins = @total_running_mins;
											SET @Aircon_Cyclic_status = 2;
										END
										ELSE IF(@total_running_mins > @curr_running_mins AND @curr_running_mins <> 0)
										BEGIN
											SET @calculated_current_mins = @calculated_current_mins + @curr_running_mins;
											SET @Aircon_Cyclic_status = 1;
										 print 'incompleted'
										END
										ELSE 
										BEGIN
										 SET @Aircon_Cyclic_status = 0;
										 SET @calculated_current_mins = 0;
										END

										UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status,
										Aircon_start_on = null, calculated_running_mins = 0 
										WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

										UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status,
										Aircon_start_on = null, calculated_running_mins = 0 
										WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id

										Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,141,0,@elemnt_ctrl_type
										--SELECT @site_code  'DELTA OFF AIRCON III OFF' ;
										
										UPDATE ems_advance.trans.site_element_controller_info SET attempt = 0 WHERE ref_site_elmt_ctrlr_type_id = @ref_site_elmt_ctrlr_type_id AND site_id = @site_id
										/*
										IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										WHERE site_id = @site_id and alarm_id = 648
										and alarm_status = 1)
										BEGIN
											UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
											SET 
												alarm_status = 0,
												is_resolved = 1,												
												resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
												updated_on = GETDATE(),
												received_on_utc = @utcdatetime,
												received_time_resolved = @received_on
											WHERE 
												site_id = @site_id AND
												alarm_id = 648 and resolved_on IS NULL;

											--SELECT @site_code ' Aircon III Alarm Updated. ';
										END
										*/
										IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 3 and aircon_status = 1 and cabin_type = @cabin_type)
											Begin
												UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = 3 and aircon_status = 1 and cabin_type = @cabin_type;
											End

											IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = 3 and cabin_type = @cabin_type and  running_duration is null)
												Begin
													update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
												   where aircon_status = 0 and ref_aircon_id = 3 and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										      End
									END		
									ELSE IF(@delta_off_aircon = 4 and @ref_aircon_id = 4)
									BEGIN
										SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);

										SET @calculated_current_mins = @total_running_mins - @current_mins;
							
										IF(@calculated_current_mins >=  @total_running_mins)
										BEGIN
											print 'completed'
											SET @calculated_current_mins = @total_running_mins;
											SET @Aircon_Cyclic_status = 2;
										END
										ELSE IF(@total_running_mins > @curr_running_mins AND @curr_running_mins <> 0)
										BEGIN
											SET @calculated_current_mins = @calculated_current_mins + @curr_running_mins;
											SET @Aircon_Cyclic_status = 1;
										 print 'incompleted'
										END
										ELSE 
										BEGIN
										 SET @Aircon_Cyclic_status = 0;
										 SET @calculated_current_mins = 0;
										END

										UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status,
										Aircon_start_on = null, calculated_running_mins = 0 
										WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

										UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status,
										Aircon_start_on = null, calculated_running_mins = 0 
										WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id

										Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,142,0,@elemnt_ctrl_type
										--SELECT @site_code  'DELTA OFF AIRCON IV OFF' ;
										
										UPDATE ems_advance.trans.site_element_controller_info SET attempt = 0 WHERE ref_site_elmt_ctrlr_type_id = @ref_site_elmt_ctrlr_type_id AND site_id = @site_id
										/*
										IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										WHERE site_id = @site_id and alarm_id = 649
										and alarm_status = 1)
										BEGIN
											UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
											SET 
												alarm_status = 0,
												is_resolved = 1,												
												resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
												updated_on = GETDATE(),
												received_on_utc = @utcdatetime,
												received_time_resolved = @received_on
											WHERE 
												site_id = @site_id AND
												alarm_id = 649 and resolved_on IS NULL;

											--SELECT @site_code ' Aircon II Alarm Updated. ';
										END
										*/
										IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 4 and aircon_status = 1 and cabin_type = @cabin_type)
											Begin
												UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = 4 and aircon_status = 1 and cabin_type = @cabin_type;
											End

											IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = 4 and cabin_type = @cabin_type and  running_duration is null)
												Begin
													update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
												   where aircon_status = 0 and ref_aircon_id = 4 and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										      End
									END	
								END
									
							END		
						END
						--IF EXISTS (SELECT 'X' FROM #@currentSiteTmpTable )
					END
					ELSE IF EXISTS (SELECT 'X' FROM #@currentSiteTmpTable WHERE @m_rtd1 >= @delta_on_temp)
					BEGIN
						PRINT  'DELTA ON TEMP'
						
						SELECT @Aircon_Running_Count = COUNT(*) FROM #@currentSiteTmpTable WHERE Aircon_status = 1;
						select @delta_aircon_id = ref_aircon_id FROM #@currentSiteTmpTable WHERE Aircon_status = 1;
					   
						If (@delta_aircon_id = 1)
						BEGIN
							SET @delta_aircon_name = 'AIRCON 1'
						END
						ELSE If (@delta_aircon_id = 2)
						BEGIN
							SET @delta_aircon_name = 'AIRCON 2'
						END
						ELSE If (@delta_aircon_id = 3)
						BEGIN
							SET @delta_aircon_name = 'AIRCON 3'
						END
						ELSE If (@delta_aircon_id = 4)
						BEGIN
							SET @delta_aircon_name = 'AIRCON 4'
						END

						IF ( @Aircon_Running_Count < @no_of_Cyclic_Aircon) --- need to set cyclic dynamic
						BEGIN
							IF EXISTS (SELECT 'X' FROM #@currentSiteTmpTable WHERE Aircon_status = 0 AND ref_aircon_id = @ref_aircon_id)
							BEGIN
							
								IF(@ref_aircon_id = 1)
								BEGIN
									IF(@Aircon_status = 0 )
									BEGIN
									
										Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,139,0,@elemnt_ctrl_type
										--SELECT @site_code  'DELTA AIRCON I ON' ;
										
										IF(@total_running_mins = @curr_running_mins)
										BEGIN
										
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											--select * from ems_shared.mas.site_aircon_map_info where ref_site_id = @site_id
											UPDATE #@currentSiteTmpTable
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE IF (@total_running_mins >  @curr_running_mins AND @curr_running_mins <> 0)
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										
										/*
										IF NOT EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										where site_id = @site_id and alarm_id = 646
										and alarm_status = 1)
										BEGIN
								
											INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
												(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
											VALUES 
												(@gateway_code, @gateway_id, @site_code, @site_name, 646,'AIRCON 1 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
											--SELECT @site_code ' Successfully Inserted Aircon I On Alarm Inserted. ' ;
 
										END		
										*/
										
										IF  Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1  and cabin_type = @cabin_type and currnt_ruuning_mode = 'Cyclic')
											Begin
												update [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1 and currnt_ruuning_mode = 'Cyclic' and cabin_type = @cabin_type;

											update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
											where aircon_status = 0 and ref_aircon_id = @delta_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type; 
											End

											


											IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1  and cabin_type = @cabin_type)
											Begin
											SELECT @aircon1_currentmode = [aircon_working_type] 
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id AND ref_aircon_id = @delta_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											

											-- Aircon1 History inserting
										Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                         values(@delta_aircon_name,@aircon1_currentmode,@delta_aircon_id,@site_id,@site_name,1,'Delta',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										
											End


										IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = 1   and aircon_status = 1 and cabin_type = @cabin_type )
											Begin
											SELECT @aircon1_currentmode = [aircon_working_type] 
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id AND ref_aircon_id = 1 and elmnt_ctrl_type = @elemnt_ctrl_type;
											print @aircon1_currentmode;
											print @m_rtd1;

											-- Aircon1 History inserting
										Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                         values('AIRCON 1',@aircon1_currentmode,1,@site_id,@site_name,1,'Delta',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										
											End

											

									END

									IF(@Aircon_status = 1)
									BEGIN
									
										IF(@total_running_mins = @curr_running_mins)
										BEGIN										
											UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 0, calculated_running_mins = 0,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id	 and elmnt_ctrl_type = @elemnt_ctrl_type;
											
											UPDATE #@currentSiteTmpTable SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 0, calculated_running_mins = 0,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id	
											--PRINT 'AIRCON I UPDATED'
											PRINT 'DELTA Aircon I is Running UPDATED'
											
										END
										IF(@total_running_mins > @curr_running_mins)
										BEGIN

											SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);

											SET @calculated_current_mins = @total_running_mins - @current_mins;
											
											IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
											BEGIN
											--print @calculated_current_mins;
											--print @added_current_mins;

												SET @balance_mins = @total_running_mins - @curr_running_mins;

												SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
												IF(@total_running_mins <= @added_current_mins)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

													UPDATE #@currentSiteTmpTable SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
												END																						
																								
											END											
											ELSE 
											BEGIN

												UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
												WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

												UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
												WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
																							   												 
											END
										END
									END
								END
								ELSE IF(@ref_aircon_id = 2)
								BEGIN
									IF(@Aircon_status = 0 )
									BEGIN
										Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,140,0,@elemnt_ctrl_type
										--SELECT @site_code  'DELTA AIRCON II ON' ;

										IF(@total_running_mins = @curr_running_mins)
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE IF (@total_running_mins >  @curr_running_mins  AND @curr_running_mins <> 0)
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										/*
										IF NOT exists (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										where site_id = @site_id and alarm_id = 647
										and alarm_status = 1)
										BEGIN
								
												INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
													(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
												VALUES 
													(@gateway_code, @gateway_id, @site_code, @site_name, 647,'AIRCON 2 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
												--SELECT @site_code ' Successfully Inserted Aircon II On Alarm Inserted. ' ;
 
										END	
										*/
										IF  Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1  and cabin_type = @cabin_type and currnt_ruuning_mode = 'Cyclic')
											Begin
												update [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1 and currnt_ruuning_mode = 'Cyclic' and cabin_type = @cabin_type

											update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
											where aircon_status = 0 and ref_aircon_id = @delta_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type; 
											End

											


											IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1  and cabin_type = @cabin_type)
											Begin
											SELECT @aircon1_currentmode = [aircon_working_type] 
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id AND ref_aircon_id = @delta_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											print @aircon1_currentmode;
											print @m_rtd1;

											-- Aircon1 History inserting
										Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                         values(@delta_aircon_name,@aircon1_currentmode,@delta_aircon_id,@site_id,@site_name,1,'Delta',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										
											End

										IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = 2   and aircon_status = 1 and cabin_type = @cabin_type )
										Begin
											SELECT @aircon2_currentmode = [aircon_working_type] 
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id AND ref_aircon_id = 2 and elmnt_ctrl_type = @elemnt_ctrl_type;
											print @aircon2_currentmode;
											print @m_rtd1;

											-- Aircon History inserting
										Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                         values('AIRCON 2',@aircon2_currentmode,2,@site_id,@site_name,1,'Delta',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										End

									END
									
									IF(@Aircon_status = 1 )
									BEGIN
									--SELECT 'Aircon II is Running'
										IF(@total_running_mins <= @curr_running_mins)
										BEGIN
											
											UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 2,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type

											UPDATE #@currentSiteTmpTable SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 2,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											--PRINT 'AIRCON II UPDATED'

										END
										IF(@total_running_mins > @curr_running_mins)
										BEGIN

											SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);
											
											SET @calculated_current_mins = @total_running_mins - @current_mins;
											
											IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
											BEGIN
												SET @balance_mins = @total_running_mins - @curr_running_mins;

												SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
												IF(@total_running_mins <= @added_current_mins)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

													UPDATE #@currentSiteTmpTable SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
												END
											END											
											ELSE 
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
												WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

												UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
												WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
											END
										END
									END


								END
								ELSE IF(@ref_aircon_id = 3)
								BEGIN
									IF(@Aircon_status = 0 )
									BEGIN
										Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,141,0,@elemnt_ctrl_type
										--SELECT @site_code  'DELTA AIRCON III ON' ;

										IF(@total_running_mins = @curr_running_mins)
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE IF (@total_running_mins >  @curr_running_mins  AND @curr_running_mins <> 0)
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										/*
										IF NOT exists (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										where site_id = @site_id and alarm_id = 648
										and alarm_status = 1)
										BEGIN
								
												INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
													(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
												VALUES 
													(@gateway_code, @gateway_id, @site_code, @site_name, 648,'AIRCON 3 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
												--SELECT @site_code ' Successfully Inserted Aircon II On Alarm Inserted. ' ;
 
										END	
										*/
										IF  Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1  and cabin_type = @cabin_type and currnt_ruuning_mode = 'Cyclic')
											Begin
												update [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1 and currnt_ruuning_mode = 'Cyclic' and cabin_type = @cabin_type;
											
											update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
											where aircon_status = 0 and ref_aircon_id = @delta_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type; 
											End

											


											IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1  and cabin_type = @cabin_type)
											Begin
											SELECT @aircon1_currentmode = [aircon_working_type] 
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id AND ref_aircon_id = @delta_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											print @aircon1_currentmode;
											print @m_rtd1;

											-- Aircon1 History inserting
										Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                         values(@delta_aircon_name,@aircon1_currentmode,@delta_aircon_id,@site_id,@site_name,1,'Delta',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										
											End
										
										IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = 3   and aircon_status = 1  and cabin_type = @cabin_type)
										Begin
											SELECT @aircon3_currentmode = [aircon_working_type] 
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id AND ref_aircon_id = 3 and elmnt_ctrl_type = @elemnt_ctrl_type;
											

											-- Aircon History inserting
										Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                         values('AIRCON 3',@aircon3_currentmode,3,@site_id,@site_name,1,'Delta',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										End

									END
									
									IF(@Aircon_status = 1 )
									BEGIN
									--SELECT 'Aircon II is Running'
										IF(@total_running_mins <= @curr_running_mins)
										BEGIN
											
											UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 2,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

											UPDATE #@currentSiteTmpTable SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 2,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
											--PRINT 'AIRCON III UPDATED'

										END
										IF(@total_running_mins > @curr_running_mins)
										BEGIN

											SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);
											
											SET @calculated_current_mins = @total_running_mins - @current_mins;
											
											IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
											BEGIN
												SET @balance_mins = @total_running_mins - @curr_running_mins;

												SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
												IF(@total_running_mins <= @added_current_mins)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

													UPDATE #@currentSiteTmpTable SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
												END
											END											
											ELSE 
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
												WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

												UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
												WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
											END
										END
									END


								END
								ELSE IF(@ref_aircon_id = 4)
								BEGIN
									IF(@Aircon_status = 0 )
									BEGIN
										Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,142,0,@elemnt_ctrl_type
										--SELECT @site_code  'DELTA AIRCON IV ON' ;

										IF(@total_running_mins = @curr_running_mins)
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE IF (@total_running_mins >  @curr_running_mins  AND @curr_running_mins <> 0)
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										/*
										IF NOT exists (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										where site_id = @site_id and alarm_id = 649
										and alarm_status = 1)
										BEGIN
								
												INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
													(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
												VALUES 
													(@gateway_code, @gateway_id, @site_code, @site_name, 649,'AIRCON 4 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
												--SELECT @site_code ' Successfully Inserted Aircon II On Alarm Inserted. ' ;
 
										END	
										*/
										IF  Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1 and cabin_type = @cabin_type  and currnt_ruuning_mode = 'Cyclic')
											Begin
												update [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1 and currnt_ruuning_mode = 'Cyclic' and cabin_type = @cabin_type;

											update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
											where aircon_status = 0 and ref_aircon_id = @delta_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type; 
											End

											


											IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1  and cabin_type = @cabin_type)
											Begin
											SELECT @aircon1_currentmode = [aircon_working_type] 
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id AND ref_aircon_id = @delta_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											print @aircon1_currentmode;
											print @m_rtd1;

											-- Aircon1 History inserting
										Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                         values(@delta_aircon_name,@aircon1_currentmode,@delta_aircon_id,@site_id,@site_name,1,'Delta',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										
											End

										IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = 4   and aircon_status = 1  and cabin_type = @cabin_type)
										Begin
											SELECT @aircon4_currentmode = [aircon_working_type] 
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id AND ref_aircon_id = 4 and elmnt_ctrl_type = @elemnt_ctrl_type;
											print @aircon4_currentmode;
											print @m_rtd1;

											-- Aircon History inserting
										Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                         values('AIRCON 4',@aircon4_currentmode,4,@site_id,@site_name,1,'Delta',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										End

									END
									
									IF(@Aircon_status = 1 )
									BEGIN
									--SELECT 'Aircon IV is Running'
										IF(@total_running_mins <= @curr_running_mins)
										BEGIN
											
											UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 2,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

											UPDATE #@currentSiteTmpTable SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 2,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
											--PRINT 'AIRCON II UPDATED'

										END
										IF(@total_running_mins > @curr_running_mins)
										BEGIN

											SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);
											
											SET @calculated_current_mins = @total_running_mins - @current_mins;
											
											IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
											BEGIN
												SET @balance_mins = @total_running_mins - @curr_running_mins;

												SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
												IF(@total_running_mins <= @added_current_mins)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

													UPDATE #@currentSiteTmpTable SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
												END
											END											
											ELSE 
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
												WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

												UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
												WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id
											END
										END
									END


								END
							END
						END

						IF (@Aircon_Running_Count >= 2)
						BEGIN
							PRINT 'SATISFY backup count';
							print @Aircon_Running_Count;
							SELECT *  INTO #@bkptmptblData FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND aircon_working_type = 'B' and elmnt_ctrl_type = @elemnt_ctrl_type;
							SELECT @bkp_aircon_id = ref_aircon_id,@bkp_aircon_ref_elmnt_ctrl_type_id = ref_site_elmt_ctrlr_type_id, @bkp_Aircon_status = Aircon_status,@bkp_aircon_off_temp = aircon_off_temp, @bkp_aircon_on_temp = aircon_on_temp
							FROM #@bkptmptblData;

							IF(@bkp_aircon_id = 1)
							BEGIN
							    SET @aircon_name = 'AIRCON 1';
								SET @airconrunning_currentmode = 'Backup';
								SET @bkp_aircon_alarm_id = 646;
								SET @bkp_aircon_name = 'AIRCON 1 ON/OFF'
								SET @bkp_mod_column_id = 139;
							END
							ELSE IF(@bkp_aircon_id = 2)
							BEGIN
							     SET @aircon_name = 'AIRCON 2';
								 SET @airconrunning_currentmode = 'Backup';
								SET @bkp_aircon_alarm_id = 647;
								SET @bkp_aircon_name = 'AIRCON 2 ON/OFF'
								SET @bkp_mod_column_id = 140;
							END
							ELSE IF(@bkp_aircon_id = 3)
							BEGIN
							    SET @aircon_name = 'AIRCON 3';
								SET @airconrunning_currentmode = 'Backup';
								SET @bkp_aircon_alarm_id = 648;
								SET @bkp_aircon_name = 'AIRCON 3 ON/OFF'
								SET @bkp_mod_column_id = 141;
							END
							ELSE IF(@bkp_aircon_id = 4)
							BEGIN
							    SET @aircon_name = 'AIRCON 4';
								SET @airconrunning_currentmode = 'Backup';
								SET @bkp_aircon_alarm_id = 649;
								SET @bkp_aircon_name = 'AIRCON 4 ON/OFF'
								SET @bkp_mod_column_id = 142;
							END

							
									
									SET @aircon_id = @bkp_aircon_id;

									INSERT INTO @ref_aircon_id_list (ref_aircon_id,aircon_name)
									SELECT ref_aircon_id,
									  CASE 
										WHEN ref_aircon_id = 1 THEN 'AIRCON 1'
									    WHEN ref_aircon_id = 2 THEN 'AIRCON 2'
										WHEN ref_aircon_id = 3 THEN 'AIRCON 3'
										WHEN ref_aircon_id = 4 THEN 'AIRCON 4'
									END as aircon_name
									FROM [ems_shared].[mas].[site_aircon_map_info]
									WHERE ref_site_id = @site_id
									AND ref_aircon_id != @aircon_id
									AND Aircon_status = 1
									AND is_deleted = 0 and elmnt_ctrl_type = @elemnt_ctrl_type;
							
							IF EXISTS (SELECT 'X' FROM #@bkptmptblData WHERE  @m_rtd1 BETWEEN @delta_on_temp  AND @bkp_aircon_off_temp AND  ref_site_id = @site_id)
							BEGIN
							PRINT 'SATISFY 1'
								IF (@bkp_Aircon_status = 1)
								BEGIN
									Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@bkp_aircon_ref_elmnt_ctrl_type_id,0,2,@bkp_mod_column_id,0,@elemnt_ctrl_type
									--SELECT @site_code  'AIRCON III OFF' ;

									UPDATE ems_shared.mas.site_aircon_map_info SET Aircon_status = 0 WHERE ref_site_id =  @site_id AND ref_aircon_id = @bkp_aircon_id  and elmnt_ctrl_type = @elemnt_ctrl_type;
									/*
									IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
											WHERE site_id = @site_id and alarm_id = @bkp_aircon_alarm_id
											and alarm_status = 1)
											BEGIN
												UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
												SET 
													alarm_status = 0,
													is_resolved = 1,												
													resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
													updated_on = GETDATE(),
													received_on_utc = @utcdatetime,
													received_time_resolved = @received_on
												WHERE 
													site_id = @site_id AND
													alarm_id = @bkp_aircon_alarm_id and resolved_on IS NULL;

												--SELECT @site_code ' Aircon I Alarm Updated. ';
											END
											*/

								        	IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = @bkp_aircon_id and aircon_status = 1 and cabin_type = @cabin_type )
											Begin
												UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = @bkp_aircon_id and  aircon_status = 1 and cabin_type = @cabin_type;
											
												update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
												where aircon_status = 0 and ref_aircon_id = @bkp_aircon_id and ref_site_id = @site_id  and cabin_type = @cabin_type and running_duration is null; 
											End

											IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = @bkp_aircon_id and cabin_type = @cabin_type and  running_duration is null)
												Begin
													update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
												   where aircon_status = 0 and ref_aircon_id = @bkp_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration = null;

										     End
										
										UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
										SET  aircon_status = 0,
											 end_datetime = GETDATE(),
											 received_on = GETDATE()
										WHERE ref_aircon_id IN (SELECT ref_aircon_id FROM @ref_aircon_id_list)
										AND aircon_status = 1 AND ref_site_id = @site_id  and cabin_type = @cabin_type;
										

									update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
									where aircon_status = 0 and ref_aircon_id IN (SELECT ref_aircon_id FROM @ref_aircon_id_list) and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null; 


								END
							END
							ELSE IF EXISTS (SELECT 'X' FROM #@bkptmptblData WHERE  @m_rtd1 >= @bkp_aircon_on_temp)
							BEGIN
								IF (@bkp_Aircon_status = 0)
								BEGIN
									Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@bkp_aircon_ref_elmnt_ctrl_type_id,1,2,@bkp_mod_column_id,0,@elemnt_ctrl_type
									--SELECT @site_code  'AIRCON III ON' ;

									UPDATE ems_shared.mas.site_aircon_map_info SET Aircon_status = 1 WHERE ref_site_id =  @site_id AND ref_aircon_id = @bkp_aircon_id  and elmnt_ctrl_type = @elemnt_ctrl_type;
									/*
									IF NOT EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
									where site_id = @site_id and alarm_id = @bkp_aircon_alarm_id
									and alarm_status = 1)
									BEGIN
								
										INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
											(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
										VALUES 
											(@gateway_code, @gateway_id, @site_code, @site_name, @bkp_aircon_alarm_id,@bkp_aircon_name, 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
										--SELECT @site_code ' Successfully Inserted Aircon I On Alarm Inserted. ' ;
 
									END
									*/
								  

									UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
									SET  aircon_status = 0,
										 end_datetime = GETDATE(),
										 received_on = GETDATE()
									WHERE ref_aircon_id IN (SELECT ref_aircon_id FROM @ref_aircon_id_list)
									AND aircon_status = 1 AND ref_site_id = @site_id 
									AND currnt_ruuning_mode = 'Delta' and cabin_type = @cabin_type;

									update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
									where aircon_status = 0 and ref_aircon_id IN (SELECT ref_aircon_id FROM @ref_aircon_id_list) and ref_site_id = @site_id  and cabin_type = @cabin_type and running_duration is null; 

									IF Not EXISTS (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
									   WHERE ref_site_id = @site_id
									   AND ref_aircon_id IN (SELECT ref_aircon_id FROM @ref_aircon_id_list)
									   AND aircon_status = 1 and cabin_type = @cabin_type)
										BEGIN
											
											SELECT  @aircon_currentmode = aircon_working_type
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id
											AND ref_aircon_id IN (SELECT ref_aircon_id FROM @ref_aircon_id_list) and elmnt_ctrl_type = @elemnt_ctrl_type;

											
											INSERT INTO [ems_shared].[mas].[site_aircon_map_history_info] 
											(aircon_name, aircon_type, ref_aircon_id, ref_site_id, site_name, aircon_status, currnt_ruuning_mode, aircon_temperature, start_datetime, end_datetime, running_duration, received_on, auto_manual_mode,cabin_type)
											SELECT 
												aircon_name,@aircon_currentmode,ref_aircon_id,@site_id,@site_name,1,'Backup',@m_rtd1,GETDATE(),NULL,	NULL,GETDATE(),'Auto',@cabin_type
											FROM @ref_aircon_id_list;
										END;	


											
									IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @bkp_aircon_id   and cabin_type = @cabin_type and aircon_status = 1)
										Begin
								
												SELECT @aircon_currentmode = [aircon_working_type] 
												FROM [ems_shared].[mas].[site_aircon_map_info]
												WHERE ref_site_id = @site_id AND ref_aircon_id = @bkp_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												
														
											-- Aircon History inserting
											--Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
											--(aircon_name,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on)
           --                                     values(@bkp_aircon_name,@bkp_aircon_id,@site_id,@site_name,1,@aircon1_currentmode,@m_rtd1,GetDate(),null,null,GetDate());

											Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
											(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
											 values(@aircon_name,@aircon_currentmode,@bkp_aircon_id,@site_id,@site_name,1,@airconrunning_currentmode,@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										End
								END								
							END
							
							DROP TABLE #@bkptmptblData;
						END
					END
					
					
					-------------------------------  ON TEMPERATURE CYCLIC SCENARIO  -----------------------------


					IF EXISTS (SELECT 'X' FROM #@currentSiteTmpTable
					WHERE @m_rtd1 BETWEEN @Aircon_on_temp AND @delta_on_temp AND @m_rtd1 <> @delta_on_temp)
					BEGIN
						PRINT  'AIRCON ON TEMP'

						--IF (@Aircon_Running_Count = 0)
						--BEGIN
						--	IF EXISTS (SELECT 'X' FROM #@currentSiteTmpTable WHERE  Aircon_Cyclic_status = 1 AND Aircon_status = 0 
						--	AND curr_running_mins = (SELECT MAX(curr_running_mins) FROM #@currentSiteTmpTable )  )
						--	BEGIN 
						--		SELECT @Incomplete_aircon_id = ref_aircon_id FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND Aircon_Cyclic_status = 1 AND 
						--		curr_running_mins = (SELECT MAX(curr_running_mins) FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND Aircon_Cyclic_status = 1) 

						--		IF(@Incomplete_aircon_id = 1)
						--		BEGIN
						--			SET @mod_column_id = 25;
						--			SET @Incomplete_aircon_alarm_id = 290;
						--			SET @Incomplete_aircon_name = 'AIRCON I ON/OFF';
						--		END
						--		ELSE IF (@Incomplete_aircon_id = 2)
						--		BEGIN
						--			SET @mod_column_id =  26;
						--			SET @Incomplete_aircon_alarm_id = 291;
						--			SET @Incomplete_aircon_name = 'AIRCON II ON/OFF';
						--		END
						--		ELSE IF (@Incomplete_aircon_id = 3)
						--		BEGIN
						--			SET @mod_column_id =  27;
						--			SET @Incomplete_aircon_alarm_id = 292;
						--			SET @Incomplete_aircon_name = 'AIRCON III ON/OFF';
						--		END

						--		SELECT @total_running_mins1 = total_running_mins, @curr_running_mins1 = curr_running_mins FROM #@currentSiteTmpTable WHERE ref_aircon_id = @Incomplete_aircon_id
										

						--		Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@Incomplete_aircon_id,1,2,@mod_column_id,0
								
						--		PRINT @Incomplete_aircon_name
						--		PRINT @mod_column_id
						--		PRINT @Incomplete_aircon_alarm_id
						--		SELECT @Incomplete_aircon_id 'AIRCON ON'

						--		IF(@total_running_mins1 = @curr_running_mins1)
						--		BEGIN
						--			UPDATE ems_shared.mas.site_aircon_map_info 
						--			SET Aircon_start_on = GETDATE(),
						--				Aircon_status = 1,
						--				Aircon_Cyclic_status = 0,
						--				curr_running_mins = 0
						--			WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id
						--			UPDATE #@currentSiteTmpTable
						--			SET Aircon_start_on = GETDATE(),
						--				Aircon_status = 1,
						--				Aircon_Cyclic_status = 0,
						--				curr_running_mins = 0
						--			WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id
						--			SET @Aircon_start_on = GETDATE();
						--		END
						--		ELSE IF (@total_running_mins1 >  @curr_running_mins1 AND @curr_running_mins1 <> 0)
						--		BEGIN
						--			UPDATE ems_shared.mas.site_aircon_map_info 
						--			SET Aircon_start_on = GETDATE(),
						--				Aircon_status = 1,
						--				Aircon_Cyclic_status = 1
						--			WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id
						--			UPDATE #@currentSiteTmpTable 
						--			SET Aircon_start_on = GETDATE(),
						--				Aircon_status = 1,
						--				Aircon_Cyclic_status = 1
						--			WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id
						--			SET @Aircon_start_on = GETDATE();
						--		END
						--		ELSE
						--		BEGIN
						--			UPDATE ems_shared.mas.site_aircon_map_info 
						--			SET Aircon_start_on = GETDATE(),
						--				Aircon_status = 1,
						--				Aircon_Cyclic_status =0,
						--				curr_running_mins = 0
						--			WHERE ref_aircon_id = @IB_aircon_id AND ref_site_id = @site_id
						--			UPDATE #@currentSiteTmpTable 
						--			SET Aircon_start_on = GETDATE(),
						--				Aircon_status = 1,
						--				Aircon_Cyclic_status =0,
						--				curr_running_mins = 0
						--			WHERE ref_aircon_id = @IB_aircon_id AND site_id = @site_id
						--			SET @Aircon_start_on = GETDATE();
						--		END
										
										
						--		IF NOT EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
						--		where site_id = @site_id and alarm_id = @Incomplete_aircon_alarm_id
						--		and alarm_status = 1)
						--		BEGIN
								
						--				INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
						--					(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on )
						--				VALUES 
						--					(@gateway_code, @gateway_id, @site_code, @site_name, @Incomplete_aircon_alarm_id, @Incomplete_aircon_name, 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE());
 
						--				--SELECT @site_code ' Successfully Inserted Aircon I On Alarm Inserted. ' ;
 
						--		END	
						--	END
						--END
						--ELSE
						
						IF (@no_of_Cyclic_Aircon = 1)
						BEGIN
								IF EXISTS (SELECT 'X' FROM #@currentSiteTmpTable WHERE Aircon_status = 0 AND ref_aircon_id = @ref_aircon_id)
							BEGIN
							
								IF(@ref_aircon_id = 1)
								BEGIN
									IF(@Aircon_status = 0 )
									BEGIN
									
										Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,139,0,@elemnt_ctrl_type
										--SELECT @site_code  'DELTA AIRCON I ON' ;
										
										IF(@total_running_mins = @curr_running_mins)
										BEGIN
										
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											--select * from ems_shared.mas.site_aircon_map_info where ref_site_id = @site_id
											UPDATE #@currentSiteTmpTable
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE IF (@total_running_mins >  @curr_running_mins AND @curr_running_mins <> 0)
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										
										/*
										IF NOT EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										where site_id = @site_id and alarm_id = 290
										and alarm_status = 1)
										BEGIN
								
											INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
												(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
											VALUES 
												(@gateway_code, @gateway_id, @site_code, @site_name, 290,'AIRCON 1 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
											--SELECT @site_code ' Successfully Inserted Aircon I On Alarm Inserted. ' ;
 
										END		*/

										
										IF  Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1  and cabin_type = @cabin_type and currnt_ruuning_mode = 'Cyclic')
											Begin
												update [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1 and currnt_ruuning_mode = 'Cyclic' and cabin_type = @cabin_type;

											update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
											where aircon_status = 0 and ref_aircon_id = @delta_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type; 
											End

											


											IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
												where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1  and cabin_type = @cabin_type)
											Begin
													SELECT @aircon1_currentmode = [aircon_working_type] 
													FROM [ems_shared].[mas].[site_aircon_map_info]
													WHERE ref_site_id = @site_id AND ref_aircon_id = @delta_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											

													-- Aircon1 History inserting
												Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
												(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
													values(@delta_aircon_name,@aircon1_currentmode,@delta_aircon_id,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										
											End


										IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 1   and aircon_status = 1 and cabin_type = @cabin_type )
											Begin
													SELECT @aircon1_currentmode = [aircon_working_type] 
													FROM [ems_shared].[mas].[site_aircon_map_info]
													WHERE ref_site_id = @site_id AND ref_aircon_id = 1 and elmnt_ctrl_type = @elemnt_ctrl_type;
													print @aircon1_currentmode;
													print @m_rtd1;

													-- Aircon1 History inserting
												Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
												(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
													values('AIRCON 1',@aircon1_currentmode,1,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										
											End

											

									END

									IF(@Aircon_status = 1)
									BEGIN
									
										IF(@total_running_mins = @curr_running_mins)
										BEGIN										
											UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 0, calculated_running_mins = 0,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id	 and elmnt_ctrl_type = @elemnt_ctrl_type;
											
											UPDATE #@currentSiteTmpTable SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 0, calculated_running_mins = 0,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id	
											--PRINT 'AIRCON I UPDATED'
											PRINT 'DELTA Aircon I is Running UPDATED'
											
										END
										IF(@total_running_mins > @curr_running_mins)
										BEGIN

											SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);

											SET @calculated_current_mins = @total_running_mins - @current_mins;
											
											IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
											BEGIN
											--print @calculated_current_mins;
											--print @added_current_mins;

												SET @balance_mins = @total_running_mins - @curr_running_mins;

												SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
												IF(@total_running_mins <= @added_current_mins)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

													UPDATE #@currentSiteTmpTable SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
												END																						
																								
											END											
											ELSE 
											BEGIN

												UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
												WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

												UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
												WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
																							   												 
											END
										END
									END
								END
								ELSE IF(@ref_aircon_id = 2)
								BEGIN
									IF(@Aircon_status = 0 )
									BEGIN
										Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,140,0,@elemnt_ctrl_type
										--SELECT @site_code  'DELTA AIRCON II ON' ;

										IF(@total_running_mins = @curr_running_mins)
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE IF (@total_running_mins >  @curr_running_mins  AND @curr_running_mins <> 0)
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										/*
										IF NOT exists (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										where site_id = @site_id and alarm_id = 291
										and alarm_status = 1)
										BEGIN
								
												INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
													(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
												VALUES 
													(@gateway_code, @gateway_id, @site_code, @site_name, 291,'AIRCON 2 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
												--SELECT @site_code ' Successfully Inserted Aircon II On Alarm Inserted. ' ;
 
										END	
										*/
										IF  Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1  and cabin_type = @cabin_type and currnt_ruuning_mode = 'Cyclic')
											Begin
												update [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1 and currnt_ruuning_mode = 'Cyclic' and cabin_type = @cabin_type

											update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
											where aircon_status = 0 and ref_aircon_id = @delta_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type; 
											End

											


											IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1  and cabin_type = @cabin_type)
											Begin
											SELECT @aircon1_currentmode = [aircon_working_type] 
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id AND ref_aircon_id = @delta_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											print @aircon1_currentmode;
											print @m_rtd1;

											-- Aircon1 History inserting
										Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                         values(@delta_aircon_name,@aircon1_currentmode,@delta_aircon_id,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										
											End

										IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = 2   and aircon_status = 1 and cabin_type = @cabin_type )
										Begin
											SELECT @aircon2_currentmode = [aircon_working_type] 
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id AND ref_aircon_id = 2 and elmnt_ctrl_type = @elemnt_ctrl_type;
											print @aircon2_currentmode;
											print @m_rtd1;

											-- Aircon History inserting
										Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                         values('AIRCON 2',@aircon2_currentmode,2,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										End

									END
									
									IF(@Aircon_status = 1 )
									BEGIN
									--SELECT 'Aircon II is Running'
										IF(@total_running_mins <= @curr_running_mins)
										BEGIN
											
											UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 2,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type

											UPDATE #@currentSiteTmpTable SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 2,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											--PRINT 'AIRCON II UPDATED'

										END
										IF(@total_running_mins > @curr_running_mins)
										BEGIN

											SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);
											
											SET @calculated_current_mins = @total_running_mins - @current_mins;
											
											IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
											BEGIN
												SET @balance_mins = @total_running_mins - @curr_running_mins;

												SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
												IF(@total_running_mins <= @added_current_mins)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

													UPDATE #@currentSiteTmpTable SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
												END
											END											
											ELSE 
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
												WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

												UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
												WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
											END
										END
									END


								END
								ELSE IF(@ref_aircon_id = 3)
								BEGIN
									IF(@Aircon_status = 0 )
									BEGIN
										Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,141,0,@elemnt_ctrl_type
										--SELECT @site_code  'DELTA AIRCON III ON' ;

										IF(@total_running_mins = @curr_running_mins)
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE IF (@total_running_mins >  @curr_running_mins  AND @curr_running_mins <> 0)
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										/*
										IF NOT exists (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										where site_id = @site_id and alarm_id = 292
										and alarm_status = 1)
										BEGIN
								
												INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
													(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
												VALUES 
													(@gateway_code, @gateway_id, @site_code, @site_name, 292,'AIRCON 3 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
												--SELECT @site_code ' Successfully Inserted Aircon II On Alarm Inserted. ' ;
 
										END	
										*/
										IF  Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1  and cabin_type = @cabin_type and currnt_ruuning_mode = 'Cyclic')
											Begin
												update [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1 and currnt_ruuning_mode = 'Cyclic' and cabin_type = @cabin_type;
											
											update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
											where aircon_status = 0 and ref_aircon_id = @delta_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type; 
											End

											


											IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1  and cabin_type = @cabin_type)
											Begin
											SELECT @aircon1_currentmode = [aircon_working_type] 
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id AND ref_aircon_id = @delta_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											print @aircon1_currentmode;
											print @m_rtd1;

											-- Aircon1 History inserting
										Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                         values(@delta_aircon_name,@aircon1_currentmode,@delta_aircon_id,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										
											End
										
										IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = 3   and aircon_status = 1  and cabin_type = @cabin_type)
										Begin
											SELECT @aircon3_currentmode = [aircon_working_type] 
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id AND ref_aircon_id = 3 and elmnt_ctrl_type = @elemnt_ctrl_type;
											

											-- Aircon History inserting
										Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                         values('AIRCON 3',@aircon3_currentmode,3,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										End

									END
									
									IF(@Aircon_status = 1 )
									BEGIN
									--SELECT 'Aircon II is Running'
										IF(@total_running_mins <= @curr_running_mins)
										BEGIN
											
											UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 2,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

											UPDATE #@currentSiteTmpTable SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 2,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
											--PRINT 'AIRCON III UPDATED'

										END
										IF(@total_running_mins > @curr_running_mins)
										BEGIN

											SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);
											
											SET @calculated_current_mins = @total_running_mins - @current_mins;
											
											IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
											BEGIN
												SET @balance_mins = @total_running_mins - @curr_running_mins;

												SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
												IF(@total_running_mins <= @added_current_mins)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

													UPDATE #@currentSiteTmpTable SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
												END
											END											
											ELSE 
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
												WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

												UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
												WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
											END
										END
									END


								END
								ELSE IF(@ref_aircon_id = 4)
								BEGIN
									IF(@Aircon_status = 0 )
									BEGIN
										Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,142,0,@elemnt_ctrl_type
										--SELECT @site_code  'DELTA AIRCON IV ON' ;

										IF(@total_running_mins = @curr_running_mins)
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE IF (@total_running_mins >  @curr_running_mins  AND @curr_running_mins <> 0)
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status = 1,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										ELSE
										BEGIN
											UPDATE ems_shared.mas.site_aircon_map_info 
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											UPDATE #@currentSiteTmpTable
											SET Aircon_start_on = GETDATE(),
												Aircon_status = 1,
												Aircon_Cyclic_status =0,
												curr_running_mins = 0,
												calculated_running_mins = 0 
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
											SET @Aircon_start_on = GETDATE();
										END
										/*
										IF NOT exists (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
										where site_id = @site_id and alarm_id = 638
										and alarm_status = 1)
										BEGIN
								
												INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
													(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
												VALUES 
													(@gateway_code, @gateway_id, @site_code, @site_name, 638,'AIRCON 4 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
												--SELECT @site_code ' Successfully Inserted Aircon II On Alarm Inserted. ' ;
 
										END	*/

										IF  Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1 and cabin_type = @cabin_type  and currnt_ruuning_mode = 'Cyclic')
											Begin
												update [ems_shared].[mas].[site_aircon_map_history_info]
												set
												aircon_status = 0,
												end_datetime = GetDate(),
												received_on = GetDate()
												where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1 and currnt_ruuning_mode = 'Cyclic' and cabin_type = @cabin_type;

											update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
											where aircon_status = 0 and ref_aircon_id = @delta_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type; 
											End

											


											IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = @delta_aircon_id   and aircon_status = 1  and cabin_type = @cabin_type)
											Begin
											SELECT @aircon1_currentmode = [aircon_working_type] 
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id AND ref_aircon_id = @delta_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
											print @aircon1_currentmode;
											print @m_rtd1;

											-- Aircon1 History inserting
										Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                         values(@delta_aircon_name,@aircon1_currentmode,@delta_aircon_id,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										
											End

										IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where ref_site_id = @site_id and ref_aircon_id = 4   and aircon_status = 1  and cabin_type = @cabin_type)
										Begin
											SELECT @aircon4_currentmode = [aircon_working_type] 
											FROM [ems_shared].[mas].[site_aircon_map_info]
											WHERE ref_site_id = @site_id AND ref_aircon_id = 4 and elmnt_ctrl_type = @elemnt_ctrl_type;
											print @aircon4_currentmode;
											print @m_rtd1;

											-- Aircon History inserting
										Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
										(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                         values('AIRCON 4',@aircon4_currentmode,4,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
										End

									END
									
									IF(@Aircon_status = 1 )
									BEGIN
									--SELECT 'Aircon IV is Running'
										IF(@total_running_mins <= @curr_running_mins)
										BEGIN
											
											UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 2,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

											UPDATE #@currentSiteTmpTable SET curr_running_mins = 0, Aircon_status = 1, Aircon_Cyclic_status = 2,
											Aircon_start_on = GETDATE()
											WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
											--PRINT 'AIRCON II UPDATED'

										END
										IF(@total_running_mins > @curr_running_mins)
										BEGIN

											SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);
											
											SET @calculated_current_mins = @total_running_mins - @current_mins;
											
											IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
											BEGIN
												SET @balance_mins = @total_running_mins - @curr_running_mins;

												SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
												IF(@total_running_mins <= @added_current_mins)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

													UPDATE #@currentSiteTmpTable SET curr_running_mins = 0,Aircon_Cyclic_status = 0 ,Aircon_start_on = GETDATE()
													WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
												END
											END											
											ELSE 
											BEGIN
												UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
												WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

												UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
												WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id
											END
										END
									END


								END
							END				
						END
						ELSE
						BEGIN
							IF(@ref_aircon_id = 1)
							BEGIN
								--SET @mod_column_id = 25;
								IF NOT EXISTS(SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id  = @site_id AND Aircon_status = 1  AND ref_aircon_id <> @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
								BEGIN
									IF NOT EXISTS (SELECT 'X' FROM #@currentSiteTmpTable WHERE ref_aircon_id <> @ref_aircon_id AND Aircon_Cyclic_status = 1 AND 
									Aircon_status = 0 AND curr_running_mins = (SELECT MAX(curr_running_mins) FROM #@currentSiteTmpTable WHERE Aircon_Cyclic_status = 1 AND Aircon_status = 0) )
									BEGIN
										IF EXISTS(SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id  = @site_id AND Aircon_status = 0 
										AND  Aircon_Cyclic_status = 1  AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
										BEGIN
											IF(@Aircon_status = 0 )
											BEGIN
												Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,139,0,@elemnt_ctrl_type
												--SELECT @site_code  'INCOMPLETE AIRCON I ON' ;
										
												IF(@total_running_mins = @curr_running_mins)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
													UPDATE #@currentSiteTmpTable
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
													SET @Aircon_start_on = GETDATE();
												END
												ELSE IF (@total_running_mins >  @curr_running_mins AND @curr_running_mins <> 0)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 1,
														calculated_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
													UPDATE #@currentSiteTmpTable 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 1,
														calculated_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
													SET @Aircon_start_on = GETDATE();
												END
												ELSE
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status =0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
													UPDATE #@currentSiteTmpTable 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status =0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
													SET @Aircon_start_on = GETDATE();
												END
										       
										   /*
												IF NOT EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
												where site_id = @site_id and alarm_id = 646
												and alarm_status = 1)
												BEGIN
								                   print @site_name
														INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
															(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on, cabin_type )
														VALUES 
															(@gateway_code, @gateway_id, @site_code, @site_name, 646,'AIRCON 1 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
														--SELECT @site_code ' Successfully Inserted Aircon I On Alarm Inserted. ' ;
														
													END	
													*/
													print @site_id
													IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
													where ref_site_id = @site_id and ref_aircon_id = 1   and aircon_status = 1 and cabin_type = @cabin_type )
													Begin
														
															SELECT @aircon1_currentmode = [aircon_working_type] 
															FROM [ems_shared].[mas].[site_aircon_map_info]
															WHERE ref_site_id = @site_id AND ref_aircon_id = 1 and elmnt_ctrl_type = @elemnt_ctrl_type;
															print @aircon1_currentmode;
															print @m_rtd1;
														
														-- Aircon1 History inserting
														Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
														(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                                          values('AIRCON 1',@aircon1_currentmode,1,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
													End

											END

											IF(@Aircon_status = 1)
											BEGIN
											--SELECT 'Aircon I is Running'
												IF(@total_running_mins = @curr_running_mins)
												BEGIN
													Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,139,0,@elemnt_ctrl_type
													--SELECT @site_code  'INCOMPLETE AIRCON I OFF' ;
											
													UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
													Aircon_start_on = null
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id	 and elmnt_ctrl_type = @elemnt_ctrl_type;
											
													UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
													Aircon_start_on = null
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;		
													--PRINT 'AIRCON I UPDATED'
											/*
													IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
													WHERE site_id = @site_id and alarm_id = 646
													and alarm_status = 1)
													BEGIN
														UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
														SET 
															alarm_status = 0,
															is_resolved = 1,												
															resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
															updated_on = GETDATE(),
															received_on_utc = @utcdatetime,
															received_time_resolved = @received_on
														WHERE 
															site_id = @site_id AND
															alarm_id = 646 and resolved_on IS NULL;

														--SELECT @site_code ' Aircon I Alarm Updated. ';
													END
													*/
													

												END
												IF(@total_running_mins > @curr_running_mins)
												BEGIN

													SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);

													SET @calculated_current_mins = @total_running_mins - @current_mins;
											         
													IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
													BEGIN
													--print @calculated_current_mins;
													--print @added_current_mins;

														SET @balance_mins = @total_running_mins - @curr_running_mins;

														SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
														IF(@total_running_mins <= @added_current_mins)
														BEGIN
															UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins
															WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

															UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins
															WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
														END
																							
												
												
													END											
													ELSE 
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
														WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												
														UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
														WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;																					   												 
													END
													IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
													where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type)
													Begin
													   UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
													   set
													    aircon_status = 0,
													    end_datetime = GetDate(),
														received_on = GetDate()
														where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and  aircon_status = 1 and cabin_type = @cabin_type;
													
													
													End
												IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											   where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and cabin_type = @cabin_type and  running_duration is null)
												Begin
													update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
												   where aircon_status = 0 and ref_aircon_id = @ref_aircon_id and ref_site_id = @site_id  and cabin_type = @cabin_type and running_duration is null;

										      End
												END
											END
										END
										ELSE IF NOT EXISTS(SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id  = @site_id AND Aircon_status = 1  AND ref_aircon_id <> @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
										BEGIN
											IF EXISTS (SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id  = @site_id AND (Aircon_Cyclic_status = 1 OR Aircon_Cyclic_status = 0) AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
											BEGIN
												IF(@Aircon_status = 0 )
												BEGIN
													Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,139,0,@elemnt_ctrl_type
													--SELECT @site_code  'NORMAL AIRCON I ON' ;
										
													IF(@total_running_mins = @curr_running_mins)
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 0,
															curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id
														UPDATE #@currentSiteTmpTable
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 0,
															curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id
														SET @Aircon_start_on = GETDATE();
													END
													ELSE IF (@total_running_mins >  @curr_running_mins AND @curr_running_mins <> 0)
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 1,
															calculated_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
														UPDATE #@currentSiteTmpTable 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 1,
															calculated_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
														SET @Aircon_start_on = GETDATE();
													END
													ELSE
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status =0,
														curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
														UPDATE #@currentSiteTmpTable 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status =0,
														curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
														SET @Aircon_start_on = GETDATE();
													END
										
										      /*
													IF NOT EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
													where site_id = @site_id and alarm_id = 646
													and alarm_status = 1)
													BEGIN
								
														   INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
																(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
															VALUES 
																(@gateway_code, @gateway_id, @site_code, @site_name, 646,'AIRCON 1 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
															--SELECT @site_code ' Successfully Inserted Aircon I On Alarm Inserted. ' ;
 
													 END
													 */
													 IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
													where ref_site_id = @site_id and ref_aircon_id = 1   and aircon_status = 1 and cabin_type = @cabin_type)
													Begin
										
															SELECT @aircon1_currentmode = [aircon_working_type] 
															FROM [ems_shared].[mas].[site_aircon_map_info]
															WHERE ref_site_id = @site_id AND ref_aircon_id = 1 and elmnt_ctrl_type = @elemnt_ctrl_type;
															print @aircon1_currentmode;
															print @m_rtd1;
														
														-- Aircon1 History inserting
														Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
														(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                                          values('AIRCON 1',@aircon1_currentmode,1,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
													End

												END

												IF(@Aircon_status = 1)
												BEGIN
												--SELECT 'Aircon I is Running'
													IF(@total_running_mins = @curr_running_mins)
													BEGIN																							    
														 Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,139,0,@elemnt_ctrl_type
												
														--SELECT @site_code  'NORMAL AIRCON I OFF' ;
											
														UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
														Aircon_start_on = null
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id	 and elmnt_ctrl_type = @elemnt_ctrl_type;	
												
														UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
														Aircon_start_on = null
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;	
														--PRINT 'AIRCON I UPDATED'
											/*
														IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
														WHERE site_id = @site_id and alarm_id = 646
														and alarm_status = 1)
														BEGIN
															UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
															SET 
																alarm_status = 0,
																is_resolved = 1,												
																resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
																updated_on = GETDATE(),
																received_on_utc = @utcdatetime,
																received_time_resolved = @received_on
															WHERE 
																site_id = @site_id AND
																alarm_id = 646 and resolved_on IS NULL;

															--SELECT @site_code ' Aircon I Alarm Updated. ';
														END
														*/

														IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
													where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type)
													Begin
													   UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
													   set
													    aircon_status = 0,
													    end_datetime = GetDate(),
														received_on = GetDate()
														where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type;
													
													End
												IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											     where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and cabin_type = @cabin_type and  running_duration is null)
												Begin
												   update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
												   where aircon_status = 0 and ref_aircon_id = @ref_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										       End

													END
													IF(@total_running_mins > @curr_running_mins)
													BEGIN

														SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);

														SET @calculated_current_mins = @total_running_mins - @current_mins;
											
														IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
														BEGIN
														--print @calculated_current_mins;
														--print @added_current_mins;

															SET @balance_mins = @total_running_mins - @curr_running_mins;

															SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
															IF(@total_running_mins <= @added_current_mins)
															BEGIN
																UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins
																WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

																UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins
																WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
															END
																							
												
												
														END											
														ELSE 
														BEGIN
															UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
															WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
																							   					
															UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
															WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;																											
														END
													END
												END
											END
								
										END
									END	
								END
							END
							ELSE IF(@ref_aircon_id = 2)
							BEGIN
								--SET @mod_column_id = 26;
								IF NOT EXISTS(SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id  = @site_id AND Aircon_status = 1  AND ref_aircon_id <> @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
								BEGIN
									IF NOT EXISTS (SELECT 'X' FROM #@currentSiteTmpTable WHERE  ref_aircon_id <> @ref_aircon_id  AND Aircon_Cyclic_status = 1 AND 
									Aircon_status = 0 AND curr_running_mins = (SELECT MAX(curr_running_mins) FROM #@currentSiteTmpTable WHERE Aircon_Cyclic_status = 1 AND Aircon_status = 0) )
									BEGIN
										IF EXISTS(SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND Aircon_status = 0 
										AND  Aircon_Cyclic_status = 1  AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
										BEGIN
										--print 'aircon II on'
											IF(@Aircon_status = 0 )
											BEGIN
												Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,140,0,@elemnt_ctrl_type
												--SELECT @site_code  'INCOMPLETE AIRCON II ON' ;

												IF(@total_running_mins = @curr_running_mins)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
													UPDATE #@currentSiteTmpTable 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
													SET @Aircon_start_on = GETDATE();
												END
												ELSE IF (@total_running_mins >  @curr_running_mins  AND @curr_running_mins <> 0)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 1,
														calculated_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
													UPDATE #@currentSiteTmpTable
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 1,
														calculated_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
													SET @Aircon_start_on = GETDATE();
												END
												ELSE
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
													UPDATE #@currentSiteTmpTable
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status =0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
													SET @Aircon_start_on = GETDATE();
												END
												/*
												IF NOT exists (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
												where site_id = @site_id and alarm_id = 647
												and alarm_status = 1)
												BEGIN
								
														INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
															(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
														VALUES 
															(@gateway_code, @gateway_id, @site_code, @site_name, 647,'AIRCON 2 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
														--SELECT @site_code ' Successfully Inserted Aircon II On Alarm Inserted. ' ;
 
													END		
													*/
											IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											where ref_site_id = @site_id and ref_aircon_id = 2   and aircon_status = 1  and cabin_type = @cabin_type)
											Begin
												SELECT @aircon2_currentmode = [aircon_working_type] 
												FROM [ems_shared].[mas].[site_aircon_map_info]
												WHERE ref_site_id = @site_id AND ref_aircon_id = 2 and elmnt_ctrl_type = @elemnt_ctrl_type;
												
												-- Aircon History inserting
												Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
												(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
												values('AIRCON 2',@aircon2_currentmode,2,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
											End

											END

											IF(@Aircon_status = 1)
											BEGIN
											--SELECT 'Aircon II is Running'
												IF(@total_running_mins <= @curr_running_mins)
												BEGIN
													Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,140,0,@elemnt_ctrl_type
													--SELECT @site_code  'INCOMPLETE AIRCON II OFF' ;

													UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
													Aircon_start_on = null
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

													UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
													Aircon_start_on = null
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
													--PRINT 'AIRCON II UPDATED'
													/*
													IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
													WHERE site_id = @site_id and alarm_id = 647
													and alarm_status = 1)
													BEGIN
														UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
														SET 
															alarm_status = 0,
															is_resolved = 1,												
															resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
															updated_on = GETDATE(),
															received_on_utc = @utcdatetime,
															received_time_resolved = @received_on
														WHERE 
															site_id = @site_id AND
															alarm_id = 647 and resolved_on IS NULL;

														--SELECT @site_code ' Aircon II Alarm Updated. ';
													END
													*/
												END
												IF(@total_running_mins > @curr_running_mins)
												BEGIN

													SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);
											
													SET @calculated_current_mins = @total_running_mins - @current_mins;
											
													IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
													BEGIN
														SET @balance_mins = @total_running_mins - @curr_running_mins;

														SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
														IF(@total_running_mins <= @added_current_mins)
														BEGIN
															UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins
															WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

															UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins
															WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
														END
													END											
													ELSE 
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
														WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												
														UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
														WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
													END
												END
											END
										END
										ELSE IF NOT EXISTS(SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND Aircon_status = 1  AND ref_aircon_id <> @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
										BEGIN
											IF EXISTS (SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id  = @site_id AND (Aircon_Cyclic_status = 1 OR Aircon_Cyclic_status = 0) AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
											BEGIN
												IF(@Aircon_status = 0 )
												BEGIN
													Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,140,0,@elemnt_ctrl_type
													--SELECT @site_code  'NORMAL AIRCON II ON' ;

													IF(@total_running_mins = @curr_running_mins)
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 0,
															curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
														UPDATE #@currentSiteTmpTable 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 0,
															curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
														SET @Aircon_start_on = GETDATE();
													END
													ELSE IF (@total_running_mins >  @curr_running_mins  AND @curr_running_mins <> 0)
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 1,
															calculated_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
														UPDATE #@currentSiteTmpTable
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 1,
															calculated_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
														SET @Aircon_start_on = GETDATE();
													END
													ELSE
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status =0,
															curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type
														UPDATE #@currentSiteTmpTable
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status =0,
															curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
														SET @Aircon_start_on = GETDATE();
													END
													/*
													IF NOT exists (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
													where site_id = @site_id and alarm_id = 647
													and alarm_status = 1)
													BEGIN
								
														   INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
																(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
															VALUES 
																(@gateway_code, @gateway_id, @site_code, @site_name, 647,'AIRCON 2 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
															--SELECT @site_code ' Successfully Inserted Aircon II On Alarm Inserted. ' ;
 
													 END	
													 */

												 IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											     where ref_site_id = @site_id and ref_aircon_id = 2   and aircon_status = 1 and cabin_type = @cabin_type)
												Begin
													SELECT @aircon2_currentmode = [aircon_working_type] 
													FROM [ems_shared].[mas].[site_aircon_map_info]
													WHERE ref_site_id = @site_id AND ref_aircon_id = 2 and elmnt_ctrl_type = @elemnt_ctrl_type;
													

													-- Aircon History inserting
													Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
												(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
												values('AIRCON 2',@aircon2_currentmode,2,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
												End

												END

												IF(@Aircon_status = 1)
												BEGIN
												--SELECT 'Aircon II is Running'
													IF(@total_running_mins <= @curr_running_mins)
													BEGIN
														Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,140,0,@elemnt_ctrl_type
														--SELECT @site_code  'NORMAL AIRCON II OFF' ;

														UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
														Aircon_start_on = null
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

														UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
														Aircon_start_on = null
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
														--PRINT 'AIRCON II UPDATED'
														/*
														IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
														WHERE site_id = @site_id and alarm_id = 647
														and alarm_status = 1)
														BEGIN
															UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
															SET 
																alarm_status = 0,
																is_resolved = 1,												
																resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
																updated_on = GETDATE(),
																received_on_utc = @utcdatetime,
																received_time_resolved = @received_on
															WHERE 
																site_id = @site_id AND
																alarm_id = 647 and resolved_on IS NULL;

															--SELECT @site_code ' Aircon II Alarm Updated. ';
														END
														*/
														IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
															where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type)
															Begin
															   UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
															   set
																aircon_status = 0,
																end_datetime = GetDate(),
																received_on = GetDate()
																where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type;
															
															End
														IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
													    where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and cabin_type = @cabin_type and  running_duration is null)
														Begin
															update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
														   where aircon_status = 0 and ref_aircon_id = @ref_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										                End
													END
													IF(@total_running_mins > @curr_running_mins)
													BEGIN

														SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);
											
														SET @calculated_current_mins = @total_running_mins - @current_mins;
											
														IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
														BEGIN
															SET @balance_mins = @total_running_mins - @curr_running_mins;

															SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
															IF(@total_running_mins <= @added_current_mins)
															BEGIN
																UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins
																WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

																UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins
																WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
															END
														END											
														ELSE 
														BEGIN
															UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
															WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

															UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
															WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
														END
													END
												END
											END
								
										END
									END
								END
							END
							ELSE IF(@ref_aircon_id = 3)
							BEGIN
							
								IF NOT EXISTS(SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id  = @site_id AND Aircon_status = 1  AND ref_aircon_id <> @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
								BEGIN
									IF NOT EXISTS (SELECT 'X' FROM #@currentSiteTmpTable WHERE ref_aircon_id <> @ref_aircon_id  AND Aircon_Cyclic_status = 1 AND 
									Aircon_status = 0 AND curr_running_mins = (SELECT MAX(curr_running_mins) FROM #@currentSiteTmpTable WHERE  Aircon_Cyclic_status = 1 AND Aircon_status = 0) )
									BEGIN
										IF EXISTS(SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND Aircon_status = 0 
										AND  Aircon_Cyclic_status = 1  AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
										BEGIN
										print 'Aircon III on'
											IF(@Aircon_status = 0 )
											BEGIN
												Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,141,0,@elemnt_ctrl_type
												--SELECT @site_code  'INCOMPLETE AIRCON III ON' ;

												IF(@total_running_mins = @curr_running_mins)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
													UPDATE #@currentSiteTmpTable 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
													SET @Aircon_start_on = GETDATE();
												END
												ELSE IF (@total_running_mins >  @curr_running_mins  AND @curr_running_mins <> 0)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 1,
														calculated_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
													UPDATE #@currentSiteTmpTable
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 1,
														calculated_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
													SET @Aircon_start_on = GETDATE();
												END
												ELSE
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
													UPDATE #@currentSiteTmpTable
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status =0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
													SET @Aircon_start_on = GETDATE();
												END
												/*
												IF NOT exists (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
												where site_id = @site_id and alarm_id = 648
												and alarm_status = 1)
												BEGIN
								
														INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
															(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type)
														VALUES 
															(@gateway_code, @gateway_id, @site_code, @site_name, 648,'AIRCON 3 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
														--SELECT @site_code ' Successfully Inserted Aircon III On Alarm Inserted. ' ;
 
													END	
													*/
												 IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											     where ref_site_id = @site_id and ref_aircon_id = 3  and cabin_type = @cabin_type  and aircon_status = 1 )
												Begin
													SELECT @aircon3_currentmode = [aircon_working_type] 
													FROM [ems_shared].[mas].[site_aircon_map_info]
													WHERE ref_site_id = @site_id AND ref_aircon_id = 3 and elmnt_ctrl_type = @elemnt_ctrl_type;
													

													-- Aircon History inserting
													Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
												(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
												values('AIRCON 3',@aircon3_currentmode,3,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
												End
													


											END

											IF(@Aircon_status = 1)
											BEGIN
											--SELECT 'Aircon II is Running'
												IF(@total_running_mins <= @curr_running_mins)
												BEGIN
													Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,141,0,@elemnt_ctrl_type
													--SELECT @site_code  'INCOMPLETE AIRCON III OFF' ;

													UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
													Aircon_start_on = null
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

													UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
													Aircon_start_on = null
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
													--PRINT 'AIRCON III UPDATED'
													/*
													IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
													WHERE site_id = @site_id and alarm_id = 648
													and alarm_status = 1)
													BEGIN
														UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
														SET 
															alarm_status = 0,
															is_resolved = 1,												
															resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
															updated_on = GETDATE(),
															received_on_utc = @utcdatetime,
															received_time_resolved = @received_on
														WHERE 
															site_id = @site_id AND
															alarm_id = 648 and resolved_on IS NULL;

														--SELECT @site_code ' Aircon III Alarm Updated. ';
													END
													*/
													IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
													where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id  and cabin_type = @cabin_type and aircon_status = 1)
													Begin
													   UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
													   set
														aircon_status = 0,
														end_datetime = GetDate(),
														received_on = GetDate()
														where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type;
													End
													IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
													where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and cabin_type = @cabin_type and  running_duration is null)
													Begin
														update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
														where aircon_status = 0 and ref_aircon_id = @ref_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										            End
												END
												IF(@total_running_mins > @curr_running_mins)
												BEGIN

													SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);
											
													SET @calculated_current_mins = @total_running_mins - @current_mins;
											
													IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
													BEGIN
														SET @balance_mins = @total_running_mins - @curr_running_mins;

														SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
														IF(@total_running_mins <= @added_current_mins)
														BEGIN
															UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins
															WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

															UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins
															WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
														END
													END											
													ELSE 
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
														WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

														UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
														WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
													END
												END
											END
										END
										ELSE IF NOT EXISTS(SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND Aircon_status = 1  AND ref_aircon_id <> @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
										BEGIN
											IF EXISTS (SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id  = @site_id AND (Aircon_Cyclic_status = 1 OR Aircon_Cyclic_status = 0) AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
											BEGIN
												IF(@Aircon_status = 0 )
												BEGIN
													Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,141,0,@elemnt_ctrl_type
													--SELECT @site_code  'NORMAL AIRCON III ON' ;

													IF(@total_running_mins = @curr_running_mins)
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 0,
															curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
														UPDATE #@currentSiteTmpTable 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 0,
															curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
														SET @Aircon_start_on = GETDATE();
													END
													ELSE IF (@total_running_mins >  @curr_running_mins  AND @curr_running_mins <> 0)
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 1,
															calculated_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
														UPDATE #@currentSiteTmpTable
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 1,
															calculated_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
														SET @Aircon_start_on = GETDATE();
													END
													ELSE
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status =0,
															curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
														UPDATE #@currentSiteTmpTable
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status =0,
															curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
														SET @Aircon_start_on = GETDATE();
													END
													/*
													IF NOT exists (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
													where site_id = @site_id and alarm_id = 648
													and alarm_status = 1)
													BEGIN
								
														   INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
																(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
															VALUES 
																(@gateway_code, @gateway_id, @site_code, @site_name, 648,'AIRCON 3 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
															--SELECT @site_code ' Successfully Inserted Aircon III On Alarm Inserted. ' ;
 
													 END									
													 */
													 IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
													where ref_site_id = @site_id and ref_aircon_id = 3   and cabin_type = @cabin_type and aircon_status = 1 )
													 Begin
														SELECT @aircon3_currentmode = [aircon_working_type] 
														FROM [ems_shared].[mas].[site_aircon_map_info]
														WHERE ref_site_id = @site_id AND ref_aircon_id = 3 and elmnt_ctrl_type = @elemnt_ctrl_type;


														-- Aircon History inserting

															Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
														(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
														values('AIRCON 3',@aircon3_currentmode,3,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
													End
												END

												IF(@Aircon_status = 1)
												BEGIN
												--SELECT 'Aircon III is Running'
													IF(@total_running_mins <= @curr_running_mins)
													BEGIN
														Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,141,0,@elemnt_ctrl_type
														--SELECT @site_code  'NORMAL AIRCON III OFF' ;

														UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
														Aircon_start_on = null
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

														UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
														Aircon_start_on = null
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
														--PRINT 'AIRCON II UPDATED'
														/*
														IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
														WHERE site_id = @site_id and alarm_id = 648
														and alarm_status = 1)
														BEGIN
															UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
															SET 
																alarm_status = 0,
																is_resolved = 1,												
																resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
																updated_on = GETDATE(),
																received_on_utc = @utcdatetime,
																received_time_resolved = @received_on
															WHERE 
																site_id = @site_id AND
																alarm_id = 648 and resolved_on IS NULL;

															--SELECT @site_code ' Aircon II Alarm Updated. ';
														END
														*/
														IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
														where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and cabin_type = @cabin_type and aircon_status = 1)
														Begin
														   UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
														   set
															aircon_status = 0,
															end_datetime = GetDate(),
															received_on = GetDate()
															where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type;

														End
														IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
													    where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and cabin_type = @cabin_type and  running_duration is null)
														Begin
															update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
														   where aircon_status = 0 and ref_aircon_id = @ref_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										                End

													END
													IF(@total_running_mins > @curr_running_mins)
													BEGIN

														SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);
											
														SET @calculated_current_mins = @total_running_mins - @current_mins;
											
														IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
														BEGIN
															SET @balance_mins = @total_running_mins - @curr_running_mins;

															SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
															IF(@total_running_mins <= @added_current_mins)
															BEGIN
																UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins
																WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

																UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins
																WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
															END
														END											
														ELSE 
														BEGIN
															UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
															WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

															UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
															WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
														END
													END
												END
											END
								
										END
									END					
								END
							END
							ELSE IF(@ref_aircon_id = 4)
							BEGIN
								--SET @mod_column_id = 28;
								IF NOT EXISTS(SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id  = @site_id AND Aircon_status = 1  AND ref_aircon_id <> @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
								BEGIN
									IF NOT EXISTS (SELECT 'X' FROM #@currentSiteTmpTable WHERE ref_aircon_id <> @ref_aircon_id AND Aircon_Cyclic_status = 1 AND 
									Aircon_status = 0 AND curr_running_mins = (SELECT MAX(curr_running_mins) FROM #@currentSiteTmpTable WHERE Aircon_Cyclic_status = 1 AND Aircon_status = 0) )
									BEGIN
										IF EXISTS(SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id  = @site_id AND Aircon_status = 0 
										AND  Aircon_Cyclic_status = 1  AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
										BEGIN
											IF(@Aircon_status = 0 )
											BEGIN
												Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,142,0,@elemnt_ctrl_type
												--SELECT @site_code  'INCOMPLETE AIRCON IV ON' ;
										
												IF(@total_running_mins = @curr_running_mins)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
													UPDATE #@currentSiteTmpTable
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
													SET @Aircon_start_on = GETDATE();
												END
												ELSE IF (@total_running_mins >  @curr_running_mins AND @curr_running_mins <> 0)
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 1,
														calculated_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
													UPDATE #@currentSiteTmpTable 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status = 1,
														calculated_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
													SET @Aircon_start_on = GETDATE();
												END
												ELSE
												BEGIN
													UPDATE ems_shared.mas.site_aircon_map_info 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status =0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
													UPDATE #@currentSiteTmpTable 
													SET Aircon_start_on = GETDATE(),
														Aircon_status = 1,
														Aircon_Cyclic_status =0,
														curr_running_mins = 0
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
													SET @Aircon_start_on = GETDATE();
												END
										       
										   /*
												IF NOT EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
												where site_id = @site_id and alarm_id = 649
												and alarm_status = 1)
												BEGIN
								                   print @site_name
														INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
															(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
														VALUES 
															(@gateway_code, @gateway_id, @site_code, @site_name, 649,'AIRCON 4 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
														--SELECT @site_code ' Successfully Inserted Aircon I On Alarm Inserted. ' ;
														
													END	
													*/
													print @site_id
													IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
													where ref_site_id = @site_id and ref_aircon_id = 4  and cabin_type = @cabin_type  and aircon_status = 1 )
													Begin
														
															SELECT @aircon4_currentmode = [aircon_working_type] 
															FROM [ems_shared].[mas].[site_aircon_map_info]
															WHERE ref_site_id = @site_id AND ref_aircon_id = 4 and elmnt_ctrl_type = @elemnt_ctrl_type;
															print @aircon4_currentmode;
															print @m_rtd1;
														
														-- Aircon1 History inserting
														Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
														(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                                          values('AIRCON 4',@aircon4_currentmode,4,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
													End

											END

											IF(@Aircon_status = 1)
											BEGIN
											--SELECT 'Aircon I is Running'
												IF(@total_running_mins = @curr_running_mins)
												BEGIN
													Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,142,0,@elemnt_ctrl_type
													--SELECT @site_code  'INCOMPLETE AIRCON IV OFF' ;
											
													UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
													Aircon_start_on = null
													WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id	 and elmnt_ctrl_type = @elemnt_ctrl_type;
											
													UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
													Aircon_start_on = null
													WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;	
													--PRINT 'AIRCON IV UPDATED'
											/*
													IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
													WHERE site_id = @site_id and alarm_id = 649
													and alarm_status = 1)
													BEGIN
														UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
														SET 
															alarm_status = 0,
															is_resolved = 1,												
															resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
															updated_on = GETDATE(),
															received_on_utc = @utcdatetime,
															received_time_resolved = @received_on
														WHERE 
															site_id = @site_id AND
															alarm_id = 649 and resolved_on IS NULL;

														--SELECT @site_code ' Aircon I Alarm Updated. ';
													END
													*/
													

												END
												IF(@total_running_mins > @curr_running_mins)
												BEGIN

													SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);

													SET @calculated_current_mins = @total_running_mins - @current_mins;
											         
													IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
													BEGIN
													--print @calculated_current_mins;
													--print @added_current_mins;

														SET @balance_mins = @total_running_mins - @curr_running_mins;

														SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
														IF(@total_running_mins <= @added_current_mins)
														BEGIN
															UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins
															WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

															UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins
															WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
														END
																							
												
												
													END											
													ELSE 
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
														WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												
														UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
														WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;																					   												 
													END
													IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
													where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and cabin_type = @cabin_type and aircon_status = 1)
													Begin
													   UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
													   set
													    aircon_status = 0,
													    end_datetime = GetDate(),
														received_on = GetDate()
														where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and  aircon_status = 1 and cabin_type = @cabin_type;
													
													
													End
												IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											   where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and cabin_type = @cabin_type and  running_duration is null)
												Begin
													update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
												   where aircon_status = 0 and ref_aircon_id = @ref_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										      End
												END
											END
										END
										ELSE IF NOT EXISTS(SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id  = @site_id AND Aircon_status = 1  AND ref_aircon_id <> @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
										BEGIN
											IF EXISTS (SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id  = @site_id AND (Aircon_Cyclic_status = 1 OR Aircon_Cyclic_status = 0) AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type)
											BEGIN
												IF(@Aircon_status = 0 )
												BEGIN
													Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,1,2,142,0,@elemnt_ctrl_type
													--SELECT @site_code  'NORMAL AIRCON IV ON' ;
										
													IF(@total_running_mins = @curr_running_mins)
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 0,
															curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
														UPDATE #@currentSiteTmpTable
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 0,
															curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
														SET @Aircon_start_on = GETDATE();
													END
													ELSE IF (@total_running_mins >  @curr_running_mins AND @curr_running_mins <> 0)
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 1,
															calculated_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
														UPDATE #@currentSiteTmpTable 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status = 1,
															calculated_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
														SET @Aircon_start_on = GETDATE();
													END
													ELSE
													BEGIN
														UPDATE ems_shared.mas.site_aircon_map_info 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status =0,
														curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
														UPDATE #@currentSiteTmpTable 
														SET Aircon_start_on = GETDATE(),
															Aircon_status = 1,
															Aircon_Cyclic_status =0,
														curr_running_mins = 0
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
														SET @Aircon_start_on = GETDATE();
													END
										
										/*      
													IF NOT EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
													where site_id = @site_id and alarm_id = 649
													and alarm_status = 1)
													BEGIN
								
														   INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info] 
																(ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id,alarm_severity, alarm_datetime,received_on,cabin_type )
															VALUES 
																(@gateway_code, @gateway_id, @site_code, @site_name, 649,'AIRCON 4 ON/OFF', 1, @site_id,2, FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss') , GETDATE(),@cabin_type);
 
															--SELECT @site_code ' Successfully Inserted Aircon I On Alarm Inserted. ' ;
 
													 END	
													 */
													 IF Not Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
													where ref_site_id = @site_id and ref_aircon_id = 4  and cabin_type = @cabin_type  and aircon_status = 1)
													Begin
										
															SELECT @aircon4_currentmode = [aircon_working_type] 
															FROM [ems_shared].[mas].[site_aircon_map_info]
															WHERE ref_site_id = @site_id AND ref_aircon_id = 4 and elmnt_ctrl_type = @elemnt_ctrl_type;
															print @aircon4_currentmode;
															print @m_rtd1;
														
														-- Aircon1 History inserting
														Insert Into  [ems_shared].[mas].[site_aircon_map_history_info] 
														(aircon_name,aircon_type,ref_aircon_id,ref_site_id,site_name,aircon_status,currnt_ruuning_mode,aircon_temperature,start_datetime,end_datetime,running_duration,received_on,auto_manual_mode,cabin_type)
                                                          values('AIRCON 4',@aircon4_currentmode,4,@site_id,@site_name,1,'Cyclic',@m_rtd1,GetDate(),null,null,GetDate(),'Auto',@cabin_type);
													End

												END

												IF(@Aircon_status = 1)
												BEGIN
												--SELECT 'Aircon IV is Running'
													IF(@total_running_mins = @curr_running_mins)
													BEGIN																							    
														 Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,142,0,@elemnt_ctrl_type
												
														--SELECT @site_code  'NORMAL AIRCON IV OFF' ;
											
														UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
														Aircon_start_on = null
														WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;
												
														UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins, Aircon_status = 0, Aircon_Cyclic_status = 2,
														Aircon_start_on = null
														WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id;
														--PRINT 'AIRCON I UPDATED'
											/*
														IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
														WHERE site_id = @site_id and alarm_id = 649
														and alarm_status = 1)
														BEGIN
															UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
															SET 
																alarm_status = 0,
																is_resolved = 1,												
																resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
																updated_on = GETDATE(),
																received_on_utc = @utcdatetime,
																received_time_resolved = @received_on
															WHERE 
																site_id = @site_id AND
																alarm_id = 649 and resolved_on IS NULL;

															--SELECT @site_code ' Aircon IV Alarm Updated. ';
														END
														*/
														IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
													where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and cabin_type = @cabin_type and aircon_status = 1)
													Begin
													   UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
													   set
													    aircon_status = 0,
													    end_datetime = GetDate(),
														received_on = GetDate()
														where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type;
													
													End
												IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
											     where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and cabin_type = @cabin_type and  running_duration is null)
												Begin
												   update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
												   where aircon_status = 0 and ref_aircon_id = @ref_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										       End

													END
													IF(@total_running_mins > @curr_running_mins)
													BEGIN

														SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);

														SET @calculated_current_mins = @total_running_mins - @current_mins;
											
														IF(@Aircon_Cyclic_status = 1 AND @curr_running_mins <> 0 )
														BEGIN
														--print @calculated_current_mins;
														--print @added_current_mins;

															SET @balance_mins = @total_running_mins - @curr_running_mins;

															SET @added_current_mins = @curr_running_mins + @calculated_current_mins;
												
															IF(@total_running_mins <= @added_current_mins)
															BEGIN
																UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins
																WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;

																UPDATE #@currentSiteTmpTable SET curr_running_mins = @total_running_mins
																WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;
															END
																							
												
												
														END											
														ELSE 
														BEGIN
															UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins
															WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id and elmnt_ctrl_type = @elemnt_ctrl_type;
																							   					
															UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins
															WHERE site_id = @site_id AND ref_aircon_id = @ref_aircon_id;																										
														END
													END
												END
											END
								
										END
									END	
								END
							END				
						END
						--IF EXISTS(SELECT 'X' FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id AND Aircon_status = 1)
						--BEGIN
						--	--SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);
						--	--SET @calculated_current_mins = @total_running_mins - @current_mins;
											
						--	--UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins, Aircon_Cyclic_status = 1
						--	--WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id 				
							
						--	IF(@total_running_mins <= @curr_running_mins)
						--	BEGIN
						--		IF(@ref_aircon_id = 1)
						--			SET @mod_column_id = 25;
						--		ELSE IF (@ref_aircon_id = 2)
						--			SET @mod_column_id =  26;

						--		Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_aircon_id,1,2,@mod_column_id,0
						--		--SELECT @site_code,@ref_aircon_id  'AIRCON OFF' ;

						--		UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @total_running_mins, Aircon_status = 0,Aircon_Cyclic_status = 2
						--		WHERE ref_site_id = @ref_aircon_id AND ref_site_id = @site_id
						--	END
						--END						
					END
					
					IF EXISTS (SELECT 'X' FROM #@currentSiteTmpTable
					WHERE @m_rtd1 <= @Aircon_off_temp)
					BEGIN
						--SELECT 'off temp';
					
						IF(@Aircon_status = 1) 
						BEGIN
							
							SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);

							SET @calculated_current_mins = @total_running_mins - @current_mins;

							SET @added_current_mins = @curr_running_mins + @calculated_running_mins;
							PRINT @added_current_mins
							
							IF(@curr_running_mins >=  @total_running_mins)
							BEGIN
								SET @calculated_current_mins = @total_running_mins;
								SET @Aircon_Cyclic_status = 2;
							END
							ELSE IF(@total_running_mins > @curr_running_mins AND @curr_running_mins <> 0)
							BEGIN
							 SET @Aircon_Cyclic_status = 1;
							 SET @calculated_current_mins = @added_current_mins
							END
							ELSE 
							BEGIN
							 SET @Aircon_Cyclic_status = 0;
							 SET @calculated_current_mins = 0;
							END
							
							IF( @total_running_mins >= @curr_running_mins)
							BEGIN
								IF(@ref_aircon_id = 1)
								BEGIN
									UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status, calculated_running_mins = 0,
									Aircon_start_on = null
									WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

									UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status,calculated_running_mins = 0,
									Aircon_start_on = null
									WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id

									Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,139,0,@elemnt_ctrl_type
									--SELECT @site_code  'OFF TEMP AIRCON I OFF' ;
									/*
									IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
									WHERE site_id = @site_id and alarm_id = 646
									and alarm_status = 1)
									BEGIN
										UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
										SET 
											alarm_status = 0,
											is_resolved = 1,												
											resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
											updated_on = GETDATE(),
											received_on_utc = @utcdatetime,
											received_time_resolved = @received_on
										WHERE 
											site_id = @site_id AND
											alarm_id = 646 and resolved_on IS NULL;

										--SELECT @site_code ' Aircon I Alarm Updated. ';
									END
									*/
									
									IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
									where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type)
									Begin
									   UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
									   set
										aircon_status = 0,
										end_datetime = GetDate(),
										received_on = GetDate()
										where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type;

									End
										IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and cabin_type = @cabin_type and  running_duration is null)
										Begin
											update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
											where aircon_status = 0 and ref_aircon_id = @ref_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										End

								END
								ELSE IF(@ref_aircon_id = 2)
								BEGIN
									UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status, calculated_running_mins = 0,
									Aircon_start_on = null
									WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

									UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status, calculated_running_mins = 0,
									Aircon_start_on = null
									WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id

									Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,140,0,@elemnt_ctrl_type
									--SELECT @site_code  'OFF TEMP AIRCON II OFF' ;
									/*
									IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
									WHERE site_id = @site_id and alarm_id = 647
									and alarm_status = 1)
									BEGIN
										UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
										SET 
											alarm_status = 0,
											is_resolved = 1,												
											resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
											updated_on = GETDATE(),
											received_on_utc = @utcdatetime,
											received_time_resolved = @received_on
										WHERE 
											site_id = @site_id AND
											alarm_id = 647 and resolved_on IS NULL;

										--SELECT @site_code ' Aircon II Alarm Updated. ';
									END
									*/
									IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
									where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type)
									Begin
									   UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
									   set
										aircon_status = 0,
										end_datetime = GetDate(),
										received_on = GetDate()
										where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type;
									End
										IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and cabin_type = @cabin_type and  running_duration is null)
										Begin
											update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
											where aircon_status = 0 and ref_aircon_id = @ref_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										End

								END		
								ELSE IF(@ref_aircon_id = 3)
								BEGIN
									UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status, calculated_running_mins = 0,
									Aircon_start_on = null
									WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

									UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status, calculated_running_mins = 0,
									Aircon_start_on = null
									WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id

									Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,141,0,@elemnt_ctrl_type
									--SELECT @site_code  'OFF TEMP AIRCON III OFF' ;
									/*
									IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
									WHERE site_id = @site_id and alarm_id = 648
									and alarm_status = 1)
									BEGIN
										UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
										SET 
											alarm_status = 0,
											is_resolved = 1,												
											resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
											updated_on = GETDATE(),
											received_on_utc = @utcdatetime,
											received_time_resolved = @received_on
										WHERE 
											site_id = @site_id AND
											alarm_id = 648 and resolved_on IS NULL;

										--SELECT @site_code ' Aircon II Alarm Updated. ';
									END
									*/
									IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
									where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type)
									Begin
									   UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
									   set
										aircon_status = 0,
										end_datetime = GetDate(),
										received_on = GetDate()
										where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type;

									End
										IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and cabin_type = @cabin_type and  running_duration is null)
										Begin
											update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
											where aircon_status = 0 and ref_aircon_id = @ref_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										End

								END	
								ELSE IF(@ref_aircon_id = 4)
								BEGIN
									UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status, calculated_running_mins = 0,
									Aircon_start_on = null
									WHERE ref_aircon_id = @ref_aircon_id AND ref_site_id = @site_id and elmnt_ctrl_type = @elemnt_ctrl_type;

									UPDATE #@currentSiteTmpTable SET curr_running_mins = @calculated_current_mins, Aircon_status = 0,Aircon_Cyclic_status = @Aircon_Cyclic_status, calculated_running_mins = 0,
									Aircon_start_on = null
									WHERE ref_aircon_id = @ref_aircon_id AND site_id = @site_id

									Exec [ems_shared].[mas].[usp_update_element_control] @site_id,@ref_site_elmt_ctrlr_type_id,0,2,142,0,@elemnt_ctrl_type
									--SELECT @site_code  'OFF TEMP AIRCON IV OFF' ;
									/*
									IF  EXISTS (SELECT 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
									WHERE site_id = @site_id and alarm_id = 649
									and alarm_status = 1)
									BEGIN
										UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
										SET 
											alarm_status = 0,
											is_resolved = 1,												
											resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
											updated_on = GETDATE(),
											received_on_utc = @utcdatetime,
											received_time_resolved = @received_on
										WHERE 
											site_id = @site_id AND
											alarm_id = 649 and resolved_on IS NULL;

										--SELECT @site_code ' Aircon II Alarm Updated. ';
									END
									*/
									IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
									where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type)
									Begin
									   UPDATE [ems_shared].[mas].[site_aircon_map_history_info]
									   set
										aircon_status = 0,
										end_datetime = GetDate(),
										received_on = GetDate()
										where ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and aircon_status = 1 and cabin_type = @cabin_type
									End
										IF Exists (SELECT 'X' FROM [ems_shared].[mas].[site_aircon_map_history_info]
										where aircon_status = 0 and ref_site_id = @site_id and ref_aircon_id = @ref_aircon_id and cabin_type = @cabin_type and  running_duration is null)
										Begin
											update  [ems_shared].[mas].[site_aircon_map_history_info]  set running_duration =  DATEDIFF(MINUTE, start_datetime, end_datetime) 
											where aircon_status = 0 and ref_aircon_id = @ref_aircon_id and ref_site_id = @site_id and cabin_type = @cabin_type and running_duration is null;

										End

								END		
							END
							--IF(@total_running_mins > @curr_running_mins)
							--BEGIN

							--	SET @current_mins = DATEDIFF(MINUTE, DATEADD(MINUTE, -@total_running_mins, GETDATE()), @Aircon_start_on);

							--	SET @curr_running_mins = @total_running_mins - @current_mins;
											
							--	UPDATE ems_shared.mas.site_aircon_map_info SET curr_running_mins = @curr_running_mins, Aircon_Cyclic_status = 0
							--	WHERE ref_site_id = @site_id AND ref_aircon_id = @ref_aircon_id
							--END			
						END				 						
					END
					

					
					
					--select @site_id ,@site_code,@site_name,@ref_aircon_id,@total_running_mins,@Aircon_status,@Aircon_Cyclic_status,@Aircon_start_on



					SET @CyclicCounter = @CyclicCounter + 1;
				END
					
					drop table #@currentSiteTmpTable;
					
					DELETE FROM #@tmptblGroupedsiteData WHERE site_code = @site_code
			END

		
		END
		ELSE
		BEGIN
		
			PRINT 'DATA NOT RECEIVED'
		END;

		--SELECT site_name,ref_aircon_id,Aircon_status FROM ems_shared.mas.site_aircon_map_info WHERE Aircon_status = 1
		WITH RankedData AS (
			SELECT
				site_id, m_rtd1, site_code,
				ROW_NUMBER() OVER (PARTITION BY site_code ORDER BY received_on DESC) AS RowNum
			FROM
				[ems_advance].[trans].[meter_data_io]
			WHERE
				received_on >= DATEADD(minute, -10, GETDATE())
		)
		SELECT
			site_id, m_rtd1, site_code
			INTO #@tmptbllastData
		FROM
			RankedData
		WHERE
			RowNum = 1;

		-- Added missing semicolon here

		SELECT ROW_NUMBER() OVER (ORDER BY tmp.site_id, sai.ref_aircon_id) AS s_no, tmp.site_id, tmp.m_rtd1, tmp.site_code, sai.site_name, sai.ref_aircon_id, sai.Aircon_status, sai.Aircon_Cyclic_status,
		sai.curr_running_mins,sai.Aircon_start_on,sai.ref_site_elmt_ctrlr_type_id,sai.elmnt_ctrl_type
		INTO #@tmptblFinalDatastaus
		FROM #@tmptbllastData as tmp
		INNER JOIN [ems_shared].[mas].[site_aircon_map_info] AS sai WITH (NOLOCK) ON sai.ref_site_id = tmp.site_id
		WHERE sai.is_deleted = 0 and sai.elmnt_ctrl_type = @elemnt_ctrl_type;

		SELECT * FROM #@tmptblFinalDatastaus;

        COMMIT TRANSACTION
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION
        SET @MsgId = ERROR_LINE()
        SET @Msg = ERROR_MESSAGE()
    END CATCH
 
    --SELECT @MsgId AS [MsgId], @Msg AS [Msg]
	
	drop table #@tmptblGetLastTenMinsData;
	drop table #@tmptblMasterData;

	drop table if exists #@tmptblFilterCyclicData;
	drop table  if exists #@tmptblGroupedsiteData;
	
	--drop TABLE;

END