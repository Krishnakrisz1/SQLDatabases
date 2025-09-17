
--exec  [mas].[usp_bulk_site_import_master_data]  
CREATE Procedure [mas].[usp_bulk_site_import_master_data]  
AS  
BEGIN  

		
		Declare @Genset_battery_type TABLE(
			Genset_battery_type_id int,
			Genset_battery_type_name varchar(20)
		);
		INSERT INTO @Genset_battery_type (Genset_battery_type_id, Genset_battery_type_name)
		VALUES (12, '12V'),(24, '24V');

		-- Region Zone Cluster Information
		select region_id,region_name,zone_id,zone_name,cluster_id,cluster_name ,'Site Details' as [SheetName]
		from mas.region_info as ri
		left join mas.zone_info as zi on ri.region_id = zi.ref_region
		left join mas.cluster_info as ci on ci.ref_zone = zi.zone_id where ri.is_deleted=0 And zi.is_deleted=0 and ci.is_deleted=0 ORDER BY ri.region_name, zi.zone_name, ci.cluster_name;

		-- Site Type Information  
		select site_type_id,	site_type ,'Site Type Details' as [SheetName]
		from  [mas].[site_type]  as zi with(nolock)  
		Where ISNULL(zi.is_deleted,0) = 0;

		-- Site Mode Information
		select site_mode_id,site_mode, 'Site Mode Details' as [SheetName]
		from [mas].[site_mode] as sm with(nolock)  
		Where ISNULL(sm.is_deleted,0) = 0;

		-- Country Time Zone Information
		select country_time_zone_id, country_time_zone_name ,  utc_offset, 'Country Time Zone' as [SheetName]
		from [mas].[country_time_zone_info] as tz with(nolock)  
		Where ISNULL(tz.is_deleted,0) = 0;

		-- Gateway Type Information 
		select gateway_type_id,gateway_type  ,'Site Gateway Type' as [SheetName]
		from  [mas].[gateway_type] as ci with(nolock)  
		Where ISNULL(ci.is_deleted,0) = 0;
   
		-- Site Devices Information
		select site_device_id,site_device_name  ,'Site Device Details' as [SheetName]
		from [mas].[site_device_type] as sdt with(nolock)  
		Where ISNULL(sdt.is_deleted,0) = 0;
		   
		-- Site Incharge Information
		select s_no as user_id,concat(user_first_name,' ' ,user_last_name) as user_name, 'Site Incharge Details' as [SheetName] from [mas].[user_info] as ui with(nolock)  
		Where ISNULL(ui.is_deleted,0) = 0 and device_id = 0;

		-- Site Controllers Information		  	 
		select controller_type_id,controller_type, cabin_type,'Controller Type Details' as [SheetName]
		from [mas].[site_controller_type] as sct with(nolock)  
		Where ISNULL(sct.is_deleted,0) = 0;

		-- Battery Type Information
		select battery_type_id,battery_type,'Battery Type Details' as [SheetName]
		from [mas].[battery_type] as bt with(nolock)  
		Where ISNULL(bt.is_deleted,0) = 0;

		-- Fuel Tank Type Information
		select site_fuel_tank_type_id,site_fuel_tank_type_name,'Fuel Tank Type Details' as [SheetName]
		from [mas].[site_fuel_tank_type] as sftt with(nolock)  
		Where ISNULL(sftt.is_deleted,0) = 0;

		-- Genset Battery Type Information
		select Genset_battery_type_id, Genset_battery_type_name, 'Genset Battery Type' as [SheetName] from @Genset_battery_type



END  
