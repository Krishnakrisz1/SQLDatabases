
  /*
	Declare @type_table [mas].[typ_aircon_map_info], @type_table_1 [mas].[typ_cam_data_info]
        
    Insert  @type_table Values (0,'camera_test1',1,'NA',0,0,0,0,0);
	Insert  @type_table Values (0,'camera1_test1',2,'NA',0,0,0,0,0);
	Insert  @type_table Values (0,'camera1_test1',3,'NA',0,0,0,0,0);

	Insert  @type_table_1 Values (1,'192.168.1.3',1,'Facing DG');
	Insert  @type_table_1 Values (2,'192.168.1.4',2,'Facing RMS U;nit')
	Insert  @type_table_1 Values (3,'192.168.1.5',1,'Facing Door');


    Exec [mas].[usp_insert_update_dlt_sitemaster] 0,'camera1test1234','camera1_test1',13,1,1,2,2,13,6,'778,Malaysia.',101.9828,3.25265,4,'','11,3',1,0,1,1,0,0,20,@type_table,@type_table_1
 */ 

-- select * from mas.site_info where site_short_name = 'cel'

--exec [mas].[usp_insert_update_dlt_sitemaster] 0,cel,celcom1,1,1,1,1,1,1,1,'address',1,1,1,'','4,9',1,0,100,1,0,78
CREATE procedure [mas].[usp_insert_update_dlt_sitemaster] 
(
--declare
@site_id int = 0,
@site_short_name varchar(10)='',
@site_name varchar(100)='',
@ref_company_id int = 0, 
@ref_gateway int = 0, 
@ref_site_type int = 0,
@ref_site_mode int = 0,
@ref_region int = 0,
@ref_zone int = 0,
@ref_cluster int = 0,
@site_address varchar(256)='',
@site_lat varchar(10) = '',
@site_long varchar(30)='',
@site_location varchar(30)='',
@country_time_zone_id int =0,
@utc_offset varchar(25)='',
@site_device_id nvarchar(max) = '',
@created_by int= 0,
@fuel_tank_capacity decimal(18,2) = 0,
@site_incharge varchar(55) = '',
@actionType int =0,
@isactive int =0,
@li_ion int = 0,
@load_share int = 0,
@heat_exchanger_count int = 0,
@fuel_tank_type int = 0,
@fuellength int = 0,
@fuelwidth int = 0,
@fuelheight int = 0,
@genset_battery_type_id int = 0,
@site_controller_id nvarchar(max) = '',
@site_cabin_id nvarchar(max) = '',
@site_aircon_map nvarchar(max) = '',
@site_rectifier_battery_config nvarchar(max) = '',
@type_table_1 [mas].[typ_cam_data_info] READONLY
)

AS
 BEGIN
    BEGIN TRANSACTION
    BEGIN TRY

   DECLARE @MsgId INT, @Msg VARCHAR(250),@IsDataExist bit = 0,@Maxsiteid int=0, @utc_offsett varchar(16),@gatewaymaxid int, @tmpcontrollermap varchar(250),@ref_cabin_count int,@ref_controller_count int;
  Declare @controller_id_cabinA int, @controller_id_cabinB int;
  create table #operate_mode_el(
            ref_site_elmt_ctlr_type_id int,
			site_id int,
			site_code varchar(20),
			operate_mode_id int,
			mod_column_id int,
			is_deleted bit,
			created_by varchar(20),
			created_date datetime
   ) ;
    DECLARE @DeviceIds TABLE (DeviceId INT);
 
		INSERT INTO @DeviceIds (DeviceId)
		SELECT value
		FROM STRING_SPLIT(@site_device_id, ',');
	DECLARE @ControllerIds TABLE (ControllerId INT);
 
		INSERT INTO @ControllerIds (ControllerId)
		SELECT value
		FROM STRING_SPLIT(@site_controller_id, ',');
	DECLARE @CabinIds TABLE (CabinId INT);
 
		INSERT INTO @CabinIds (CabinId)
		SELECT value
		FROM STRING_SPLIT(@site_cabin_id, ',');

		DECLARE @NextSensorMapId INT, @NextControllerId INT;
	
	SET @ref_cabin_count = (SELECT COUNT(value) FROM string_split(@site_cabin_id,','));

	SET @ref_controller_count = (SELECT COUNT(value) FROM string_split(@site_controller_id,','));

	SET @NextSensorMapId = ISNULL((SELECT MAX(sensor_map_id) FROM [mas].[site_sensor_map_info]), 0) + 1;

	SET @NextControllerId = ISNULL((SELECT MAX(controller_id) FROM [exi_mas].[site_controller_info]), 0) + 1;


   IF @actionType =1 --add site--
   BEGIN
	   IF EXISTS(SELECT 'X' FROM [mas].[site_info] WHERE Lower(site_short_name) = Lower(@site_short_name))
		BEGIN
			SET @IsDataExist = 1
			SET @MsgId = 0
			SET @Msg = 'Site Short Name Already Exists'
		END		
		ELSE IF EXISTS(SELECT 'X' FROM [mas].[site_info] WHERE Lower(site_name) = Lower(@site_name))
		BEGIN
			SET @IsDataExist = 1
			SET @MsgId = 0
			SET @Msg = 'Site name Already Exists'
	    END

		IF EXISTS(SELECT 'X' FROM [mas].[site_device_mapping] WHERE Lower(site_code) = Lower(@site_short_name))
		BEGIN
			SET @IsDataExist = 1
			SET @MsgId = 0
			SET @Msg = 'Site Code  Already Exists in device'
		END		
		
	 IF (@IsDataExist = 0)
          BEGIN
		   set @Maxsiteid= (select max(site_id)+1 from mas.site_info)

		   select @utc_offsett = utc_offset from [mas].[country_time_zone_info] as tz with(nolock) where country_time_zone_id=@country_time_zone_id
		   
           INSERT INTO [mas].[site_info]([site_id],[site_short_name],[site_name],
									  [ref_gateway_type],[ref_site_type],[ref_site_mode],
									  [ref_region],[ref_zone],[ref_cluster],
									  [site_address],[site_lat],[site_long], [site_location],[country_time_zone_id],
									  [country_utc_offset],[created_by],[is_deleted],[ref_company_id],[site_incharge],[fuel_tank_capacity],[li_ion],[load_share],[heat_exchanger_count],[genset_battery_type_id],[ref_cabin_count])

				VALUES(@Maxsiteid,@site_short_name,@site_name,@ref_gateway,@ref_site_type,
						@ref_site_mode,@ref_region,@ref_zone,@ref_cluster,@site_address,
						@site_lat,@site_long,@site_location,@country_time_zone_id,
						@utc_offsett,@created_by,@isactive,@ref_company_id,@site_incharge,@fuel_tank_capacity,@li_ion,@load_share,@heat_exchanger_count,@genset_battery_type_id,@ref_cabin_count);


              ---add device 

				INSERT INTO [mas].[site_device_mapping]([site_device_id],
										[site_id],[site_code],[is_deleted],[is_available])

				--VALUES(@site_device_id,@Maxsiteid,@site_short_name,@isactive)
				 select site_device_id,@Maxsiteid,@site_short_name,0,0 from mas.site_device_type

				 Update [mas].[site_device_mapping] Set [is_available] = 1
				 Where [site_id]= @Maxsiteid and site_device_id  In (Select * From STRING_SPLIT(@site_device_id, ','));

				 --- ADD CONTROLLERS

				 INSERT INTO [mas].[site_controller_mapping] ([site_controller_id],[site_id],[site_code],[is_deleted],[is_available],[created_by])
				 SELECT  [controller_type_id],@Maxsiteid,@site_short_name ,0,0,@created_by FROM [mas].[site_controller_type] where is_deleted = 0; 
				-- WHERE [controller_type_id] IN ( @site_controller_id);
				 --(Select * From STRING_SPLIT(@site_controller_id, ','));

				 UPDATE [mas].[site_controller_mapping]
					SET is_available = 1
					WHERE [site_id] = @Maxsiteid
					AND [site_controller_id] IN (
						  SELECT * FROM STRING_SPLIT(@site_controller_id, ',')
					  );

				 INSERT INTO [mas].[site_cabin_mapping] ([site_cabin_id],[site_id],[site_code],[is_deleted],[is_available],[created_by])
				 SELECT  [cabin_type_id],@Maxsiteid,@site_short_name,0,0,@created_by FROM [mas].[site_cabin_type] where is_deleted = 0;

				 UPDATE [mas].[site_cabin_mapping] SET is_available = 1
				 WHERE [site_id] = @Maxsiteid AND [site_cabin_id] IN (Select * From STRING_SPLIT(@site_cabin_id, ','));

				INSERT INTO [mas].[group_site_map_info] ([gs_map_id], [ref_user], [ref_site], [is_deleted], [created_date], [created_by])
                VALUES ((SELECT ISNULL(MAX([gs_map_id]), 0) + 1 FROM [mas].[group_site_map_info]), @created_by, @Maxsiteid, 0, GETDATE(), @created_by);
							 
					-- Sensor map info Entry

					IF EXISTS (SELECT 1 FROM @DeviceIds WHERE DeviceId = 2)
					BEGIN
						IF(@ref_gateway = 4 OR @ref_gateway = 2)
						BEGIN
							INSERT INTO [mas].[site_sensor_map_info]
							([sensor_map_id]
							,[ref_site]
							,[ref_module_id]
							,[ref_column_id]
							,[ref_sensor_id]
							,[ref_alert]
							,[is_display]
							,[is_deleted]
							,[created_by]
							,[created_date])
						VALUES
							(@NextSensorMapId, @Maxsiteid, 4, 3, 43, 1, 1, 0, @created_by, GETDATE()),
							(@NextSensorMapId + 1, @Maxsiteid, 4, 4, 47, 1, 1, 0, @created_by, GETDATE()),
							(@NextSensorMapId + 2, @Maxsiteid, 6, 4, 43, 1, 1, 0, @created_by, GETDATE()),
							(@NextSensorMapId + 3, @Maxsiteid, 6, 4, 47, 1, 1, 0, @created_by, GETDATE());

						END
						ELSE
						BEGIN
							INSERT INTO [mas].[site_sensor_map_info]
							([sensor_map_id]
							,[ref_site]
							,[ref_module_id]
							,[ref_column_id]
							,[ref_sensor_id]
							,[ref_alert]
							,[is_display]
							,[is_deleted]
							,[created_by]
							,[created_date])
						VALUES
							(@NextSensorMapId, @Maxsiteid, 6, 3, 43, 1, 1, 0, @created_by, GETDATE()),
							(@NextSensorMapId + 1, @Maxsiteid, 6, 4, 47, 1, 1, 0, @created_by, GETDATE());
						
						END						
					END
 
					--Site Controller map info entry
					
					--SELECT @NextControllerId FROM [mas].[site_controller_mapping] where site_id = @Maxsiteid
					
					IF EXISTS (SELECT 1 FROM @DeviceIds WHERE DeviceId = 3)
					BEGIN

						--IF(@ref_controller_count = 2)
					INSERT INTO [exi_mas].[site_controller_info]
						([controller_id]
						,[ref_site]
						,[controller_code]
						,[controller_type]
						,[controller_name]
						,[controller_ip]
						,[controller_version]
						,[snmp_port]
						,[trap_port]
						,[read_community]
						,[write_community]
						,[is_deleted]
						,[created_by]
						,[created_date]
						,[cabin_type])
					SELECT 
						ROW_NUMBER() OVER (ORDER BY sct.controller_type_id) + @NextControllerId - 1 AS controller_id,
						@Maxsiteid AS ref_site,
						CASE 
							WHEN LOWER(REPLACE(sct.cabin_type, ' ', '')) = 'cabinb' THEN CONCAT(@site_short_name, '_2') 
							ELSE @site_short_name 
						END AS controller_code,
						sct.controller_type AS controller_type,
						CASE 
							WHEN sct.controller_type = 'M2000' THEN 'EXICOM-M2000' 
							ELSE sct.controller_type 
						END AS controller_name,
						NULL AS controller_ip,
						'v2' AS controller_version,
						161 AS snmp_port,
						3888 AS trap_port,
						'public' AS read_community,
						'public' AS write_community,
						1 AS is_deleted,
						@created_by AS created_by,
						GETDATE() AS created_date,
						sct.cabin_type
					FROM [mas].[site_controller_mapping] AS scm WITH(NOLOCK)
					RIGHT OUTER JOIN [mas].[site_controller_type] AS sct WITH(NOLOCK) 
						ON sct.controller_type_id = scm.site_controller_id
					WHERE sct.is_deleted = 0 AND site_id = @Maxsiteid;


						UPDATE sci
						SET is_deleted = 0
						FROM [ems_shared].[exi_mas].[site_controller_info] AS sci
						INNER JOIN [ems_shared].[mas].[site_controller_type] AS sct
							ON sci.cabin_type = sct.cabin_type
							AND sci.controller_type = sct.controller_type
						WHERE sct.controller_type_id IN (
							SELECT CAST(VALUE AS INT) 
							FROM STRING_SPLIT(@site_controller_id, ',')
						)
						AND sct.controller_type_id BETWEEN 1 AND 9
						AND sci.ref_site = @Maxsiteid;
				  
				       UPDATE sci
						SET is_deleted = 1
						FROM [ems_shared].[exi_mas].[site_controller_info] AS sci
						INNER JOIN [ems_shared].[mas].[site_controller_type] AS sct
							ON sci.cabin_type = sct.cabin_type
							AND sci.controller_type = sct.controller_type
						WHERE sct.controller_type_id NOT IN (
							SELECT CAST(VALUE AS INT) 
							FROM STRING_SPLIT(@site_controller_id, ',')
						)
						AND sct.controller_type_id BETWEEN 1 AND 9
						AND sci.ref_site = @Maxsiteid;
					END

			

					UPDATE [mas].[site_aircon_map_info]  
					SET created_by = @created_by,
					is_deleted = 1,Aircon_start_on = null, Aircon_Cyclic_status = 0,Aircon_status = 0
					where ref_site_id = @Maxsiteid;
					
					SET @gatewaymaxid = (
						  SELECT TOP 1 gateway_id
						  FROM mas.gateway_info
						  ORDER BY gateway_id DESC
						);
						UPDATE [mas].[site_info]
						SET ref_gateway = @gatewaymaxid + 1
						WHERE site_id = @Maxsiteid;
											
					Insert into [mas].[gateway_info] (gateway_id ,gateway_serial_no,ref_gateway_type,is_boot_first,is_activated,sw_version,is_deleted,issued_on,created_by,created_date)
					values  (@gatewaymaxid +1,@site_short_name,@ref_gateway,1,0,'1.0.0',0,getdate(),@created_by,getdate());


					IF  (SELECT COUNT(DISTINCT CabinId) FROM @CabinIds) = 2 AND NOT EXISTS (SELECT 1 FROM @CabinIds WHERE CabinId NOT IN (1, 2))
					BEGIN
						Insert into #operate_mode_el
						values  (1,@Maxsiteid,@site_short_name,2,25,0,@created_by,getdate()),
								(2,@Maxsiteid,@site_short_name,2,26,0,@created_by,getdate()),
								(3,@Maxsiteid,@site_short_name,2,27,0,@created_by,getdate()),
								(4,@Maxsiteid,@site_short_name,2,28,0,@created_by,getdate()),
								(5,@Maxsiteid,@site_short_name,2,29,0,@created_by,getdate()),
								(6,@Maxsiteid,@site_short_name,2,30,0,@created_by,getdate()),
								(7,@Maxsiteid,@site_short_name,2,31,0,@created_by,getdate()),
								(8,@Maxsiteid,@site_short_name,2,32,0,@created_by,getdate()),
								(9,@Maxsiteid,@site_short_name,2,139,0,@created_by,getdate()),
								(10,@Maxsiteid,@site_short_name,2,140,0,@created_by,getdate()),
								(11,@Maxsiteid,@site_short_name,2,141,0,@created_by,getdate()),
								(12,@Maxsiteid,@site_short_name,2,142,0,@created_by,getdate()),
								(13,@Maxsiteid,@site_short_name,2,143,0,@created_by,getdate()),
								(14,@Maxsiteid,@site_short_name,2,143,0,@created_by,getdate()),
								(15,@Maxsiteid,@site_short_name,2,145,0,@created_by,getdate()),
								(16,@Maxsiteid,@site_short_name,2,146,0,@created_by,getdate());
					END 
					ELSE
					BEGIN
						Insert into #operate_mode_el
						values  (1,@Maxsiteid,@site_short_name,2,25,0,@created_by,getdate()),
								(2,@Maxsiteid,@site_short_name,2,26,0,@created_by,getdate()),
								(3,@Maxsiteid,@site_short_name,2,27,0,@created_by,getdate()),
								(4,@Maxsiteid,@site_short_name,2,28,0,@created_by,getdate()),
								(5,@Maxsiteid,@site_short_name,2,29,0,@created_by,getdate()),
								(6,@Maxsiteid,@site_short_name,2,30,0,@created_by,getdate()),
								(7,@Maxsiteid,@site_short_name,2,31,0,@created_by,getdate()),
								(8,@Maxsiteid,@site_short_name,2,32,0,@created_by,getdate());
					END									   								

					Insert into  [ems_gpio].[mas].[site_gpio_control_operate_mode] (ref_site_elmt_ctrlr_type_id,site_id,site_code,operate_mode_id,mod_column_id,is_deleted,created_by,created_date)
					select  ref_site_elmt_ctlr_type_id,site_id,site_code,operate_mode_id,mod_column_id,is_deleted,created_by,created_date
					from #operate_mode_el;


					IF  (SELECT COUNT(DISTINCT CabinId) FROM @CabinIds) = 2 AND NOT EXISTS (SELECT 1 FROM @CabinIds WHERE CabinId NOT IN (1, 2))
					BEGIN
							INSERT INTO  [ems_gpio].[trans].[site_remote_control] (ref_site_elmt_ctrlr_type_id, site_id, site_code, is_status, is_mode_of_operate, relay_hexa_val, is_deleted, created_by, created_date,mod_column_id, elemnt_ctrl_type)
							VALUES  (1, @Maxsiteid, @site_short_name, 0, 2, '010600120001E80F', 1, @created_by, getdate(), 25, 'io1'),
									(2, @Maxsiteid, @site_short_name, 0, 2, '010600130001B9CF', 1, @created_by, getdate(), 26, 'io1'),
									(3, @Maxsiteid, @site_short_name, 0, 2, '010600140001080E', 1, @created_by, getdate(), 27, 'io1'),
									(4, @Maxsiteid, @site_short_name, 0, 2, '01060015000159CE', 1, @created_by, getdate(), 28, 'io1'),
									(5, @Maxsiteid, @site_short_name, 0, 2, '010600160000680E', 1, @created_by, getdate(), 29, 'io1'),
									(6, @Maxsiteid, @site_short_name, 0, 2, '01060017000039CE', 1, @created_by, getdate(), 30, 'io1'),
									(8, @Maxsiteid, @site_short_name, 0, 2, '010600190000580D', 1, @created_by, getdate(), 32, 'io1'),
									(9, @Maxsiteid, @site_short_name, 0, 2, '010600120001E80F', 1, @created_by, getdate(), 139, 'io2'),
									(10, @Maxsiteid, @site_short_name, 0, 2, '010600130001B9CF', 1, @created_by, getdate(), 140, 'io2'),
									(11, @Maxsiteid, @site_short_name, 0, 2, '010600140001080E', 1, @created_by, getdate(), 141, 'io2'),
									(12, @Maxsiteid, @site_short_name, 0, 2, '01060015000159CE', 1, @created_by, getdate(), 142, 'io2'),
									(13, @Maxsiteid, @site_short_name, 0, 2, '010600160000680E', 1, @created_by, getdate(), 143, 'io2'),
									(14, @Maxsiteid, @site_short_name, 0, 2, '01060017000039CE', 1, @created_by, getdate(), 144, 'io2');
												
					END
					ELSE
					BEGIN
							INSERT INTO  [ems_gpio].[trans].[site_remote_control] (ref_site_elmt_ctrlr_type_id, site_id, site_code, is_status, is_mode_of_operate, relay_hexa_val, is_deleted, created_by, created_date,mod_column_id, elemnt_ctrl_type)
							VALUES  (1, @Maxsiteid, @site_short_name, 0, 2, '010600120001E80F', 1, @created_by, getdate(), 25, 'io1'),
									(2, @Maxsiteid, @site_short_name, 0, 2, '010600130001B9CF', 1, @created_by, getdate(), 26, 'io1'),
									(3, @Maxsiteid, @site_short_name, 0, 2, '010600140001080E', 1, @created_by, getdate(), 27, 'io1'),
									(4, @Maxsiteid, @site_short_name, 0, 2, '01060015000159CE', 1, @created_by, getdate(), 28, 'io1'),
									(5, @Maxsiteid, @site_short_name, 0, 2, '010600160000680E', 1, @created_by, getdate(), 29, 'io1'),
									(6, @Maxsiteid, @site_short_name, 0, 2, '01060017000039CE', 1, @created_by, getdate(), 30, 'io1'),
									(8, @Maxsiteid, @site_short_name, 0, 2, '010600190000580D', 1, @created_by, getdate(), 32, 'io1');

					END
					if(@ref_gateway = 4)
					BEGIN
					  insert into [mas].[site_IPcameras_info]([ref_site_id],[created_by],[created_date],[ip_address],[location],[AOV],[ref_site_cam_id])
					select @Maxsiteid,@created_by,getdate(),[ipAddress],[location],[aov],[ref_site_cam_id] from @type_table_1;

					INSERT INTO [mas].[site_fuel_tank_measurement_info] ([length],[width],[height],[ref_site_id],[created_by],[created_date],[ref_fuel_tank_type],[site_code])
					values (@fuellength, @fuelwidth, @fuelheight, @Maxsiteid,@created_by,GETDATE(),@fuel_tank_type,@site_short_name);
						MERGE INTO [ems_gpio].[mas].[site_aircon_info] AS target
					USING (
						SELECT 
							ref_site_id, 
							site_name, 
							ref_aircon_id, 
							aircon_condition, 
							aircon_duration, 
							ref_site_elmt_ctrlr_type_id, 
							elmnt_ctrl_type
						FROM OPENJSON(@site_aircon_map) 
						WITH (
							airocnconfigA NVARCHAR(MAX) AS JSON
						) AS json_data
						CROSS APPLY OPENJSON(json_data.airocnconfigA) 
						WITH (
							ref_site_id INT '$.ref_site_id',
							site_name VARCHAR(100) '$.site_name',
							ref_aircon_id INT '$.ref_aircon_id',
							aircon_condition VARCHAR(20) '$.aircon_condition',
							aircon_duration INT '$.running_duration',
							ref_site_elmt_ctrlr_type_id INT '$.ref_site_elmt_ctrlr_type_id',
							elmnt_ctrl_type VARCHAR(10) '$.elmnt_ctrl_type'
						)
					) AS source
					ON target.ref_site_id = @Maxsiteid AND target.ref_aircon_id = source.ref_aircon_id AND target.elmnt_ctrl_type = 'io1'

					WHEN NOT MATCHED THEN
						INSERT (ref_site_id,site_code, site_name, ref_aircon_id, aircon_condition, aircon_duration, ref_site_elmt_ctrlr_type_id, elmnt_ctrl_type, created_date, is_deleted, created_by)
						VALUES (@Maxsiteid,@site_short_name, source.site_name, source.ref_aircon_id, source.aircon_condition, source.aircon_duration, source.ref_site_elmt_ctrlr_type_id, source.elmnt_ctrl_type, GETDATE(), 0, @created_by);

	
					MERGE INTO [ems_gpio].[mas].[site_cabin_info] AS target
					USING (
						SELECT
							ref_site_id AS site_id,
							ref_cabin_id AS cabin_id,
							aircon_on_temp AS max_temp,
							aircon_off_temp AS min_temp,
							aircon_count AS aircon_count
						FROM OPENJSON(@site_aircon_map)
						WITH (
							cabinconfigA NVARCHAR(MAX) AS JSON
						) AS json_data
						CROSS APPLY OPENJSON(json_data.cabinconfigA)
						WITH (
							ref_site_id INT '$.ref_site_id',
							ref_cabin_id INT '$.ref_cabin_id',
							aircon_on_temp INT '$.aircon_on_temp',
							aircon_off_temp INT '$.aircon_off_temp',
							aircon_count INT '$.aircon_count'
						)
					) AS source 
					ON target.site_id = @Maxsiteid AND target.cabin_id = 1 

					WHEN NOT MATCHED THEN 
						INSERT (site_id, cabin_id, max_temp, min_temp, aircon_count, created_date, site_code, aircon_mode, is_updated, is_deleted, cyclic_optional, autocontrol, edge_control, created_by,gpio_live_status) 
						VALUES (@Maxsiteid, source.cabin_id, source.max_temp, source.min_temp, source.aircon_count, GETDATE(), @site_short_name, 'Manual', 1, 0, 1, 0, 1, @created_by,0);

		
					MERGE INTO [ems_gpio].[mas].[site_aircon_info] AS target
					USING (
						SELECT 
							ref_site_id, 
							site_name, 
							ref_aircon_id, 
							aircon_condition, 
							aircon_duration, 
							ref_site_elmt_ctrlr_type_id, 
							elmnt_ctrl_type
						FROM OPENJSON(@site_aircon_map) 
						WITH (
							airocnconfigB NVARCHAR(MAX) AS JSON
						) AS json_data
						CROSS APPLY OPENJSON(json_data.airocnconfigB) 
						WITH (
							ref_site_id INT '$.ref_site_id',
							site_name VARCHAR(100) '$.site_name',
							ref_aircon_id INT '$.ref_aircon_id',
							aircon_condition VARCHAR(20) '$.aircon_condition',
							aircon_duration INT '$.running_duration',
							ref_site_elmt_ctrlr_type_id INT '$.ref_site_elmt_ctrlr_type_id',
							elmnt_ctrl_type VARCHAR(10) '$.elmnt_ctrl_type'
						)
					) AS source
					ON target.ref_site_id = @Maxsiteid AND target.ref_aircon_id = source.ref_aircon_id AND target.elmnt_ctrl_type = 'io2'

					WHEN NOT MATCHED THEN
						INSERT (ref_site_id,site_code, site_name, ref_aircon_id, aircon_condition, aircon_duration, ref_site_elmt_ctrlr_type_id, elmnt_ctrl_type, created_date, is_deleted, created_by)
						VALUES (@Maxsiteid, @site_short_name,source.site_name, source.ref_aircon_id, source.aircon_condition, source.aircon_duration, source.ref_site_elmt_ctrlr_type_id, source.elmnt_ctrl_type, GETDATE(), 0, @created_by);

		
					MERGE INTO [ems_gpio].[mas].[site_cabin_info] AS target
					USING (
						SELECT
							ref_site_id AS site_id,
							ref_cabin_id AS cabin_id,
							aircon_on_temp AS max_temp,
							aircon_off_temp AS min_temp,
							aircon_count AS aircon_count
						FROM OPENJSON(@site_aircon_map)
						WITH (
							cabinconfigB NVARCHAR(MAX) AS JSON
						) AS json_data
						CROSS APPLY OPENJSON(json_data.cabinconfigB)
						WITH (
							ref_site_id INT '$.ref_site_id',
							ref_cabin_id INT '$.ref_cabin_id',
							aircon_on_temp INT '$.aircon_on_temp',
							aircon_off_temp INT '$.aircon_off_temp',
							aircon_count INT  '$.aircon_count'
						)
					) AS source 
					ON target.site_id = @Maxsiteid AND target.cabin_id = 2

					WHEN NOT MATCHED THEN 
						INSERT (site_id, cabin_id, max_temp, min_temp, aircon_count,created_date, site_code, aircon_mode, is_updated, is_deleted, cyclic_optional, autocontrol, edge_control, created_by,gpio_live_status) 
						VALUES (@Maxsiteid, source.cabin_id, source.max_temp, source.min_temp, source.aircon_count, GETDATE(), @site_short_name, 'Manual', 1, 0, 1, 0, 1, @created_by,0);
				
					END
					

				



				
			MERGE INTO [exi_mas].[site_controller_info] AS target
				USING (
					SELECT 
						ref_site, 
						cabin_type, 
						rectifier_brand, 
						rectifier_product_name
					FROM OPENJSON(@site_rectifier_battery_config) 
					WITH (
						rectifierConfig NVARCHAR(MAX) AS JSON
					) AS json_data
					CROSS APPLY OPENJSON(json_data.rectifierConfig) 
					WITH (
						ref_site INT '$.site_id',
						cabin_type  VARCHAR(10) '$.cabin_type',
						rectifier_brand  VARCHAR(20) '$.recti_brand',
						rectifier_product_name  VARCHAR(20) '$.recti_product_name'
					)
				) AS source
				ON target.ref_site = @Maxsiteid
				   AND target.cabin_type = source.cabin_type
				   AND target.is_deleted = 0
				WHEN MATCHED AND (
					 ISNULL(target.rectifier_brand, '') <> ISNULL(source.rectifier_brand, '') OR
					ISNULL(target.rectifier_product_name, '') <> ISNULL(source.rectifier_product_name, '')
				)
				THEN
					UPDATE SET 
						
						target.rectifier_brand = source.rectifier_brand,
						target.rectifier_product_name = source.rectifier_product_name;

					

				
						SELECT 
							j.site_id,
							j.site_name,
							j.cabin_id,
							j.cabin_type,
							j.battery_type_id,
							j.battry_model,
							j.battry_brand
						INTO #TempCabinData1
						FROM OPENJSON(@site_rectifier_battery_config, '$[0].batteryConfig')
						WITH (
							site_id INT,
							site_name NVARCHAR(50),
							cabin_id INT,
							cabin_type NVARCHAR(50),
							battery_type_id Int,
							battry_model NVARCHAR(100),
							battry_brand NVARCHAR(100)
						) AS j;

						-- List of battery types to insert
						DECLARE @BatteryTypes TABLE (battery_type_id INT);
						INSERT INTO @BatteryTypes (battery_type_id)
						VALUES (1), (2), (3);

						-- Get distinct cabins
						SELECT DISTINCT
							site_id,site_name,cabin_id,cabin_type
						INTO #DistinctCabins1
						FROM #TempCabinData1;

						-- Final insert into [mas].[site_cabin_battery_info]
						INSERT INTO [mas].[site_cabin_battery_info] (
							site_id,site_code,site_name,cabin_id,cabin_type,battery_type,battery_type_id,battery_model,battery_brand
						)
						SELECT 
							@Maxsiteid,@site_short_name,dc.site_name,dc.cabin_id,dc.cabin_type,bt_lookup.battery_type,bt_gen.battery_type_id,
							t.battry_model,t.battry_brand
						FROM #DistinctCabins1 dc
						CROSS JOIN @BatteryTypes bt_gen
						LEFT JOIN #TempCabinData1 t
							ON dc.cabin_id = t.cabin_id
							AND bt_gen.battery_type_id = t.battery_type_id
						LEFT JOIN [ems_shared].[mas].[battery_type] bt_lookup
							ON bt_lookup.battery_type_id = bt_gen.battery_type_id
						WHERE NOT EXISTS (
							SELECT *
							FROM [mas].[site_cabin_battery_info] target
							WHERE target.cabin_id = dc.cabin_id
							  AND target.battery_type_id = bt_gen.battery_type_id
							  AND target.site_id = @Maxsiteid
						);

						drop table #TempCabinData1
						drop table #DistinctCabins1
					


			-- Step 1: First update only those that match both site_id, cabin_id AND battery_type_id
MERGE INTO [mas].[site_cabin_battery_info] AS target
USING (
    SELECT 
        site_id, 
        site_name, 
        cabin_id, 
        cabin_type,
        battery_type_id, 
        battery_type ,
        battery_brand,
        battery_model
    FROM OPENJSON(@site_rectifier_battery_config) 
    WITH (
        batteryConfig NVARCHAR(MAX) AS JSON
    ) AS json_data
    CROSS APPLY OPENJSON(json_data.batteryConfig) 
    WITH (
        site_id INT '$.site_id',
        site_name VARCHAR(100) '$.site_name',
        cabin_id INT '$.cabin_id',
        cabin_type  VARCHAR(20) '$.cabin_type',
        battery_type_id INT '$.battery_type_id',
        battery_type VARCHAR(20) '$.battery_type',
        battery_brand VARCHAR(20) '$.battery_brand',
        battery_model VARCHAR(20) '$.battery_model'
    )
) AS source
ON target.site_id = @Maxsiteid 
   AND target.cabin_id = source.cabin_id 
   AND target.battery_type_id = source.battery_type_id
WHEN MATCHED THEN
    UPDATE SET 
        target.site_name = source.site_name,
        target.battery_brand = source.battery_brand,
        target.battery_model = source.battery_model,
        target.updated_date = GETDATE(),
        target.is_deleted = 0,
        target.updated_by = @created_by;

-- Step 2: For all existing rows with same site_id and cabin_id but different battery_type_id, mark as deleted
UPDATE target
SET 
    target.is_deleted = 1,
    target.updated_date = GETDATE(),
    target.updated_by = @created_by
FROM [mas].[site_cabin_battery_info] AS target
INNER JOIN (
    SELECT DISTINCT site_id, cabin_id, battery_type_id
    FROM OPENJSON(@site_rectifier_battery_config) 
    WITH (
        batteryConfig NVARCHAR(MAX) AS JSON
    ) AS json_data
    CROSS APPLY OPENJSON(json_data.batteryConfig) 
    WITH (
        site_id INT '$.site_id',
        cabin_id INT '$.cabin_id',
        battery_type_id INT '$.battery_type_id'
    )
) AS source
ON target.site_id = @Maxsiteid AND target.cabin_id = source.cabin_id
WHERE target.battery_type_id <> source.battery_type_id;

				SELECT @controller_id_cabinA = controller_id
				FROM [ems_shared].[exi_mas].[site_controller_info] where ref_site = @Maxsiteid and cabin_type = 'Cabin A' and is_deleted = 0
			

				  SELECT @controller_id_cabinB = controller_id
				FROM [ems_shared].[exi_mas].[site_controller_info] where ref_site = @Maxsiteid and cabin_type = 'Cabin B' and is_deleted = 0
			


				
				     IF @controller_id_cabinA IS NOT NULL
					 BEGIN
					      UPDATE [ems_shared].[mas].[site_cabin_battery_info]
						SET controller_id = @controller_id_cabinA
						 WHERE site_id = @Maxsiteid AND cabin_id = 1 AND is_deleted = 0;
					 END
   

					IF @controller_id_cabinB IS NOT NULL
					BEGIN
						UPDATE [ems_shared].[mas].[site_cabin_battery_info]
						SET controller_id = @controller_id_cabinB
						WHERE site_id = @Maxsiteid AND cabin_id = 2 AND is_deleted = 0;
						END

				SET @MsgId = 1
				SET @Msg = 'Site Info Created Successfully.'
        END
   END

   IF @actionType = 2 --Edit site--
	BEGIN
	          
	select @utc_offsett = utc_offset from [mas].[country_time_zone_info] as tz with(nolock) where country_time_zone_id=@country_time_zone_id
		  UPDATE [mas].[site_info]
				set	[site_short_name]=@site_short_name,	
					[site_name]=@site_name,
					[ref_company_id]=@ref_company_id,
					[ref_gateway_type]=@ref_gateway,	
					[ref_site_type]=@ref_site_type,	
					[ref_site_mode]=@ref_site_mode,	
					[ref_region]=@ref_region,	
					[ref_zone]=	@ref_zone,
					[ref_cluster]=@ref_cluster,	
					[site_address]=@site_address,	
					[site_lat]=	@site_lat,	
					[site_long]=@site_long,	
					[site_location]=@site_location,
					[country_time_zone_id]=	@country_time_zone_id,	
					[country_utc_offset]=@utc_offsett,	
					[updated_by]=@created_by,
					[updated_date]=getdate(),
					[site_incharge]=@site_incharge,
					[fuel_tank_capacity] = @fuel_tank_capacity,
					[li_ion] = @li_ion,
					[load_share] = @load_share,
					[heat_exchanger_count] = @heat_exchanger_count,
					[genset_battery_type_id]= @genset_battery_type_id,
					[ref_cabin_count] = @ref_cabin_count,
					[is_deleted] =	@isactive	
					WHERE site_id = @site_id;

				  --     update [mas].[site_device_mapping]
						--set [site_device_id]=@site_device_id,
						--    [site_code]=@site_short_name,
						--	[is_available]=@isactive

						--	WHERE site_id = @site_id

		         --select site_device_id,@Maxsiteid,@site_short_name,0,0 from mas.site_device_type
                 -- Step 1: Update existing records to set is_available = 0 if site_device_id is not in the list
					UPDATE [mas].[site_device_mapping]
					SET [is_available] = 0
					WHERE [site_id] = @site_id 
					  AND [site_device_id] NOT IN (
						SELECT CAST(VALUE AS INT) 
						FROM STRING_SPLIT(@site_device_id, ',')
					);

					-- Step 2: Update existing records to set is_available = 1 if site_device_id is in the list
					UPDATE [mas].[site_device_mapping]
					SET [is_available] = 1
					WHERE [site_id] = @site_id 
					  AND [site_device_id] IN (
						SELECT CAST(VALUE AS INT) 
						FROM STRING_SPLIT(@site_device_id, ',')
					);

					-- Step 3: Insert new site_device_id records if they do not already exist for the site_id
					INSERT INTO [mas].[site_device_mapping] (
						[site_device_id],
						[site_id],
						[site_code],
						[is_deleted],
						[is_available]
					)
					SELECT DISTINCT CAST(VALUE AS INT) AS [site_device_id], 
						   @site_id AS [site_id], 
						   @site_short_name AS [site_code], 
						   0 AS [is_deleted], 
						   1 AS [is_available]
					FROM STRING_SPLIT(@site_device_id, ',') AS NewDevices
					WHERE CAST(VALUE AS INT) NOT IN (
						SELECT [site_device_id]
						FROM [mas].[site_device_mapping]
						WHERE [site_id] = @site_id
					);

					-- Step 1: Update existing records to set is_available = 0 if site_controller_id is not in the list
					UPDATE [mas].[site_controller_mapping]
					SET [is_available] = 0
					WHERE [site_id] = @site_id 
					  AND [site_controller_id] NOT IN (
						SELECT CAST(VALUE AS INT) 
						FROM STRING_SPLIT(@site_controller_id, ',')
					);

					-- Step 2: Update existing records to set is_available = 1 if site_controller_id is in the list
					UPDATE [mas].[site_controller_mapping]
					SET [is_available] = 1
					WHERE [site_id] = @site_id 
					  AND [site_controller_id] IN (
						SELECT CAST(VALUE AS INT) 
						FROM STRING_SPLIT(@site_controller_id, ',')
					);

					-- Step 3: Insert new site_controller_id records if they do not already exist for the site_id
					INSERT INTO [mas].[site_controller_mapping] (
						[site_controller_id],[site_id],[site_code],[is_deleted],[is_available],[created_by]
					)
					SELECT DISTINCT CAST(VALUE AS INT) AS [site_controller_id], 
						   @site_id AS [site_id], 
						   @site_short_name AS [site_code], 
						   0 AS [is_deleted], 
						   1 AS [is_available],
						   @created_by
					FROM STRING_SPLIT(@site_controller_id, ',') AS NewControllers
					WHERE CAST(VALUE AS INT) NOT IN (
						SELECT [site_controller_id]
						FROM [mas].[site_controller_mapping]
						WHERE [site_id] = @site_id
					);

					-- Step 1: Update existing records to set is_available = 0 if site_controller_id is not in the list
					UPDATE [mas].[site_cabin_mapping]
					SET [is_available] = 0
					WHERE [site_id] = @site_id 
					  AND [site_cabin_id] NOT IN (
						SELECT CAST(VALUE AS INT) 
						FROM STRING_SPLIT(@site_cabin_id, ',')
					);

					-- Step 2: Update existing records to set is_available = 1 if site_controller_id is in the list
					UPDATE [mas].[site_cabin_mapping]
					SET [is_available] = 1
					WHERE [site_id] = @site_id 
					  AND [site_cabin_id] IN (
						SELECT CAST(VALUE AS INT) 
						FROM STRING_SPLIT(@site_cabin_id, ',')
					);

					-- Step 3: Insert new site_controller_id records if they do not already exist for the site_id
					INSERT INTO [mas].[site_cabin_mapping] (
						[site_cabin_id],[site_id],[site_code],[is_deleted],[is_available],[created_by]
					)
					SELECT DISTINCT CAST(VALUE AS INT) AS [site_controller_id], 
						   @site_id AS [site_id], 
						   @site_short_name AS [site_code], 
						   0 AS [is_deleted], 
						   1 AS [is_available],
						   @created_by
					FROM STRING_SPLIT(@site_cabin_id, ',') AS NewCabin
					WHERE CAST(VALUE AS INT) NOT IN (
						SELECT [site_cabin_id]
						FROM [mas].[site_cabin_mapping]
						WHERE [site_id] = @site_id
					);

				  
				IF NOT EXISTS(SELECT * FROM @DeviceIds WHERE DeviceId = 2)
				 BEGIN
					PRINT 'TRUE'
					UPDATE [ems_shared].[mas].[site_sensor_map_info] SET is_deleted = 1
					WHERE ref_site = @site_id AND is_deleted = 0;
				 END
				 ELSE IF EXISTS (SELECT * FROM @DeviceIds WHERE DeviceId = 2)
				 BEGIN 
					IF NOT EXISTS (SELECT 'X' FROM [mas].[site_sensor_map_info] where ref_site = @site_id)
					BEGIN
						IF(@ref_gateway = 4 or @ref_gateway = 2)
						BEGIN
							DELETE FROM [mas].[site_sensor_map_info] WHERE ref_site = @site_id;
							INSERT INTO [mas].[site_sensor_map_info]
							([sensor_map_id]
							,[ref_site]
							,[ref_module_id]
							,[ref_column_id]
							,[ref_sensor_id]
							,[ref_alert]
							,[is_display]
							,[is_deleted]
							,[created_by]
							,[created_date])
						VALUES
							(@NextSensorMapId, @Maxsiteid, 4, 3, 43, 1, 1, 0, @created_by, GETDATE()),
							(@NextSensorMapId + 1, @Maxsiteid, 4, 4, 47, 1, 1, 0, @created_by, GETDATE()),
							(@NextSensorMapId + 2, @Maxsiteid, 6, 4, 43, 1, 1, 0, @created_by, GETDATE()),
							(@NextSensorMapId + 3, @Maxsiteid, 6, 4, 47, 1, 1, 0, @created_by, GETDATE());

						END
						ELSE
						BEGIN
							DELETE FROM [mas].[site_sensor_map_info] WHERE ref_site = @site_id;
							INSERT INTO [mas].[site_sensor_map_info]
							([sensor_map_id]
							,[ref_site]
							,[ref_module_id]
							,[ref_column_id]
							,[ref_sensor_id]
							,[ref_alert]
							,[is_display]
							,[is_deleted]
							,[created_by]
							,[created_date])
						VALUES
							(@NextSensorMapId, @Maxsiteid, 6, 3, 43, 1, 1, 0, @created_by, GETDATE()),
							(@NextSensorMapId + 1, @Maxsiteid, 6, 4, 47, 1, 1, 0, @created_by, GETDATE());
						
						END	
						
					END
					
					ELSE
					BEGIN
						UPDATE [ems_shared].[mas].[site_sensor_map_info] SET is_deleted = 0
						WHERE ref_site = @site_id  AND is_deleted = 1; 
					END
				 END
				 

				 IF NOT EXISTS(SELECT * FROM @DeviceIds WHERE DeviceId = 3)
				 BEGIN
					UPDATE [ems_shared].[exi_mas].[site_controller_info] SET is_deleted = 1 
					WHERE ref_site = @site_id;
				 END
				 ELSE IF EXISTS (SELECT * FROM @DeviceIds WHERE DeviceId = 3)
				 BEGIN 
				 -- Get the next available controller_id
				-- Get next available controller ID
				SET @NextControllerId = ISNULL(
					(SELECT MAX(controller_id) FROM [ems_shared].[exi_mas].[site_controller_info]), 0
				) + 1;

				-- Insert new controller info
				INSERT INTO [ems_shared].[exi_mas].[site_controller_info]
					([controller_id]
					,[ref_site]
					,[controller_code]
					,[controller_type]
					,[controller_name]
					,[controller_ip]
					,[controller_version]
					,[snmp_port]
					,[trap_port]
					,[read_community]
					,[write_community]
					,[is_deleted]
					,[created_by]
					,[created_date]
					,[cabin_type]) 

				SELECT 
					ROW_NUMBER() OVER (ORDER BY sct.controller_type_id) + @NextControllerId - 1 AS controller_id,
					@site_id AS ref_site,
					CASE 
					WHEN LOWER(REPLACE(sct.cabin_type, ' ', '')) = 'cabinb' THEN CONCAT(@site_short_name, '_2') 
				    ELSE @site_short_name 
                     END AS controller_code,
					sct.controller_type AS controller_type,
					CASE 
						WHEN sct.controller_type = 'M2000' THEN 'EXICOM-M2000' 
						ELSE sct.controller_type 
					END AS controller_name,
					NULL AS controller_ip,
					'v2' AS controller_version,
					161 AS snmp_port,
					3888 AS trap_port,
					'public' AS read_community,
					'public' AS write_community,
					0 AS is_deleted,  -- Assuming newly inserted records are active
					@created_by AS created_by,
					GETDATE() AS created_date,
					sct.cabin_type
				FROM [ems_shared].[mas].[site_controller_type] AS sct WITH (NOLOCK)
				WHERE sct.is_deleted = 0 
				AND sct.controller_type_id NOT IN (
					SELECT DISTINCT sct_inner.controller_type_id
					FROM [ems_shared].[exi_mas].[site_controller_info] AS sci
					INNER JOIN [ems_shared].[mas].[site_controller_type] AS sct_inner
						ON sci.cabin_type = sct_inner.cabin_type
						AND sci.controller_type = sct_inner.controller_type
					WHERE sct_inner.controller_type_id BETWEEN 1 AND 9
					AND sci.ref_site = @site_id
					AND sct_inner.is_deleted = 0  
				);

					-- Updating records where data changes (set is_deleted = 0)
							UPDATE sci
							SET 
								is_deleted = 0,
								updated_by = CASE 
									WHEN sci.is_deleted <> 0 THEN @created_by 
									ELSE sci.updated_by 
								END,
								updated_date = CASE 
									WHEN sci.is_deleted <> 0 THEN GETDATE() 
									ELSE sci.updated_date 
								END
							FROM [ems_shared].[exi_mas].[site_controller_info] AS sci
							INNER JOIN [ems_shared].[mas].[site_controller_type] AS sct
								ON sci.cabin_type = sct.cabin_type
								AND sci.controller_type = sct.controller_type
							WHERE sct.controller_type_id IN (
								SELECT CAST(VALUE AS INT) 
								FROM STRING_SPLIT(@site_controller_id, ',')
							)
							AND sct.controller_type_id BETWEEN 1 AND 9
							AND sci.ref_site = @site_id;

						UPDATE sci
							SET controller_code = 
								CASE 
									WHEN controller_code LIKE '%_2' THEN controller_code
									ELSE CONCAT(controller_code, '_2')
								END
							FROM [ems_shared].[exi_mas].[site_controller_info] AS sci
							INNER JOIN [ems_shared].[mas].[site_controller_type] AS sct
								ON sci.controller_type = sct.controller_type
							WHERE sci.cabin_type = 'Cabin B'
								AND sct.controller_type_id IN (
									SELECT CAST(VALUE AS INT) 
									FROM STRING_SPLIT(@site_controller_id, ',')
								)
								AND sct.controller_type_id BETWEEN 1 AND 9
								AND sci.ref_site = @site_id;



							-- Updating records where data changes (set is_deleted = 1)
							UPDATE sci
							SET 
								is_deleted = 1,
								updated_by = CASE 
									WHEN sci.is_deleted <> 1 THEN @created_by 
									ELSE sci.updated_by 
								END,
								updated_date = CASE 
									WHEN sci.is_deleted <> 1 THEN GETDATE() 
									ELSE sci.updated_date 
								END
							FROM [ems_shared].[exi_mas].[site_controller_info] AS sci
							INNER JOIN [ems_shared].[mas].[site_controller_type] AS sct
								ON sci.cabin_type = sct.cabin_type
								AND sci.controller_type = sct.controller_type
							WHERE sct.controller_type_id NOT IN (
								SELECT CAST(VALUE AS INT) 
								FROM STRING_SPLIT(@site_controller_id, ',')
							)
							AND sct.controller_type_id BETWEEN 1 AND 9
							AND sci.ref_site = @site_id;

			
				 END
				 ELSE 
				BEGIN 
					UPDATE [ems_shared].[exi_mas].[site_controller_info] SET is_deleted = 0
					WHERE ref_site = @site_id;
				END 

				IF EXISTS(SELECT * FROM @CabinIds WHERE CabinId = 1) AND (@ref_gateway = 1 OR @ref_gateway = 3)
				BEGIN
					UPDATE   [ems_gpio].[mas].[site_aircon_info]
					SET is_deleted = 1,
					updated_date = getdate(),
					updated_by = @created_by,
					start_on = null,
					stop_on = null
					WHERE ref_site_id = @site_id AND elmnt_ctrl_type = 'io1'

					UPDATE [ems_gpio].[mas].[site_cabin_info]
					SET is_deleted = 1,
					is_updated = 1,
					autocontrol = 0,
					aircon_mode= 'Manual',
					updated_date = getdate(),
					updated_by = @created_by
					WHERE site_id = @site_id AND cabin_id = 1 and is_deleted = 0

					update [ems_gpio].[mas].[site_gpio_control_operate_mode]
					set operate_mode_id = 2
					where site_id = @site_id and ref_site_elmt_ctrlr_type_id between 1 and 4
				END

				IF EXISTS(SELECT * FROM @CabinIds WHERE CabinId = 1) AND (@ref_gateway = 2 OR @ref_gateway = 4)
				BEGIN
					UPDATE   [ems_gpio].[mas].[site_aircon_info]
					SET is_deleted = 0,
					updated_date = getdate(),
					updated_by = @created_by
					WHERE ref_site_id = @site_id AND elmnt_ctrl_type = 'io1' and is_deleted = 1

					UPDATE  [ems_gpio].[mas].[site_cabin_info]
					SET is_deleted = 0,
					is_updated =1 ,
					updated_date = getdate(),
					updated_by = @created_by
					WHERE site_id = @site_id AND cabin_id = 1 and is_deleted = 1
				END

				IF NOT EXISTS(SELECT * FROM @CabinIds WHERE CabinId = 2)
				BEGIN
				UPDATE    [ems_gpio].[mas].[site_aircon_info]
				set is_deleted = 1 ,
				  start_on = null,
				  stop_on = null
				where ref_site_id =  @site_id and elmnt_ctrl_type = 'io2' and is_deleted = 0
					UPDATE [ems_gpio].[mas].[site_cabin_info]
					SET is_deleted = 1,
					is_updated = 1,
					updated_date = getdate(),
					autocontrol = 0,
					aircon_mode= 'Manual',
					updated_by = @created_by
					WHERE site_id = @site_id AND cabin_id = 2 and is_deleted = 0

					update [ems_gpio].[mas].[site_gpio_control_operate_mode]
					set operate_mode_id = 2
					where site_id = @site_id and ref_site_elmt_ctrlr_type_id between 9 and 12
				END

				IF  EXISTS(SELECT * FROM @CabinIds WHERE CabinId = 2) AND (@ref_gateway = 1 OR @ref_gateway = 3)
				BEGIN
				UPDATE    [ems_gpio].[mas].[site_aircon_info]
				set is_deleted = 1,
				 start_on = null,
				 stop_on = null
				where ref_site_id =  @site_id and elmnt_ctrl_type = 'io2' and is_deleted = 0
					UPDATE [ems_gpio].[mas].[site_cabin_info]
					SET is_deleted = 1,
					is_updated = 1,
					updated_date = getdate(),
					autocontrol = 0,
					aircon_mode= 'Manual',
					updated_by = @created_by
					WHERE site_id = @site_id AND cabin_id = 2 and is_deleted = 0

					update [ems_gpio].[mas].[site_gpio_control_operate_mode]
					set operate_mode_id = 2
					where site_id = @site_id and ref_site_elmt_ctrlr_type_id between 9 and 12
				END


				IF  EXISTS(SELECT * FROM @CabinIds WHERE CabinId = 2) AND (@ref_gateway = 2 OR @ref_gateway = 4)
				BEGIN
				UPDATE    [ems_gpio].[mas].[site_aircon_info]
				set is_deleted = 0
				where ref_site_id =  @site_id and elmnt_ctrl_type = 'io2' and is_deleted = 1
					UPDATE  [ems_gpio].[mas].[site_cabin_info]
					SET is_deleted = 0,
					is_updated = 1,
					updated_date = getdate(),
					updated_by = @created_by
					WHERE site_id = @site_id AND cabin_id = 2 and is_deleted = 1
				END

				--IF  EXISTS ( SELECT *  FROM @CabinIds WHERE CabinId = 1  AND (@ref_gateway = 2 OR @ref_gateway = 4))
				-- BEGIN
			Declare @airconconfigA int,@airconconfigB INT ;
			set @airconconfigA = 0;
			set @airconconfigB = 0;

			
				DECLARE @changes TABLE (
					action NVARCHAR(10), 
					site_id INT,
					cabin_id INT
				);

			MERGE INTO [exi_mas].[site_controller_info] AS target
				USING (
					SELECT 
						ref_site, 
						cabin_type, 
						rectifier_brand, 
						rectifier_product_name
					FROM OPENJSON(@site_rectifier_battery_config) 
					WITH (
						rectifierConfig NVARCHAR(MAX) AS JSON
					) AS json_data
					CROSS APPLY OPENJSON(json_data.rectifierConfig) 
					WITH (
						ref_site INT '$.site_id',
						cabin_type  VARCHAR(10) '$.cabin_type',
						rectifier_brand  VARCHAR(20) '$.recti_brand',
						rectifier_product_name  VARCHAR(20) '$.recti_product_name'
					)
				) AS source
				ON target.ref_site = source.ref_site 
				   AND target.cabin_type = source.cabin_type
				   AND target.is_deleted = 0
				WHEN MATCHED AND (
					 ISNULL(target.rectifier_brand, '') <> ISNULL(source.rectifier_brand, '') OR
					ISNULL(target.rectifier_product_name, '') <> ISNULL(source.rectifier_product_name, '')
				)
				THEN
					UPDATE SET 
						
						target.rectifier_brand = source.rectifier_brand,
						target.rectifier_product_name = source.rectifier_product_name;

					

				
						SELECT 
							j.site_id,
							j.site_name,
							j.cabin_id,
							j.cabin_type,
							j.battery_type_id,
							j.battry_model,
							j.battry_brand
						INTO #TempCabinData
						FROM OPENJSON(@site_rectifier_battery_config, '$[0].batteryConfig')
						WITH (
							site_id INT,
							site_name NVARCHAR(50),
							cabin_id INT,
							cabin_type NVARCHAR(50),
							battery_type_id Int,
							battry_model NVARCHAR(100),
							battry_brand NVARCHAR(100)
						) AS j;

						-- List of battery types to insert
						DECLARE @BatteryTypes_a TABLE (battery_type_id INT);
						INSERT INTO @BatteryTypes_a (battery_type_id)
						VALUES (1), (2), (3);

						-- Get distinct cabins
						SELECT DISTINCT
							site_id,site_name,cabin_id,cabin_type
						INTO #DistinctCabins
						FROM #TempCabinData;

						-- Final insert into [mas].[site_cabin_battery_info]
						INSERT INTO [mas].[site_cabin_battery_info] (
							site_id,site_code,site_name,cabin_id,cabin_type,battery_type,battery_type_id,battery_model,battery_brand
						)
						SELECT 
							dc.site_id,@site_short_name,dc.site_name,dc.cabin_id,dc.cabin_type,bt_lookup.battery_type,bt_gen.battery_type_id,
							t.battry_model,t.battry_brand
						FROM #DistinctCabins dc
						CROSS JOIN @BatteryTypes_a bt_gen
						LEFT JOIN #TempCabinData t
							ON dc.cabin_id = t.cabin_id
							AND bt_gen.battery_type_id = t.battery_type_id
						LEFT JOIN [ems_shared].[mas].[battery_type] bt_lookup
							ON bt_lookup.battery_type_id = bt_gen.battery_type_id
						WHERE NOT EXISTS (
							SELECT 1
							FROM [mas].[site_cabin_battery_info] target
							WHERE target.cabin_id = dc.cabin_id
							  AND target.battery_type_id = bt_gen.battery_type_id
							  AND target.site_id = dc.site_id
						);

						drop table #TempCabinData
						drop table #DistinctCabins
					


			-- Step 1: First update only those that match both site_id, cabin_id AND battery_type_id
MERGE INTO [mas].[site_cabin_battery_info] AS target
USING (
    SELECT 
        site_id, 
        site_name, 
        cabin_id, 
        cabin_type,
        battery_type_id, 
        battery_type ,
        battery_brand,
        battery_model
    FROM OPENJSON(@site_rectifier_battery_config) 
    WITH (
        batteryConfig NVARCHAR(MAX) AS JSON
    ) AS json_data
    CROSS APPLY OPENJSON(json_data.batteryConfig) 
    WITH (
        site_id INT '$.site_id',
        site_name VARCHAR(100) '$.site_name',
        cabin_id INT '$.cabin_id',
        cabin_type  VARCHAR(20) '$.cabin_type',
        battery_type_id INT '$.battery_type_id',
        battery_type VARCHAR(20) '$.battery_type',
        battery_brand VARCHAR(20) '$.battery_brand',
        battery_model VARCHAR(20) '$.battery_model'
    )
) AS source
ON target.site_id = source.site_id 
   AND target.cabin_id = source.cabin_id 
   AND target.battery_type_id = source.battery_type_id
WHEN MATCHED THEN
    UPDATE SET 
        target.site_name = source.site_name,
        target.battery_brand = source.battery_brand,
        target.battery_model = source.battery_model,
        target.updated_date = GETDATE(),
        target.is_deleted = 0,
        target.updated_by = @created_by;

-- Step 2: For all existing rows with same site_id and cabin_id but different battery_type_id, mark as deleted
UPDATE target
SET 
    target.is_deleted = 1,
    target.updated_date = GETDATE(),
    target.updated_by = @created_by
FROM [mas].[site_cabin_battery_info] AS target
INNER JOIN (
    SELECT DISTINCT site_id, cabin_id, battery_type_id
    FROM OPENJSON(@site_rectifier_battery_config) 
    WITH (
        batteryConfig NVARCHAR(MAX) AS JSON
    ) AS json_data
    CROSS APPLY OPENJSON(json_data.batteryConfig) 
    WITH (
        site_id INT '$.site_id',
        cabin_id INT '$.cabin_id',
        battery_type_id INT '$.battery_type_id'
    )
) AS source
ON target.site_id = source.site_id AND target.cabin_id = source.cabin_id
WHERE target.battery_type_id <> source.battery_type_id;
						


			
				MERGE INTO [ems_gpio].[mas].[site_aircon_info] AS target
				USING (
					SELECT 
						ref_site_id, 
						site_name, 
						ref_aircon_id, 
						aircon_condition, 
						running_duration AS aircon_duration, 
						ref_site_elmt_ctrlr_type_id, 
						elmnt_ctrl_type
					FROM OPENJSON(@site_aircon_map) 
					WITH (
						airocnconfigA NVARCHAR(MAX) AS JSON
					) AS json_data
					CROSS APPLY OPENJSON(json_data.airocnconfigA) 
					WITH (
						ref_site_id INT '$.ref_site_id',
						site_name VARCHAR(100) '$.site_name',
						ref_aircon_id INT '$.ref_aircon_id',
						aircon_condition VARCHAR(20) '$.aircon_condition',
						running_duration INT '$.running_duration',
						ref_site_elmt_ctrlr_type_id INT '$.ref_site_elmt_ctrlr_type_id',
						elmnt_ctrl_type VARCHAR(10) '$.elmnt_ctrl_type'
					)
				) AS source
				ON target.ref_site_id = source.ref_site_id 
				   AND target.ref_aircon_id = source.ref_aircon_id 
				   AND target.elmnt_ctrl_type = 'io1'

				WHEN MATCHED AND (
					target.aircon_condition <> source.aircon_condition OR
					target.aircon_duration <> source.aircon_duration 
				) THEN
					UPDATE SET 
						target.site_name = source.site_name,
						target.aircon_condition = source.aircon_condition,
						target.aircon_duration = source.aircon_duration,
						target.updated_date = GETDATE(),
						target.is_deleted = 0,
						target.updated_by = @created_by

				WHEN NOT MATCHED THEN
					INSERT (
						ref_site_id,site_code, site_name, ref_aircon_id, aircon_condition, aircon_duration,
						ref_site_elmt_ctrlr_type_id, elmnt_ctrl_type, created_date, is_deleted, created_by
					)
					VALUES (
						source.ref_site_id,@site_short_name ,source.site_name, source.ref_aircon_id, source.aircon_condition, 
						source.aircon_duration, source.ref_site_elmt_ctrlr_type_id, source.elmnt_ctrl_type, 
						GETDATE(), 0, @created_by
					);

				
				IF @@ROWCOUNT > 0
				BEGIN
					SET @airconconfigA = 1;
				END;

				


			
				MERGE INTO [ems_gpio].[mas].[site_cabin_info] AS target
				USING (
					SELECT
						ref_site_id AS site_id,
						ref_cabin_id AS cabin_id,
						aircon_on_temp AS max_temp,
						aircon_off_temp AS min_temp,
						aircon_count AS aircon_count
					FROM OPENJSON(@site_aircon_map)
					WITH (
						cabinconfigA NVARCHAR(MAX) AS JSON
					) AS json_data
					CROSS APPLY OPENJSON(json_data.cabinconfigA)
					WITH (
						ref_site_id INT '$.ref_site_id',
						ref_cabin_id INT '$.ref_cabin_id',
						aircon_on_temp INT '$.aircon_on_temp',
						aircon_off_temp INT '$.aircon_off_temp',
						aircon_count INT '$.aircon_count'
					)
				) AS source 
				ON target.site_id = source.site_id AND target.cabin_id = 1 

				WHEN MATCHED AND (
					target.max_temp <> source.max_temp OR
					target.min_temp <> source.min_temp OR
					target.aircon_count <> source.aircon_count
				) 
				THEN 
					UPDATE SET 
						target.max_temp = source.max_temp,
						target.min_temp = source.min_temp,
						target.aircon_count = source.aircon_count,
						target.updated_date = GETDATE(), 
						target.site_code = CASE 
							WHEN target.site_code IS NULL THEN @site_short_name 
							ELSE target.site_code 
						END,
						target.aircon_mode = CASE 
							WHEN target.aircon_mode IS NULL THEN 'Manual'
							ELSE target.aircon_mode 
						END,
						target.is_updated = 1,
						target.is_deleted = 0,
						target.updated_by = @created_by 

				WHEN NOT MATCHED THEN 
					INSERT (
						site_id, cabin_id, max_temp, min_temp, aircon_count,created_date, site_code, aircon_mode, 
						is_updated, is_deleted, cyclic_optional, autocontrol, edge_control, created_by, gpio_live_status
					) 
					VALUES (
						source.site_id, source.cabin_id, source.max_temp, source.min_temp, source.aircon_count, GETDATE(), 
						@site_short_name, 'Manual', 1, 0, 1, 0, 1, @created_by, 0
					)

				OUTPUT 
					$action AS action, 
					inserted.site_id,
					inserted.cabin_id
				INTO @changes;


				IF EXISTS (SELECT 1 FROM @changes) OR @airconconfigA = 1
				BEGIN
     					IF EXISTS(SELECT * FROM @CabinIds WHERE CabinId = 1) AND (@ref_gateway = 2 OR @ref_gateway = 4)
								BEGIN
									UPDATE  [ems_gpio].[mas].[site_cabin_info]
									SET is_deleted = 0,
									is_updated = 1,
									updated_date = getdate(),
									updated_by = @created_by
									WHERE site_id = @site_id AND cabin_id = 1
								END
				END;



							DECLARE @changes1 TABLE (
							action NVARCHAR(10), -- 'INSERT', 'UPDATE', or 'NO_CHANGE'
							site_id INT,
							cabin_id INT
						);
		
					
									---- END
						   --   IF  EXISTS ( SELECT *  FROM @CabinIds WHERE CabinId = 2  AND (@ref_gateway = 2 OR @ref_gateway = 4))
								-- BEGIN
								  MERGE INTO   [ems_gpio].[mas].[site_aircon_info] AS target
								USING (
									SELECT 
										ref_site_id, 
										site_name, 
										ref_aircon_id, 
										aircon_condition, 
										aircon_duration, 
										ref_site_elmt_ctrlr_type_id, 
										elmnt_ctrl_type
									FROM OPENJSON(@site_aircon_map) 
									WITH (
										airocnconfigB NVARCHAR(MAX) AS JSON
									) AS json_data
									CROSS APPLY OPENJSON(json_data.airocnconfigB) 
									WITH (
										ref_site_id INT '$.ref_site_id',
										site_name VARCHAR(100) '$.site_name',
										ref_aircon_id INT '$.ref_aircon_id',
										aircon_condition VARCHAR(20) '$.aircon_condition',
										aircon_duration INT '$.running_duration',
										ref_site_elmt_ctrlr_type_id INT '$.ref_site_elmt_ctrlr_type_id',
										elmnt_ctrl_type VARCHAR(10) '$.elmnt_ctrl_type'
									)
								) AS source
								ON target.ref_site_id = source.ref_site_id AND  target.ref_aircon_id = source.ref_aircon_id  and target.elmnt_ctrl_type = 'io2'

								WHEN MATCHED AND (
									target.aircon_condition <> source.aircon_condition OR
									target.aircon_duration <> source.aircon_duration 
								) THEN
									UPDATE SET 
										target.site_name = source.site_name,
										target.aircon_condition = source.aircon_condition,
										target.aircon_duration = source.aircon_duration,
										target.updated_date = GETDATE(),
										target.is_deleted = 0,
										target.updated_by = @created_by
					
						 

								WHEN NOT MATCHED THEN
									INSERT (ref_site_id, site_code,site_name, ref_aircon_id, aircon_condition, aircon_duration, ref_site_elmt_ctrlr_type_id, elmnt_ctrl_type, created_date,is_deleted,created_by)
									VALUES (source.ref_site_id, @site_short_name,source.site_name, source.ref_aircon_id, source.aircon_condition, source.aircon_duration, source.ref_site_elmt_ctrlr_type_id, source.elmnt_ctrl_type, GETDATE(),0,@created_by); 
              
						IF @@ROWCOUNT > 0
				BEGIN
					SET @airconconfigB = 1;
				END;

								

	
				MERGE INTO [ems_gpio].[mas].[site_cabin_info] AS target
				USING (
					SELECT
						ref_site_id AS site_id,
						ref_cabin_id AS cabin_id,
						aircon_on_temp AS max_temp,
						aircon_off_temp AS min_temp,
						aircon_count AS aircon_count
					FROM OPENJSON(@site_aircon_map)
					WITH (
						cabinconfigB NVARCHAR(MAX) AS JSON
					) AS json_data
					CROSS APPLY OPENJSON(json_data.cabinconfigB)
					WITH (
						ref_site_id INT '$.ref_site_id',
						ref_cabin_id INT '$.ref_cabin_id',
						aircon_on_temp INT '$.aircon_on_temp',
						aircon_off_temp INT '$.aircon_off_temp',
						aircon_count INT '$.aircon_count'
					)
				) AS source 
				ON target.site_id = source.site_id AND target.cabin_id = 2

				WHEN MATCHED AND (
					target.max_temp <> source.max_temp OR
					target.min_temp <> source.min_temp OR
					target.aircon_count <> source.aircon_count
				) 
				THEN 
					UPDATE SET 
						target.max_temp = source.max_temp,
						target.min_temp = source.min_temp,
						target.aircon_count = source.aircon_count,
						target.updated_date = GETDATE(), 
						target.site_code = CASE 
							WHEN target.site_code IS NULL THEN @site_short_name 
							ELSE target.site_code 
						END,
						target.aircon_mode = CASE 
							WHEN target.aircon_mode IS NULL THEN 'Manual'
							ELSE target.aircon_mode 
						END,
						target.is_updated = 1,
						target.is_deleted = 0

				WHEN NOT MATCHED THEN 
					INSERT (site_id, cabin_id, max_temp, min_temp, aircon_count, created_date, site_code, aircon_mode, is_updated, is_deleted, cyclic_optional, autocontrol, edge_control, created_by, gpio_live_status) 
					VALUES (source.site_id, source.cabin_id, source.max_temp, source.min_temp, source.aircon_count, GETDATE(), @site_short_name, 'Manual', 1, 0, 1, 0, 1, @created_by, 0)

				
				OUTPUT 
					$action AS action, 
					inserted.site_id,
					inserted.cabin_id
				INTO @changes1;

		
		
						IF EXISTS (SELECT 1 FROM @changes1) OR @airconconfigB = 1
				BEGIN
     					IF EXISTS(SELECT * FROM @CabinIds WHERE CabinId = 2) 
								BEGIN
									UPDATE  [ems_gpio].[mas].[site_cabin_info]
									SET is_deleted = 0,
									is_updated = 1,
									updated_date = getdate(),
									updated_by = @created_by
									WHERE site_id = @site_id AND cabin_id = 2
								END
				END;


			





				If not exists (select 'x' from [mas].[site_aircon_map_info] where ref_site_id = @site_id) 
				Begin
					--INSERT INTO [mas].[site_aircon_map_info] ([ref_site_id],[site_name],[ref_aircon_id],[aircon_working_type],[aircon_on_temp],[aircon_off_temp],[delta_on_temp],[delta_off_temp],[total_running_mins],[ref_site_elmt_ctrlr_type_id],[elmnt_ctrl_type])
					--select 
					--	@site_id,
					--	@site_name,
					--	[ref_aircon_id],
					--	[aircon_working_type],
					--	[aircon_on_temp],
					--	[aircon_off_temp],
					--	[delta_on_temp],
					--	[delta_off_temp],
					--	[total_running_mins],
					--	[ref_site_elmt_ctrlr_type_id],
					--	[elmnt_ctrl_type]
					--	from @type_table;
					

						UPDATE [mas].[site_aircon_map_info]  
						SET created_by = @created_by,
						created_date = GETDATE(),
						is_deleted = 1,Aircon_start_on = null, Aircon_Cyclic_status = 0,Aircon_status = 0
						where ref_site_id = @site_id;
				End
				--ELSE IF EXISTS (SELECT 'X' FROM ems_shared.mas.site_aircon_map_info where ref_aircon_id IN (SELECT ref_aircon_id FROM @type_table))
				--BEGIN
				--	DELETE FROM ems_shared.mas.site_aircon_map_info WHERE ref_site_id = @site_id;

				--	--INSERT INTO [mas].[site_aircon_map_info] ([ref_site_id],[site_name],[ref_aircon_id],[aircon_working_type],[aircon_on_temp],[aircon_off_temp],[delta_on_temp],[delta_off_temp],[total_running_mins],[ref_site_elmt_ctrlr_type_id],[elmnt_ctrl_type])
				--	--  select 
				--	--	@site_id,
				--	--	@site_name,
				--	--	[ref_aircon_id],
				--	--	[aircon_working_type],
				--	--	[aircon_on_temp],
				--	--	[aircon_off_temp],
				--	--	[delta_on_temp],
				--	--	[delta_off_temp],
				--	--	[total_running_mins],
				--	--	[ref_site_elmt_ctrlr_type_id],
				--	--	[elmnt_ctrl_type]
				--	--	from @type_table;

				--		UPDATE [mas].[site_aircon_map_info]  
				--		SET created_by = @created_by,
				--		created_date = GETDATE(),
				--		is_deleted = 1,Aircon_start_on = null, Aircon_Cyclic_status = 0,Aircon_status = 0
				--		where ref_site_id = @site_id;

				--		Exec [mas].[usp_mst_aircon_auto_manual_update] @site_id,1,1
				--		Exec [mas].[usp_mst_aircon_auto_manual_update] @site_id,1,2

				--END
				--Else
				--Begin
				--	--UPDATE sami
				--	--SET	sami.[ref_site_id] = tt.ref_site_id,
				--	--	sami.[site_name] = tt.site_name,
				--	--	sami.[ref_aircon_id] = tt.[ref_aircon_id],
				--	--	sami.[aircon_working_type] = tt.[aircon_working_type],
				--	--	sami.[aircon_on_temp] = tt.[aircon_on_temp],
				--	--	sami.[aircon_off_temp] = tt.[aircon_off_temp],
				--	--	sami.[delta_on_temp] = tt.[delta_on_temp],
				--	--	sami.[delta_off_temp] = tt.[delta_off_temp],
				--	--	sami.[total_running_mins] = tt.[total_running_mins],
				--	--	sami.[ref_site_elmt_ctrlr_type_id] = tt.[ref_site_elmt_ctrlr_type_id],
				--	--	sami.[elmnt_ctrl_type] = tt.[elmnt_ctrl_type]
				--	--FROM [mas].[site_aircon_map_info] as sami
				--	--INNER JOIN @type_table as tt ON sami.[ref_aircon_id] = tt.[ref_aircon_id]
				--	--where sami.ref_site_id = @site_id;
				

				--	UPDATE [mas].[site_aircon_map_info]
				--	SET [updated_by] = @created_by,
				--	--is_deleted = 1,
				--		[updated_on] = getdate()
				--	where ref_site_id = @site_id;

				--	Exec [mas].[usp_mst_aircon_auto_manual_update] @site_id,1,1
				--	Exec [mas].[usp_mst_aircon_auto_manual_update] @site_id,1,2

				--End

				IF NOT EXISTS (SELECT 'x' FROM [mas].[site_IPcameras_info] AS sii WHERE sii.ref_site_id = @site_id )
				
				BEGIN
					INSERT INTO [mas].[site_IPcameras_info] ([ref_site_id], [created_by], [created_date], [ip_address], [location], [AOV], [ref_site_cam_id])
					SELECT @site_id, @created_by, GETDATE(), ipAddress, location, aov, ref_site_cam_id FROM @type_table_1
				END

				else IF EXISTS (SELECT 'x' FROM [mas].[site_IPcameras_info] AS sii WHERE sii.ref_site_cam_id IN (SELECT ref_site_cam_id FROM @type_table_1))
				
				BEGIN

					delete from [mas].[site_IPcameras_info]
					where ref_site_id = @site_id

					INSERT INTO [mas].[site_IPcameras_info] ([ref_site_id], [created_by], [created_date], [updated_by], [updated_date], [ip_address], [location], [AOV], [ref_site_cam_id])
					SELECT @site_id, @created_by, GETDATE(), @created_by, GETDATE(), ipAddress, location, aov, ref_site_cam_id FROM @type_table_1
				END
				
				Else
				Begin

					UPDATE [mas].[site_IPcameras_info]
					SET is_deleted = 1
					where ref_site_id = @site_id

					UPDATE sii
					SET	sii.[updated_by] = @created_by,
						sii.[updated_date] = getdate(),
						sii.[ip_address] = tt1.[ipAddress],
						sii.[location] = tt1.[location],
						sii.[aov] = tt1.[aov],
						sii.[ref_site_cam_id] = tt1.[ref_site_cam_id],
						sii.[is_deleted] = 0
					FROM [mas].[site_IPcameras_info] as sii
					FULL OUTER JOIN @type_table_1 as tt1 ON sii.[ref_site_cam_id] = tt1.[ref_site_cam_id]
					where sii.ref_site_id = @site_id

				End

				IF NOT EXISTS(SELECT 'X' FROM [ems_shared].[mas].[site_fuel_tank_measurement_info] WHERE ref_site_id = @site_id)
				BEGIN
					INSERT INTO [mas].[site_fuel_tank_measurement_info] ([length],[width],[height],[ref_site_id],[created_by],[created_date],[ref_fuel_tank_type],[site_code])
					values (@fuellength, @fuelwidth, @fuelheight, @site_id,@created_by,GETDATE(),@fuel_tank_type,@site_short_name);

				END
				ELSE IF EXISTS (SELECT 'X' FROM [ems_shared].[mas].[site_fuel_tank_measurement_info] WHERE ref_site_id = @site_id)
				BEGIN
					UPDATE [ems_shared].[mas].[site_fuel_tank_measurement_info] 					
					SET ref_fuel_tank_type = @fuel_tank_type,
						length = @fuellength,
						width = @fuelwidth,
						height = @fuelheight,
						updated_by = @created_by,
						updated_date = GETDATE()
					WHERE ref_site_id = @site_id;

				END


				

				IF @ref_cabin_count = 1
					BEGIN
						IF NOT EXISTS (
									SELECT controller_id
									FROM (VALUES (1), (2), (3), (4), (5), (6), (7), (8)) AS controllers(controller_id)
									WHERE controller_id NOT IN (
										SELECT DISTINCT ref_site_elmt_ctrlr_type_id
										FROM  [ems_gpio].[mas].[site_gpio_control_operate_mode]
										WHERE ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 8
										  AND site_id = @site_id
									)
								)
								BEGIN
									UPDATE  [ems_gpio].[mas].[site_gpio_control_operate_mode]
									SET is_deleted = 1
									WHERE ref_site_elmt_ctrlr_type_id BETWEEN 9 AND 16
									 AND site_id = @site_id AND is_deleted = 0;

									 UPDATE  [ems_gpio].[mas].[site_gpio_control_operate_mode]
									SET is_deleted = 0
									WHERE ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 8
									 AND site_id = @site_id AND is_deleted = 1;
								END
						ELSE IF EXISTS (
						SELECT controller_id
						FROM (VALUES 
							(1), (2), (3), (4), (5), (6), (7), (8)
						) AS controllers(controller_id)
						WHERE controller_id NOT IN (
							SELECT DISTINCT ref_site_elmt_ctrlr_type_id
							FROM  [ems_gpio].[mas].[site_gpio_control_operate_mode]
							WHERE ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 8
							AND site_id = @site_id
						)
					)
					BEGIN
						-- Insert missing controller_id values into the site_element_control_operate_mode table
						INSERT INTO  [ems_gpio].[mas].[site_gpio_control_operate_mode]
							(ref_site_elmt_ctrlr_type_id, site_id, site_code, operate_mode_id, mod_column_id, is_deleted, created_by, created_date)
						SELECT 
							controller_id, 
							@site_id, 
							@site_short_name, 
							2, 
							CASE 
								WHEN controller_id = 1 THEN 25
								WHEN controller_id = 2 THEN 26
								WHEN controller_id = 3 THEN 27
								WHEN controller_id = 4 THEN 28
								WHEN controller_id = 5 THEN 29
								WHEN controller_id = 6 THEN 30
								WHEN controller_id = 7 THEN 31
								WHEN controller_id = 8 THEN 32
                
							END, 
							0, 
							@created_by, 
							GETDATE()
						FROM (VALUES 
							(1), (2), (3), (4), (5), (6), (7), (8)
						) AS controllers(controller_id)
						WHERE controller_id NOT IN (
							SELECT DISTINCT ref_site_elmt_ctrlr_type_id
							FROM  [ems_gpio].[mas].[site_gpio_control_operate_mode]
							WHERE ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 8
							AND site_id = @site_id
						);
					END
						END

				ELSE IF (@ref_cabin_count = 2 AND NOT EXISTS (SELECT 1 FROM @CabinIds WHERE CabinId NOT IN (1, 2)))
				BEGIN
					-- Check if controller_id values are missing
					IF EXISTS (
						SELECT controller_id
						FROM (VALUES 
							(1), (2), (3), (4), (5), (6), (7), (8), 
							(9), (10), (11), (12), (13), (14), (15), (16)
						) AS controllers(controller_id)
						WHERE controller_id NOT IN (
							SELECT DISTINCT ref_site_elmt_ctrlr_type_id
							FROM  [ems_gpio].[mas].[site_gpio_control_operate_mode]
							WHERE ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 16
							AND site_id = @site_id
						)
					)
					BEGIN
						-- Insert missing controller_id values into the site_element_control_operate_mode table
						INSERT INTO  [ems_gpio].[mas].[site_gpio_control_operate_mode]
							(ref_site_elmt_ctrlr_type_id, site_id, site_code, operate_mode_id, mod_column_id, is_deleted, created_by, created_date)
						SELECT 
							controller_id, 
							@site_id, 
							@site_short_name, 
							2, 
							CASE 
								WHEN controller_id = 1 THEN 25
								WHEN controller_id = 2 THEN 26
								WHEN controller_id = 3 THEN 27
								WHEN controller_id = 4 THEN 28
								WHEN controller_id = 5 THEN 29
								WHEN controller_id = 6 THEN 30
								WHEN controller_id = 7 THEN 31
								WHEN controller_id = 8 THEN 32
								WHEN controller_id = 9 THEN 139
								WHEN controller_id = 10 THEN 140
								WHEN controller_id = 11 THEN 141
								WHEN controller_id = 12 THEN 142
								WHEN controller_id = 13 THEN 143
								WHEN controller_id = 14 THEN 144
								WHEN controller_id = 15 THEN 145
								WHEN controller_id = 16 THEN 146
							END, 
							0, 
							@created_by, 
							GETDATE()
						FROM (VALUES 
							(1), (2), (3), (4), (5), (6), (7), (8), 
							(9), (10), (11), (12), (13), (14), (15), (16)
						) AS controllers(controller_id)
						WHERE controller_id NOT IN (
							SELECT DISTINCT ref_site_elmt_ctrlr_type_id
							FROM  [ems_gpio].[mas].[site_gpio_control_operate_mode]
							WHERE ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 16
							AND site_id = @site_id
						);
					END
					ELSE
					BEGIN
						UPDATE  [ems_gpio].[mas].[site_gpio_control_operate_mode]
						SET is_deleted = 0
						WHERE ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 16
							AND site_id = @site_id ;
					END
					
				END


				  IF @ref_cabin_count = 2
				  BEGIN
				  IF EXISTS (
						SELECT controller_id
						FROM (VALUES 
							(1), (2), (3), (4), (5), (6), (8), 
							(9), (10), (11), (12), (13), (14)
						) AS controllers(controller_id)
						WHERE controller_id NOT IN (
							SELECT DISTINCT ref_site_elmt_ctrlr_type_id
							FROM   [ems_gpio].[trans].[site_remote_control]   WITH(NOLOCK)
							WHERE ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 16
							AND site_id = @site_id
						)
					)
					BEGIN
						-- Insert missing controller_id values into the site_element_control_operate_mode table
					INSERT INTO  [ems_gpio].[trans].[site_remote_control] (ref_site_elmt_ctrlr_type_id, site_id, site_code,
					is_status, is_mode_of_operate, relay_hexa_val, is_deleted,created_by, created_date,mod_column_id, elemnt_ctrl_type)
						SELECT 
							controller_id, 
							@site_id, 
							@site_short_name, 
							0, 
							2,
							CASE 
								WHEN controller_id = 1 THEN '010600120001E80F'
								WHEN controller_id = 2 THEN '010600130001B9CF'
								WHEN controller_id = 3 THEN '010600140001080E'
								WHEN controller_id = 4 THEN '01060015000159CE'
								WHEN controller_id = 5 THEN '010600160000680E'
								WHEN controller_id = 6 THEN '01060017000039CE'
								WHEN controller_id = 8 THEN '010600190000580D'
								WHEN controller_id = 9 THEN '010600120001E80F'
								WHEN controller_id = 10 THEN '010600130001B9CF'
								WHEN controller_id = 11 THEN '010600140001080E'
								WHEN controller_id = 12 THEN '01060015000159CE'
								WHEN controller_id = 13 THEN '010600160000680E'
								WHEN controller_id = 14 THEN '01060017000039CE'
								
							END, 
							1, 
							@created_by,
							getdate(),
								CASE 
								WHEN controller_id = 1 THEN 25
								WHEN controller_id = 2 THEN 26
								WHEN controller_id = 3 THEN 27
								WHEN controller_id = 4 THEN 28
								WHEN controller_id = 5 THEN 29
								WHEN controller_id = 6 THEN 30
								WHEN controller_id = 8 THEN 32
								WHEN controller_id = 9 THEN 139
								WHEN controller_id = 10 THEN 140
								WHEN controller_id = 11 THEN 141
								WHEN controller_id = 12 THEN 142
								WHEN controller_id = 13 THEN 143
								WHEN controller_id = 14 THEN 144
							END,
							CASE 
								WHEN controller_id = 1 THEN 'io1'
								WHEN controller_id = 2 THEN  'io1'
								WHEN controller_id = 3 THEN  'io1'
								WHEN controller_id = 4 THEN  'io1'
								WHEN controller_id = 5 THEN  'io1'
								WHEN controller_id = 6 THEN  'io1'
								WHEN controller_id = 8 THEN  'io1'
								WHEN controller_id = 9 THEN  'io2'
								WHEN controller_id = 10 THEN  'io2'
								WHEN controller_id = 11 THEN  'io2'
								WHEN controller_id = 12 THEN  'io2'
								WHEN controller_id = 13 THEN  'io2'
								WHEN controller_id = 14 THEN  'io2'
							END
						
						FROM (VALUES 
							(1), (2), (3), (4), (5), (6), (8), 
							(9), (10), (11), (12), (13), (14)
						) AS controllers(controller_id)
						WHERE controller_id NOT IN (
							SELECT DISTINCT ref_site_elmt_ctrlr_type_id
							FROM   [ems_gpio].[trans].[site_remote_control]   WITH(NOLOCK)
							WHERE ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 14
							AND site_id = @site_id
						);
					END
				  END

            ELSE
				  BEGIN

				  IF EXISTS (
						SELECT controller_id
						FROM (VALUES 
							(1), (2), (3), (4), (5), (6), (8)
						) AS controllers(controller_id)
						WHERE controller_id NOT IN (
							SELECT DISTINCT ref_site_elmt_ctrlr_type_id
							FROM   [ems_gpio].[trans].[site_remote_control]   WITH(NOLOCK)
							WHERE ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 8
							AND site_id = @site_id
						)
					)
					BEGIN
						-- Insert missing controller_id values into the site_element_control_operate_mode table
				INSERT INTO   [ems_gpio].[trans].[site_remote_control]  (ref_site_elmt_ctrlr_type_id, site_id, site_code,is_status, is_mode_of_operate, relay_hexa_val, is_deleted,created_by, created_date,mod_column_id, elemnt_ctrl_type)
						SELECT 
							controller_id, 
							@site_id, 
							@site_short_name, 
							0, 
							2,
							CASE 
								WHEN controller_id = 1 THEN '010600120001E80F'
								WHEN controller_id = 2 THEN '010600130001B9CF'
								WHEN controller_id = 3 THEN '010600140001080E'
								WHEN controller_id = 4 THEN '01060015000159CE'
								WHEN controller_id = 5 THEN '010600160000680E'
								WHEN controller_id = 6 THEN '01060017000039CE'
								WHEN controller_id = 8 THEN '010600190000580D'
							
							END, 
							1, 
							@created_by,
							getdate(),
								CASE 
								WHEN controller_id = 1 THEN 25
								WHEN controller_id = 2 THEN 26
								WHEN controller_id = 3 THEN 27
								WHEN controller_id = 4 THEN 28
								WHEN controller_id = 5 THEN 29
								WHEN controller_id = 6 THEN 30
								WHEN controller_id = 8 THEN 32
								
							END,
							CASE 
								WHEN controller_id = 1 THEN 'io1'
								WHEN controller_id = 2 THEN  'io1'
								WHEN controller_id = 3 THEN  'io1'
								WHEN controller_id = 4 THEN  'io1'
								WHEN controller_id = 5 THEN  'io1'
								WHEN controller_id = 6 THEN  'io1'
								WHEN controller_id = 8 THEN  'io1'
								
							END
						
						FROM (VALUES 
							(1), (2), (3), (4), (5), (6), (8)
						) AS controllers(controller_id)
						WHERE controller_id NOT IN (
							SELECT DISTINCT ref_site_elmt_ctrlr_type_id
							FROM   [ems_gpio].[trans].[site_remote_control] WITH(NOLOCK)
							WHERE ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 8
							AND site_id = @site_id
						)
					END

				  END
				  
				
				

			-- Cabin A
			SELECT @controller_id_cabinA = controller_id
			FROM [ems_shared].[exi_mas].[site_controller_info]
			WHERE ref_site = @site_id AND cabin_type = 'Cabin A' AND is_deleted = 0

			IF @controller_id_cabinA IS NOT NULL
			BEGIN
				UPDATE [ems_shared].[mas].[site_cabin_battery_info]
				SET controller_id = @controller_id_cabinA
				WHERE site_id = @site_id AND cabin_id = 1 AND is_deleted = 0;
			END

		-- Cabin B
		SELECT @controller_id_cabinB = controller_id
		FROM [ems_shared].[exi_mas].[site_controller_info]
		WHERE ref_site = @site_id AND cabin_type = 'Cabin B' AND is_deleted = 0

		IF @controller_id_cabinB IS NOT NULL
		BEGIN
			UPDATE [ems_shared].[mas].[site_cabin_battery_info]
			SET controller_id = @controller_id_cabinB
			WHERE site_id = @site_id AND cabin_id = 2 AND is_deleted = 0;  
		END

-- Set message based on if any controller was updated

    SET @MsgId = 3
    SET @Msg = 'Site Info Updated Successfully.'


        
        END
   
   IF (@actionType =3) --Delete site--
	BEGIN
		  UPDATE [mas].[site_info]
				set	[is_deleted] =	@isactive, updated_by = @created_by, updated_date = GETDATE()	
					WHERE site_id = @site_id;

					update [mas].[site_device_mapping]
					set [is_deleted]=@isactive
					WHERE site_id = @site_id;
       
	             Update mas.group_site_map_info Set is_deleted = @isactive, updated_by = @created_by, updated_date = GETDATE()
				 Where ref_site = @site_id;

				 Update mas.site_aircon_map_info
				 Set is_deleted = @isactive, updated_by = @created_by, updated_on = GETDATE()
				 Where ref_site_id = @site_id;
				 
				 Update  [ems_gpio].[mas].[site_gpio_control_operate_mode]
				 Set is_deleted = @isactive, updated_by = @created_by, updated_date = GETDATE()
				 Where site_id = @site_id;

				 Update [mas].[site_IPcameras_info]
				 Set is_deleted = @isactive, updated_by = @created_by, updated_date = GETDATE()
				 Where ref_site_id = @site_id;
				 
				 UPDATE [ems_shared].[mas].[site_fuel_tank_measurement_info] 
				 SET is_deleted = @isactive, updated_by = @created_by, updated_date = GETDATE()
				 Where ref_site_id = @site_id;
				
				UPDATE [mas].[site_controller_mapping] SET is_deleted = @isactive, updated_by = @created_by, updated_date = GETDATE()
				Where site_id = @site_id;

				UPDATE [mas].[site_cabin_mapping] SET is_deleted = @isactive, updated_by = @created_by, updated_date = GETDATE()
				Where site_id = @site_id;

				UPDATE [exi_mas].[site_controller_info] SET is_deleted = @isactive, updated_by = @created_by, updated_date = GETDATE()
				Where ref_site = @site_id;

				SET @MsgId = 4
				SET @Msg = 'Site Status Updated Successfully.'
        END

	
--====== Get User Site info start =======
  if @actionType=4
  begin 
  Declare @SiteMapCount int = 0
		Select @SiteMapCount = count(*) from [mas].[group_site_map_info] where is_deleted = 0 and ref_site = @site_id;
		if(@SiteMapCount > 0)
		begin

		SELECT @MsgId = @SiteMapCount,@Msg = 'Site mapping to more users.'

		END
		Else

		Select @MsgId ='' , @Msg = '' -- Without site map 
end
drop table #operate_mode_el;
--====== Get User Site  info status end =======
		 COMMIT TRANSACTION
		END TRY
     BEGIN CATCH
        IF (XACT_STATE() <> 0)
            BEGIN
                ROLLBACK TRANSACTION
            END

        SET @MsgId= -1 --ERROR_NUMBER()
		SET @Msg=ERROR_MESSAGE()

		--SET @Msg=ERROR_MESSAGE()
		
     END CATCH

   SELECT 
        @MsgId AS MsgId,
        @Msg AS Msg,
        CASE 
            WHEN @MsgId > 0 THEN CAST(1 AS BIT) 
            ELSE CAST(0 AS BIT) 
        END AS status,
        CASE 
            WHEN @MsgId > 0 THEN 'Success' 
            ELSE 'Failure' 
        END AS message;
END


--select *  from [mas].[country_time_zone_info]
--select * from mas.site_info
--Select * from ems_shared_dev.[mas].[site_device_type]
--Select * from ems_shared_dev.[mas].[site_device_mapping]
--- select * from [mas].[group_site_map_info]