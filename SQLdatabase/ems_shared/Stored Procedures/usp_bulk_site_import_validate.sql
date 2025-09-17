/*    
	Declare @type_table [mas].[typ_bulk_site_upload]    
 

	INSERT @type_table VALUES	('EMS1','EMS010101','Southern','Melaka','Malacca City','1.34526','103.43455','Malayasia','abc street','P1','IN DOOR','India Standard Time','RMS - FULL FLEDGE',2,'Rectifier,Environmental Sensors,Aircon,Grid,Genset,Fuel Sensor,Battery,Genset Battery','Site Manager','M2000','DPC',78,'abrand','aproduct','bbrand','bproduct','VRLA Battery','Lishen','LM207','Lithium - Modbus RTU','Lishen','LM207',4,3,4,3,'Square','1800','0','0','12V')
		
    Exec [mas].[usp_bulk_site_import_validate] 1,@type_table
*/  
-- Exec [mas].[usp_bulk_site_import_master_data]
-- select * from mas.site_info
 CREATE Procedure [mas].[usp_bulk_site_import_validate]    
(    
	@user_id int = 0,   
	@type_table  [mas].[typ_bulk_site_upload] readonly    
)    
As    
BEGIN    
--DELETE FROM [mas].[bulk_site_upload]  

Declare @TotalRecords int = 0, @InsertedRecords int = 0,@UpdatedRecords int = 0, @ErrorRecords int = 0, @ExistsRecords int = 0;    

DECLARE @tblBasic TABLE (
    site_device_name VARCHAR(50)    
);
DECLARE @tblMini TABLE (
    site_device_name VARCHAR(50)    
);
DECLARE @tblFullFledge TABLE (
    site_device_name VARCHAR(50)    
);


Declare @Battery_type TABLE(
	battery_type varchar(30)
);

Declare @tbl_fuel_tank_type TABLE(
	site_fuel_tank_type_name varchar(20)
);

Declare @Genset_battery_type TABLE(
	Genset_battery_type_id int,
	Genset_battery_type_name varchar(20)
);

-- Insert data into the table variable
INSERT INTO @tblBasic (site_device_name)
VALUES ('Environmental Sensors'),('Rectifier');

INSERT INTO @tblMini (site_device_name)
VALUES ('Rectifier'),('Battery'),('Heat Exchanger');

INSERT INTO @tblFullFledge (site_device_name)
SELECT site_device_name
FROM [mas].[site_device_type]
WHERE is_deleted = 0;

INSERT INTO @Battery_type (battery_type)
SELECT battery_type
FROM [mas].[battery_type]
WHERE is_deleted = 0;

INSERT INTO @tbl_fuel_tank_type (site_fuel_tank_type_name)
SELECT site_fuel_tank_type_name
FROM [mas].[site_fuel_tank_type]
WHERE is_deleted = 0;

INSERT INTO @Genset_battery_type (Genset_battery_type_id, Genset_battery_type_name)
VALUES (12, '12V'),(24, '24V');


--Delete Exists Upload Records From Table     
  Delete From [mas].[bulk_site_upload] Where [UploadBy] = @user_id and Convert(date,[UploadDatetime]) < Convert(date,GETDATE());
        
 IF(Select COUNT(*) from @type_table) > 0    
 --IF(Select COUNT(*) from [mas].[bulk_user_upload]) > 0    
 BEGIN    
     
	 DECLARE @Upl_Unique_Id VARCHAR(64)
 Select @Upl_Unique_Id='Upl_' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT)) 
 --Select @Upl_Unique_Id
-- select * from bulk_site_upload
	Insert Into [mas].[bulk_site_upload]([site_name], [site_code], [region_name], [zone_name], [cluster_name], [site_lat], [site_long], [location], [site_address],
	[site_type], [site_mode], [country_time_zone_name], [gateway_type_name], [cabin_count], [multi_device_name], [site_incharge], [cabin_a_controller], [cabin_b_controller],
	[load_share], [cabin_a_recti_brand], [cabin_a_recti_product], [cabin_b_recti_brand], [cabin_b_recti_product],[cabin_a_battery_type], [cabin_a_battery_brand], [cabin_a_battery_model],
	[cabin_b_battery_type],	[cabin_b_battery_brand], [cabin_b_battery_model], [cabin_a_aircon_control], [cabin_b_aircon_control], [cabin_a_aircon_monitoring], [cabin_b_aircon_monitoring], [fuel_tank_type],
	[fuel_tank_length], [fuel_tank_width], [fuel_tank_height], [genset_battery_type],[heat_exchanger_count],
	[IsStatus],[IsActive],[UploadDatetime],[UploadBy],[Upl_Unique_Id])
	
	
     Select [site_name], [site_code], [region_name], [zone_name], [cluster_name], [site_lat], [site_long], [location], [site_address],
	[site_type], [site_mode], [country_time_zone_name], [gateway_type_name], [cabin_count], [multi_device_name], [site_incharge], [cabin_a_controller], [cabin_b_controller],
	[load_share], [cabin_a_recti_brand], [cabin_a_recti_product], [cabin_b_recti_brand], [cabin_b_recti_product],[cabin_a_battery_type], [cabin_a_battery_brand], [cabin_a_battery_model],
	[cabin_b_battery_type],	[cabin_b_battery_brand], [cabin_b_battery_model], [cabin_a_aircon_control], [cabin_b_aircon_control], [cabin_a_aircon_monitoring], [cabin_b_aircon_monitoring], [fuel_tank_type],
	[fuel_tank_length], [fuel_tank_width], [fuel_tank_height], [genset_battery_type],[heat_exchanger_count],
	1,1,GETDATE(),@user_id,@Upl_Unique_Id From @type_table;
	

 -- Trim Values     
      UPDATE [mas].[bulk_site_upload] SET    
		[site_name] = LTRIM(RTRIM([site_name])),
		[site_code] = LTRIM(RTRIM([site_code])),
		[region_name] = LTRIM(RTRIM([region_name])),
		[zone_name] = LTRIM(RTRIM([zone_name])),
		[cluster_name] = LTRIM(RTRIM([cluster_name])),
		[site_lat] = LTRIM(RTRIM([site_lat])),
		[site_long] = LTRIM(RTRIM([site_long])),
		[location] = LTRIM(RTRIM([location])),
		[site_address] = LTRIM(RTRIM([site_address])),
		[site_type] = LTRIM(RTRIM([site_type])),
		[site_mode] = LTRIM(RTRIM([site_mode])),
		[country_time_zone_name] = LTRIM(RTRIM([country_time_zone_name])),		
		[gateway_type_name] = LTRIM(RTRIM([gateway_type_name])),
		[cabin_count] = LTRIM(RTRIM([cabin_count])),
		[multi_device_name] = LTRIM(RTRIM([multi_device_name])),
		[site_incharge] = LTRIM(RTRIM([site_incharge])),
		[cabin_a_controller] = LTRIM(RTRIM([cabin_a_controller])),
		[cabin_b_controller] = LTRIM(RTRIM([cabin_b_controller])),		
		[load_share] = LTRIM(RTRIM(load_share)),
		[cabin_a_recti_brand] = LTRIM(RTRIM([cabin_a_recti_brand])),
		[cabin_a_recti_product] = LTRIM(RTRIM([cabin_a_recti_product])),
		[cabin_b_recti_brand] = LTRIM(RTRIM([cabin_b_recti_brand])),
		[cabin_b_recti_product] = LTRIM(RTRIM([cabin_b_recti_product])),
		[cabin_a_battery_type] = LTRIM(RTRIM([cabin_a_battery_type])),
		[cabin_a_battery_brand] = LTRIM(RTRIM([cabin_a_battery_brand])),
		[cabin_a_battery_model] = LTRIM(RTRIM([cabin_a_battery_model])),
		[cabin_b_battery_type] = LTRIM(RTRIM([cabin_b_battery_type])),
		[cabin_b_battery_brand] = LTRIM(RTRIM([cabin_b_battery_brand])),
		[cabin_b_battery_model] = LTRIM(RTRIM([cabin_b_battery_model])),
		[cabin_a_aircon_control] = LTRIM(RTRIM([cabin_a_aircon_control])),
		[cabin_b_aircon_control] = LTRIM(RTRIM([cabin_b_aircon_control])),
		[cabin_a_aircon_monitoring] = LTRIM(RTRIM([cabin_a_aircon_monitoring])),
		[cabin_b_aircon_monitoring] = LTRIM(RTRIM([cabin_b_aircon_monitoring])),
		[fuel_tank_type] = LTRIM(RTRIM([fuel_tank_type])),
		[fuel_tank_length] = LTRIM(RTRIM([fuel_tank_length])),
		[fuel_tank_width] = LTRIM(RTRIM([fuel_tank_width])),
		[fuel_tank_height] = LTRIM(RTRIM([fuel_tank_height])),
		[genset_battery_type] = LTRIM(RTRIM([genset_battery_type])),
		[heat_exchanger_count] = LTRIM(RTRIM([heat_exchanger_count]))

	Where [UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;
       
  --  Delete Empty Rows      
    DELETE FROM [mas].[bulk_site_upload]     
    WHERE [UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id  
		AND [site_name] IS NULL
		AND [site_code] IS NULL
		AND [region_name]IS NULL
		AND [zone_name] IS NULL
		AND [cluster_name] IS NULL
		AND [site_lat] IS NULL
		AND [site_long] IS NULL
		AND [location] IS NULL
		AND [site_address] IS NULL
		AND [site_type] IS NULL
		AND [site_mode] IS NULL
		AND [country_time_zone_name] IS NULL
		AND [gateway_type_name] IS NULL
		AND [cabin_count] IS NULL
		AND [multi_device_name] IS NULL
		AND [site_incharge] IS NULL
		AND [cabin_a_controller] IS NULL
		AND [cabin_b_controller] IS NULL
		AND [load_share] IS NULL
		AND [cabin_a_recti_brand] IS NULL
		AND [cabin_a_recti_product] IS NULL
		AND [cabin_b_recti_brand] IS NULL
		AND [cabin_b_recti_product] IS NULL
		AND [cabin_a_battery_type] IS NULL
		AND [cabin_a_battery_brand] IS NULL
		AND [cabin_a_battery_model] IS NULL
		AND [cabin_b_battery_type] IS NULL
		AND [cabin_b_battery_brand] IS NULL
		AND [cabin_b_battery_model] IS NULL
		AND [cabin_a_aircon_control] IS NULL
		AND [cabin_b_aircon_control] IS NULL
		AND [cabin_a_aircon_monitoring] IS NULL
		AND [cabin_b_aircon_monitoring] IS NULL
		AND [fuel_tank_type] IS NULL
		AND [fuel_tank_length] IS NULL
		AND [fuel_tank_width] IS NULL
		AND [fuel_tank_height] IS NULL
		AND [genset_battery_type] IS NULL
		AND [heat_exchanger_count] IS NULL;


-- Checking Mandatory fields column for site .  
     UPDATE [mas].bulk_site_upload  SET ValidateMessage = (
                 CASE    
                     WHEN ISNULL([site_name],'') = ''    
                         THEN 'Site Name is mandatory.'    
           
                     WHEN ISNULL([site_code],'') = ''    
                         THEN 'Site Code is mandatory.' 
						 
					 WHEN ISNULL([region_name],'') = ''    
                         THEN 'Region Name is mandatory.' 

					 WHEN ISNULL([zone_name],'') = ''    
                         THEN 'Zone Name is mandatory.' 

					 WHEN ISNULL([cluster_name],'') = ''    
                         THEN 'Cluster Name is mandatory.' 
						 
					 WHEN ISNULL([site_lat],'') = ''    
                         THEN 'Latitude is mandatory.' 

					 WHEN ISNULL([site_long],'') = ''    
                         THEN 'Longitutde is mandatory.' 

					 WHEN ISNULL([location],'') = ''    
                         THEN 'Location is mandatory.' 					            
                       
                     WHEN ISNULL([site_type],'') = ''    
						 THEN 'Site Type is mandatory.' 

					 WHEN ISNULL([site_mode],'') = ''    
						 THEN 'Site Mode is mandatory.' 
					   
					 WHEN ISNULL([country_time_zone_name],'') = ''    
                         THEN 'Country Time Zone is mandatory.' 
						 
                     WHEN ISNULL([gateway_type_name],'') = ''    
                         THEN 'Gateway Type is mandatory.'  
						 
					 WHEN ISNULL([cabin_count],'') = ''    
                         THEN 'Cabin Count is mandatory.'  
					  
					 WHEN ISNULL([multi_device_name],'') =''
						 THEN 'Devices is mandatory.'

					 WHEN ISNULL([cabin_a_controller],'') = ''    
                         THEN 'Controller Name A is mandatory.'  

		     		 WHEN ISNULL([load_share],'') = ''
						THEN 'Load Share is mandatory.'				 

                   END   
				   ) 
    Where [UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id AND ValidateMessage IS NULL;  
	

	

	--UPDATE mas.bulk_site_upload SET site_incharge = (
	--	CASE
	--		WHEN ISNULL([site_incharge],'') = ''
	--			THEN 'Administrator One'
	--		ELSE site_incharge
	--	END
	--)
	--Where [UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;

		
	
	

 -- Checking other field data type based data in column         
 
 UPDATE temp SET temp.ValidateMessage = ( CASE                  
		 WHEN (site_name) IS NOT NULL AND (LEN(site_name)) > 24    
			THEN 'Max length exceeds in Site Name.'

		WHEN (site_code) IS NOT NULL AND (LEN(site_code)) > 10    
			THEN 'Max length exceeds in Site Code.'

		WHEN (region_name) IS NOT NULL AND (LEN(region_name)) > 30    
			THEN 'Max length exceeds in Region Name.'
			
		WHEN (zone_name) IS NOT NULL AND (LEN(zone_name)) > 30    
			THEN 'Max length exceeds in Zone Name.'
			
		WHEN (cluster_name) IS NOT NULL AND (LEN(cluster_name)) > 30    
			THEN 'Max length exceeds in Cluster Name.'

		WHEN (site_lat) IS NOT NULL AND (LEN(site_lat)) > 24    
			THEN 'Max length exceeds in Site Latitude.'

		WHEN (site_long) IS NOT NULL AND (LEN(site_long)) > 24    
			THEN 'Max length exceeds in Site Longitude.'
		
		WHEN (location) IS NOT NULL AND (LEN(location)) > 40    
			THEN 'Max length exceeds in Location.'

		WHEN (site_address) IS NOT NULL AND (LEN(site_address)) > 350    
			THEN 'Max length exceeds in Site Address.'
			
		WHEN (site_type) IS NOT NULL AND (LEN(site_type)) > 6    
			THEN 'Max length exceeds in Site Type.'
			
		WHEN (site_mode) IS NOT NULL AND (LEN(site_mode)) > 8    
			THEN 'Max length exceeds in Site Mode.'
			
		WHEN (country_time_zone_name) IS NOT NULL AND (LEN(country_time_zone_name)) > 40    
			THEN 'Max length exceeds in Country Time Zone.'
			
		WHEN (gateway_type_name) IS NOT NULL AND (LEN(gateway_type_name)) > 17    
			THEN 'Max length exceeds in Gateway Type.'
			
		WHEN (LEN(cabin_count) = 1 AND cabin_count NOT BETWEEN 1 AND 2) OR cabin_count NOT BETWEEN 1 AND 2
			THEN 'Invalid Cabin Count.'

		WHEN (cabin_a_controller) IS NOT NULL AND (LEN(cabin_a_controller)) > 6   
			THEN 'Max length exceeds in Cabin A Controller.'

		WHEN (LEN(load_share) > 3 AND load_share NOT BETWEEN 1 AND 100) OR load_share NOT BETWEEN 1 AND 100
			THEN 'Invalid Load Share.'

      END)    
       From [mas].[bulk_site_upload] as temp    
       Where temp.ValidateMessage IS NULL    
       AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id AND temp.ValidateMessage IS NULL;      
   
   -- Check duplicate records in portal users 

      UPDATE temp SET temp.ValidateMessage ='Duplicate Record(s) are avaliable in the excel sheet.'    
		 from [mas].[bulk_site_upload] as temp    
		 Where temp.[UploadBy] = @user_id  and temp.Upl_Unique_Id = @Upl_Unique_Id           
         AND temp.ValidateMessage IS NULL 
		
         AND EXISTS (    
                SELECT t.site_name,t.site_code,t.region_name,t.zone_name,t.cluster_name,t.site_lat,t.site_long,t.location,t.site_address,t.site_type,t.site_mode,
				t.country_time_zone_name,t.gateway_type_name,t.cabin_count,t.multi_device_name,t.site_incharge,t.cabin_a_controller,t.cabin_b_controller,t.load_share,
				t.cabin_a_recti_brand,t.cabin_a_recti_product,t.cabin_b_recti_brand,t.cabin_b_recti_product,t.cabin_a_battery_type,t.cabin_a_battery_brand,t.cabin_a_battery_model,
				t.cabin_b_battery_type,t.cabin_b_battery_brand, t.cabin_b_battery_model,t.cabin_a_aircon_control,t.cabin_b_aircon_control,t.cabin_a_aircon_monitoring,t.cabin_b_aircon_monitoring,t.fuel_tank_type,t.fuel_tank_length,
				t.fuel_tank_width,t.fuel_tank_height,t.genset_battery_type,t.heat_exchanger_count
                FROM [mas].[bulk_site_upload] t WHERE t.UploadBy = temp.UploadBy  and t.Upl_Unique_Id = @Upl_Unique_Id  
					
                    AND t.ValidateMessage IS NULL    
                    AND ISNULL(t.site_name,'') = ISNULL(temp.site_name,'')
					AND ISNULL(t.site_code,'') = ISNULL(temp.site_code,'')
					AND ISNULL(t.region_name,'') = ISNULL(temp.region_name,'')
					AND ISNULL(t.zone_name,'') = ISNULL(temp.zone_name,'')
					AND ISNULL(t.cluster_name,'') = ISNULL(temp.cluster_name,'')
					AND ISNULL(t.site_lat,'') = ISNULL(temp.site_lat,'')
					AND ISNULL(t.site_long,'') = ISNULL(temp.site_long,'')
					AND ISNULL(t.location, '') = ISNULL(temp.location, '')
					AND ISNULL(t.site_address,'') = ISNULL(temp.site_address,'')
					AND ISNULL(t.site_type,'') = ISNULL(temp.site_type,'')
					AND ISNULL(t.site_mode,'') = ISNULL(temp.site_mode,'')
					AND ISNULL(t.country_time_zone_name,'') = ISNULL(temp.country_time_zone_name,'')
					AND ISNULL(t.gateway_type_name,'') = ISNULL(temp.gateway_type_name,'')
					AND ISNULL(t.cabin_count, '') = ISNULL(temp.cabin_count, '')
					AND ISNULL(t.multi_device_name,'') = ISNULL(temp.multi_device_name,'')
					AND ISNULL(t.site_incharge,'') = ISNULL(temp.site_incharge,'')
					AND ISNULL(t.cabin_a_controller,'') = ISNULL(temp.cabin_a_controller,'')
					AND ISNULL(t.cabin_b_controller,'') = ISNULL(temp.cabin_b_controller,'')
					AND ISNULL(t.load_share,'') = ISNULL(temp.load_share,'')
					AND ISNULL(t.cabin_a_recti_brand,'') = ISNULL(temp.cabin_a_recti_brand,'')
					AND ISNULL(t.cabin_a_recti_product,'') = ISNULL(temp.cabin_a_recti_product,'')
					AND ISNULL(t.cabin_b_recti_brand,'') = ISNULL(temp.cabin_b_recti_brand,'')
					AND ISNULL(t.cabin_b_recti_product,'') = ISNULL(temp.cabin_b_recti_product,'')
					AND ISNULL(t.cabin_a_battery_type,'') = ISNULL(temp.cabin_a_battery_type,'')
					AND ISNULL(t.cabin_a_battery_brand,'') = ISNULL(temp.cabin_a_battery_brand,'')
					AND ISNULL(t.cabin_a_battery_model,'') = ISNULL(temp.cabin_a_battery_model,'')
					AND ISNULL(t.cabin_b_battery_type,'') = ISNULL(temp.cabin_b_battery_type,'')
					AND ISNULL(t.cabin_b_battery_brand,'') = ISNULL(temp.cabin_b_battery_brand,'')
					AND ISNULL(t.cabin_b_battery_model,'') = ISNULL(temp.cabin_b_battery_model,'')
					AND ISNULL(t.cabin_a_aircon_control,'') = ISNULL(temp.cabin_a_aircon_control,'')
					AND ISNULL(t.cabin_b_aircon_control,'') = ISNULL(temp.cabin_b_aircon_control,'')
					AND ISNULL(t.cabin_a_aircon_monitoring,'') = ISNULL(temp.cabin_a_aircon_monitoring,'')
					AND ISNULL(t.cabin_b_aircon_monitoring,'') = ISNULL(temp.cabin_b_aircon_monitoring,'')
					AND ISNULL(t.fuel_tank_type,'') = ISNULL(temp.fuel_tank_type,'')
					AND ISNULL(t.fuel_tank_length,'') = ISNULL(temp.fuel_tank_length,'')
					AND ISNULL(t.fuel_tank_width,'') = ISNULL(temp.fuel_tank_width,'')
					AND ISNULL(t.fuel_tank_height,'') = ISNULL(temp.fuel_tank_height,'')
					AND ISNULL(t.genset_battery_type,'') = ISNULL(temp.genset_battery_type,'')
					AND ISNULL(t.heat_exchanger_count,'') = ISNULL(temp.heat_exchanger_count,'')
					
                GROUP BY t.site_name,t.site_code,t.region_name,t.zone_name,t.cluster_name,t.site_lat,t.site_long,t.location,t.site_address,t.site_type,t.site_mode,
				t.country_time_zone_name,t.gateway_type_name,t.cabin_count,t.multi_device_name,t.site_incharge,t.cabin_a_controller,t.cabin_b_controller,t.load_share,
				t.cabin_a_recti_brand,t.cabin_a_recti_product,t.cabin_b_recti_brand,t.cabin_b_recti_product,t.cabin_a_battery_type,t.cabin_a_battery_brand,t.cabin_a_battery_model,
				t.cabin_b_battery_type,t.cabin_b_battery_brand, t.cabin_b_battery_model,t.cabin_a_aircon_control,t.cabin_b_aircon_control,t.cabin_a_aircon_monitoring,t.cabin_b_aircon_monitoring,t.fuel_tank_type,t.fuel_tank_length,
				t.fuel_tank_width,t.fuel_tank_height,t.genset_battery_type,t.heat_exchanger_count HAVING COUNT (*) > 1); ;
				


  Declare @tmptblSiteIncharge varchar(200);

  DROP TABLE IF EXISTS #@tmptblSiteIncharge;
          
   UPDATE temp SET temp.ValidateMessage ='Duplicate Records in Site Name.'    
   from [mas].[bulk_site_upload] as temp    
   Where temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id            
   AND temp.ValidateMessage IS NULL    
   AND EXISTS (    
		SELECT t.site_name    
		FROM [mas].[bulk_site_upload] t    
		WHERE t.UploadBy = temp.UploadBy                         
        AND t.ValidateMessage IS NULL    
        AND ISNULL(t.site_name,'') = ISNULL(temp.site_name,'')    
        GROUP BY t.site_name HAVING COUNT (t.site_name) > 1); 
		
	UPDATE temp SET temp.ValidateMessage ='Duplicate Records in Site Code.'    
   from [mas].[bulk_site_upload] as temp    
   Where temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id            
   AND temp.ValidateMessage IS NULL    
   AND EXISTS (    
		SELECT t.site_code    
		FROM [mas].[bulk_site_upload] t    
		WHERE t.UploadBy = temp.UploadBy                         
        AND t.ValidateMessage IS NULL    
        AND ISNULL(t.site_code,'') = ISNULL(temp.site_code,'')    
        GROUP BY t.site_code HAVING COUNT (t.site_code) > 1);  
    
   UPDATE temp SET temp.ValidateMessage = 'Invalid Region Name.'    
  from [mas].[bulk_site_upload] as temp    
       WHERE NOT EXISTS (    
                SELECT r.region_id FROM [mas].[region_info] as r    
                WHERE r.is_deleted = 0    
                 AND Lower(r.region_id) = Lower(temp.ref_region))    
         AND temp.ref_region IS NOT NULL    
   AND temp.ValidateMessage IS NULL    
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;


   UPDATE temp SET temp.ValidateMessage = 'Invalid Zone Name.'    
  from [mas].[bulk_site_upload] as temp    
       WHERE NOT EXISTS (    
                SELECT z.zone_id FROM [mas].[zone_info] as z    
                WHERE z.is_deleted = 0    
                 AND Lower(z.zone_id) = Lower(temp.ref_zone))    
         AND temp.ref_zone IS NOT NULL    
   AND temp.ValidateMessage IS NULL    
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id ;  
    
  UPDATE temp SET temp.ValidateMessage = 'Invalid Cluster Name.'    
  from [mas].[bulk_site_upload] as temp    
       WHERE NOT EXISTS (    
                SELECT ur.cluster_id FROM [mas].[cluster_info] as ur    
                WHERE ur.is_deleted = 0    
                 AND Lower(ur.cluster_name) = Lower(temp.ref_cluster))    
         AND temp.ref_cluster IS NOT NULL    
   AND temp.ValidateMessage IS NULL    
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id ;   
    
 
      
--select * from mas.gateway_type
	   UPDATE temp SET temp.ValidateMessage = 'Invalid Gateway Type.'    
  from [mas].[bulk_site_upload] as temp    
       WHERE NOT EXISTS (    
                SELECT g.gateway_type_id FROM [mas].[gateway_type] as g    
                WHERE g.is_deleted = 0    
                 AND Lower(g.gateway_type) = Lower(temp.gateway_type_name))    
         AND temp.gateway_type_name IS NOT NULL    
    AND temp.ValidateMessage IS NULL    
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id   ;

   --select * from mas.site_mode
	   UPDATE temp SET temp.ValidateMessage = 'Invalid Site Type.'    
  from [mas].[bulk_site_upload] as temp    
       WHERE NOT EXISTS (    
                SELECT  sty.site_type_id FROM [mas].[site_type] as sty    
                WHERE  sty.is_deleted = 0    
                 AND Lower(sty.site_type_id ) = Lower(temp.ref_site_type))    
         AND temp.ref_site_type IS NOT NULL    
   
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id; 
   
    UPDATE temp SET temp.ValidateMessage = 'Invalid Site Mode.'    
  from [mas].[bulk_site_upload] as temp    
       WHERE NOT EXISTS (    
                SELECT  sm.site_mode_id	 FROM [mas].[site_mode] as sm    
                WHERE  sm.is_deleted = 0    
                 AND Lower(sm.site_mode_id ) = Lower(temp.ref_site_mode))    
         AND temp.ref_site_mode IS NOT NULL    
    
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id ;


    UPDATE temp SET temp.ValidateMessage = 'Invalid Country Time Zone.'    
	from [mas].[bulk_site_upload] as temp    
       WHERE NOT EXISTS (    
                SELECT  stz.country_time_zone_id FROM [mas].[country_time_zone_info] as stz   
                WHERE  stz.is_deleted = 0    
                 AND Lower(stz.country_time_zone_name) = Lower(temp.country_time_zone_name))    
         AND temp.country_time_zone_name IS NOT NULL    
   
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;
   
   UPDATE temp
	SET temp.ValidateMessage = (
		CASE
			WHEN LOWER(LTRIM(RTRIM(temp.gateway_type_name))) = LOWER(LTRIM(RTRIM('RMS - BASIC'))) AND EXISTS (
				SELECT value
				FROM STRING_SPLIT(temp.multi_device_name, ',') s
				WHERE NOT EXISTS (
					SELECT 1
					FROM @tblBasic b
					WHERE LOWER(LTRIM(RTRIM(b.site_device_name))) = LOWER(LTRIM(RTRIM(s.value)))
				)
			) THEN 'Invalid Device Name for RMS - BASIC.'

			WHEN LOWER(LTRIM(RTRIM(temp.gateway_type_name))) = LOWER(LTRIM(RTRIM('RMS - MINI'))) AND EXISTS (
				SELECT value
				FROM STRING_SPLIT(temp.multi_device_name, ',') s
				WHERE NOT EXISTS (
					SELECT 1
					FROM @tblMini m
					WHERE LOWER(LTRIM(RTRIM(m.site_device_name))) = LOWER(LTRIM(RTRIM(s.value)))
				)
			) THEN 'Invalid Device Name for RMS - MINI.'

			WHEN LOWER(LTRIM(RTRIM(temp.gateway_type_name))) = LOWER(LTRIM(RTRIM('RMS - FULL FLEDGE'))) AND EXISTS (
				SELECT value
				FROM STRING_SPLIT(temp.multi_device_name, ',') s
				WHERE NOT EXISTS (
					SELECT 1
					FROM [mas].[site_device_type] f
					WHERE LOWER(LTRIM(RTRIM(f.site_device_name))) = LOWER(LTRIM(RTRIM(s.value)))
					  AND f.is_deleted = 0
				)
			) THEN 'Invalid Device Name for RMS - FULL FLEDGE.'
		END
	)
	FROM [mas].[bulk_site_upload] temp
	WHERE temp.Upl_Unique_Id = @Upl_Unique_Id
	  AND temp.UploadBy = @user_id
	  AND temp.ValidateMessage IS NULL;

	  -- Add validation message if controller names are invalid
		UPDATE temp
		SET temp.ValidateMessage = 
			CASE
				WHEN NOT EXISTS (
					SELECT 1
					FROM [ems_shared].[mas].[site_controller_type] ct
					WHERE ct.is_deleted = 0
					  AND LOWER(ct.controller_type) = LOWER(temp.cabin_a_controller)
					  AND ct.cabin_type = 'Cabin A'
				) AND ISNULL(temp.cabin_a_controller, '') <> '' AND temp.[cabin_count] in (1,2)
				THEN 'Invalid Cabin A Controller.'

				WHEN NOT EXISTS (
					SELECT 1
					FROM [ems_shared].[mas].[site_controller_type] ct
					WHERE ct.is_deleted = 0
					  AND LOWER(ct.controller_type) = LOWER(temp.cabin_b_controller)
					  AND ct.cabin_type = 'Cabin B'
				) AND ISNULL(temp.cabin_b_controller, '') <> '' AND temp.[cabin_count] = 2
				THEN 'Invalid Cabin B Controller.'
        
				ELSE temp.ValidateMessage
			END
		FROM [mas].[bulk_site_upload] temp
		WHERE temp.Upl_Unique_Id = @Upl_Unique_Id
		  AND temp.UploadBy = @user_id
		  AND temp.ValidateMessage IS NULL;

	IF EXISTS (SELECT 1 FROM [mas].[bulk_site_upload] WHERE UploadBy = @user_id AND Upl_Unique_Id = @Upl_Unique_Id AND ValidateMessage IS NULL 
		AND LOWER(LTRIM(RTRIM(gateway_type_name))) = LOWER(LTRIM(RTRIM('RMS - BASIC'))))
	BEGIN	
		
		UPDATE temp SET temp.cabin_a_controller = 
			CASE 
				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Rectifier') 
					THEN 'M2000'	
			END
		FROM mas.bulk_site_upload temp
		WHERE temp.Upl_Unique_Id = @Upl_Unique_Id AND temp.UploadBy = @user_id AND temp.ValidateMessage IS NULL AND LOWER(LTRIM(RTRIM(temp.gateway_type_name))) = LOWER(LTRIM(RTRIM('RMS - BASIC')));

	END


	IF EXISTS (SELECT 1 FROM [mas].[bulk_site_upload] WHERE UploadBy = @user_id AND Upl_Unique_Id = @Upl_Unique_Id AND ValidateMessage IS NULL 
		AND LOWER(LTRIM(RTRIM(gateway_type_name))) = LOWER(LTRIM(RTRIM('RMS - MINI'))))
	BEGIN	
		UPDATE temp  SET temp.ValidateMessage = (
			CASE 				

				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Heat Exchanger') 
					AND (LEN(heat_exchanger_count) = 1 AND heat_exchanger_count NOT BETWEEN 1 AND 2) OR heat_exchanger_count NOT BETWEEN 1 AND 2
					THEN 'Invalid Heat Exchanger Count. Must be 1 or 2.'
			
			END			
		)
		FROM mas.bulk_site_upload temp
		WHERE temp.Upl_Unique_Id = @Upl_Unique_Id AND temp.UploadBy = @user_id AND temp.ValidateMessage IS NULL AND LOWER(LTRIM(RTRIM(temp.gateway_type_name))) = LOWER(LTRIM(RTRIM('RMS - MINI')));


		UPDATE temp SET temp.cabin_a_battery_type = 
			CASE 
				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Battery') 
					THEN 'Lithium - Modbus RTU'	
			END
		FROM mas.bulk_site_upload temp
		WHERE temp.Upl_Unique_Id = @Upl_Unique_Id AND temp.UploadBy = @user_id AND temp.ValidateMessage IS NULL AND LOWER(LTRIM(RTRIM(temp.gateway_type_name))) = LOWER(LTRIM(RTRIM('RMS - MINI')));

		UPDATE temp SET temp.cabin_a_controller = 
			CASE 
				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Rectifier') 
					THEN 'M2000'	
			END
		FROM mas.bulk_site_upload temp
		WHERE temp.Upl_Unique_Id = @Upl_Unique_Id AND temp.UploadBy = @user_id AND temp.ValidateMessage IS NULL AND LOWER(LTRIM(RTRIM(temp.gateway_type_name))) = LOWER(LTRIM(RTRIM('RMS - MINI')));

	END

	IF EXISTS (SELECT 1 FROM [mas].[bulk_site_upload] WHERE UploadBy = @user_id AND Upl_Unique_Id = @Upl_Unique_Id AND ValidateMessage IS NULL 
		AND LOWER(LTRIM(RTRIM(gateway_type_name))) = LOWER(LTRIM(RTRIM('RMS - FULL FLEDGE'))))
	BEGIN	
		
		UPDATE temp  SET temp.ValidateMessage = (
			CASE 				
				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Battery')  AND ISNULL(temp.[cabin_a_battery_type],'') = '' AND temp.[cabin_count] in (1,2)
					THEN 'Cabin A Battery Type is mandatory.'
					
				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Battery') 
					AND ISNULL(temp.[cabin_a_battery_type],'') <> '' AND temp.[cabin_count] in (1,2) 
					AND NOT EXISTS (SELECT 1 FROM @Battery_type bt where LOWER(LTRIM(RTRIM(bt.battery_type))) = LOWER(LTRIM(RTRIM(temp.cabin_a_battery_type))))
						THEN 'Invalid Cabin A Battery Type.'

				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Battery')  AND ISNULL(temp.[cabin_b_battery_type],'') = '' AND [cabin_count] = 2
					THEN 'Cabin B Battery Type is mandatory.'
					
				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Battery') 
					AND ISNULL(temp.[cabin_a_battery_type],'') <> '' AND temp.[cabin_count] in (2) 
					AND NOT EXISTS (SELECT 1 FROM @Battery_type bt where LOWER(LTRIM(RTRIM(bt.battery_type))) = LOWER(LTRIM(RTRIM(temp.cabin_a_battery_type))))
						THEN 'Invalid Cabin B Battery Type.'
				
				WHEN ISNULL(temp.[cabin_a_aircon_control], '') = '' AND temp.[cabin_count] in (1,2)
					THEN 'Cabin A Aircon Control mandatory.'

				WHEN ISNULL(temp.[cabin_b_aircon_control], '') = '' AND temp.[cabin_count] = 2
					THEN 'Cabin B Aircon Control mandatory.'

				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Aircon')  AND ISNULL(temp.[cabin_a_aircon_monitoring],'') = '' AND temp.[cabin_count] in (1,2)
					THEN 'Cabin A Aircon Monitoring is mandatory.'

				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Aircon')  AND ISNULL(temp.[cabin_b_aircon_monitoring],'') = '' AND temp.[cabin_count] = 2
					THEN 'Cabin B Aircon Monitoring is mandatory.'				

				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Fuel Sensor') AND ISNULL(temp.[fuel_tank_type],'') = ''
					THEN 'Fuel Tank Type is mandatory.'

				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Fuel Sensor') AND ISNULL(temp.fuel_tank_type,'') <> ''
					AND NOT EXISTS (SELECT 1 FROM @tbl_fuel_tank_type ftt where LOWER(LTRIM(RTRIM(ftt.site_fuel_tank_type_name))) = LOWER(LTRIM(RTRIM(temp.fuel_tank_type))))
						THEN 'Invalid Fuel Tank Type.'
				
				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Fuel Sensor') AND ISNULL(temp.[fuel_tank_type],'') = 'Cyclinder' AND (ISNULL(temp.[fuel_tank_length],'') = '' OR ISNULL([fuel_tank_width],'') = '')
					THEN 'Fuel Tank Length/Width is mandatory.'
					
				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Fuel Sensor') AND ISNULL(temp.[fuel_tank_type],'') = 'Square' AND ISNULL(temp.[fuel_tank_length],'') = ''  
					THEN 'Fuel Tank Length is mandatory.'
					
				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Fuel Sensor') AND ISNULL(temp.[fuel_tank_type],'') = 'Rectangular' AND (ISNULL(temp.[fuel_tank_length],'') = '' OR ISNULL([fuel_tank_width],'') = '' OR ISNULL([fuel_tank_height],'') = '')
					THEN 'Fuel Tank Length/Width/Height is mandatory.'

				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Genset Battery') AND ISNULL(temp.[genset_battery_type],'') = ''
					THEN 'Genset Battery Type is mandatory.'

				WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Genset Battery') AND ISNULL(temp.[genset_battery_type],'') <> ''
					AND NOT EXISTS (SELECT 1 FROM @Genset_battery_type gbt where LOWER(LTRIM(RTRIM(gbt.Genset_battery_type_name))) = LOWER(LTRIM(RTRIM(temp.genset_battery_type))))
						THEN 'Invalid Genset Battery Type.'

			END			
		)
		FROM mas.bulk_site_upload temp
		WHERE temp.Upl_Unique_Id = @Upl_Unique_Id AND temp.UploadBy = @user_id AND temp.ValidateMessage IS NULL AND LOWER(LTRIM(RTRIM(temp.gateway_type_name))) = LOWER(LTRIM(RTRIM('RMS - FULL FLEDGE')));

		UPDATE temp
		SET temp.fuel_tank_capacity = (
			CASE
				WHEN NOT EXISTS (SELECT 1 FROM STRING_SPLIT(temp.multi_device_name, ',') AS s WHERE LTRIM(RTRIM(s.value)) = 'Fuel Sensor') THEN 0
				
				WHEN temp.fuel_tank_type = 'Cylinder' THEN											-- π x (r x r) x L
					(
						PI() * POWER((CAST(temp.fuel_tank_width AS DECIMAL(18,6)) / 2), 2)
						* CAST(temp.fuel_tank_length AS DECIMAL(18,6))
					) / POWER(10,6)
				
				WHEN temp.fuel_tank_type = 'Square' THEN											-- L x L x L
					(POWER(CAST(temp.fuel_tank_length AS DECIMAL(18,6)), 3)) / POWER(10,6)
				
				WHEN temp.fuel_tank_type = 'Rectangular' THEN										-- L × W × H
					(CAST(temp.fuel_tank_length AS DECIMAL(18,6)) *
					 CAST(temp.fuel_tank_width AS DECIMAL(18,6)) *
					 CAST(temp.fuel_tank_height AS DECIMAL(18,6))) / POWER(10,6)
				ELSE 0
			END
		)
		FROM [mas].[bulk_site_upload] temp
		WHERE temp.Upl_Unique_Id = @Upl_Unique_Id
		  AND temp.UploadBy = @user_id
		  AND temp.ValidateMessage IS NULL AND LOWER(LTRIM(RTRIM(temp.gateway_type_name))) = LOWER(LTRIM(RTRIM('RMS - FULL FLEDGE')));		

	END
     
     
    UPDATE temp SET temp.ref_region = ri.region_id                                                                  
   from [mas].[bulk_site_upload] as temp    
   Join  [mas].[region_info] ri On Lower(ri.region_name) =  Lower(temp.region_name)    
   Where temp.[region_name] IS NOT NULL         
   AND ri.is_deleted = 0
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;

   
   UPDATE temp
	SET temp.ValidateMessage = 'Invalid Zone Name. No such zone exists under the selected region.'
	FROM [mas].[bulk_site_upload] temp
	WHERE temp.UploadBy = @user_id
	  AND temp.Upl_Unique_Id = @Upl_Unique_Id
	  AND temp.zone_name IS NOT NULL
	  AND NOT EXISTS (
		  SELECT 1
		  FROM [mas].[zone_info] zi
		  WHERE zi.ref_region = temp.ref_region
			AND LOWER(zi.zone_name) = LOWER(temp.zone_name)
			AND zi.is_deleted = 0
	  )
	  AND temp.ValidateMessage IS NULL;

   UPDATE temp SET temp.ref_zone = zi.zone_id                                                                 
   from [mas].[bulk_site_upload] as temp    
   Join [mas].[zone_info] zi On Lower(zi.zone_name) =  Lower(temp.zone_name) AND zi.ref_region = temp.ref_region  
   Where temp.[zone_name] IS NOT NULL AND temp.[ref_region] IS NOT NULL      
   AND zi.is_deleted = 0
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;

 UPDATE temp
	SET temp.ValidateMessage = 'Invalid Cluster Name. No such cluster exists under the selected region and zone.'
	FROM [mas].[bulk_site_upload] temp
	WHERE temp.UploadBy = @user_id
	  AND temp.Upl_Unique_Id = @Upl_Unique_Id
	  AND temp.cluster_name IS NOT NULL
	  AND NOT EXISTS (
		  SELECT 1
		  FROM [mas].[cluster_info] ci
		  WHERE ci.ref_region = temp.ref_region
			AND ci.ref_zone = temp.ref_zone
			AND LOWER(ci.cluster_name) = LOWER(temp.cluster_name)
			AND ci.is_deleted = 0
	  )
	  AND temp.ValidateMessage IS NULL;

   UPDATE temp SET temp.ref_cluster = ci.cluster_id                                                               
   from [mas].[bulk_site_upload] as temp    
   Join [mas].[cluster_info] ci On Lower(ci.cluster_name) =  Lower(temp.cluster_name) AND ci.ref_region = temp.ref_region AND ci.ref_zone = temp.ref_zone
   Where temp.cluster_name IS NOT NULL AND temp.[ref_region] IS NOT NULL AND temp.[ref_zone] IS NOT NULL   
   AND ci.is_deleted = 0
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id; 

  --select * from mas.bulk_site_upload
   --select * from mas.[site_type]
 
   UPDATE temp SET temp.ref_gateway_id = gt.gateway_type_id                                                                
   from [mas].[bulk_site_upload] as temp    
   Join  [mas].[gateway_type] gt On Lower(gt.gateway_type) =  Lower(temp.gateway_type_name)    
   Where temp.gateway_type_name IS NOT NULL         
   AND gt.is_deleted = 0
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;


   UPDATE temp SET temp.ref_site_mode = si.site_mode_id                                                                  
   from [mas].[bulk_site_upload] as temp    
   Join  [mas].[site_mode] si On Lower(si.site_mode) =  Lower(temp.site_mode)    
   Where temp.site_mode IS NOT NULL 
   AND si.is_deleted = 0
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;


   UPDATE temp SET temp.ref_site_type = si.site_type_id                                                                  
   from [mas].[bulk_site_upload] as temp    
   Join  [mas].[site_type] si On Lower(si.site_type) =  Lower(temp.site_type)    
   Where temp.[site_type] IS NOT NULL          
   AND si.is_deleted = 0
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;
  
   UPDATE temp SET temp.country_time_zone_id = si.country_time_zone_id                                                                  
   from [mas].[bulk_site_upload] as temp    
   Join  [mas].[country_time_zone_info] si On Lower(si.country_time_zone_name) =  Lower(temp.country_time_zone_name)    
   Where temp.country_time_zone_name IS NOT NULL          
   AND si.is_deleted = 0
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;

    select s_no as user_id,concat(user_first_name,' ' ,user_last_name) as user_name INTO #@tmptblSiteIncharge from [mas].[user_info] as ui with(nolock)  
	Where ISNULL(ui.is_deleted,0) = 0 and device_id = 0;

   UPDATE temp
   SET temp.ref_site_incharge = tmpsi.user_id
   from [mas].[bulk_site_upload] as temp
   join #@tmptblSiteIncharge tmpsi ON LOWER(tmpsi.user_name) = LOWER(temp.site_incharge)
   Where temp.site_incharge IS NOT NULL
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;  

	UPDATE temp 
	SET temp.site_device_id = (
		SELECT STRING_AGG(sdi.site_device_id, ',')
		FROM [mas].[site_device_type] sdi
		WHERE LOWER(sdi.site_device_name) IN (
			SELECT value
			FROM STRING_SPLIT(temp.multi_device_name, ',')
		)
			AND sdi.is_deleted = 0
	    )
	FROM [mas].[bulk_site_upload] AS temp
	WHERE temp.multi_device_name IS NOT NULL
	AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;
     
	UPDATE temp
	SET temp.ref_controllers_id = (
		SELECT STRING_AGG(controller_type_id, ',')
		FROM (
			SELECT ct.controller_type_id
			FROM [ems_shared].[mas].[site_controller_type] ct
			WHERE ct.is_deleted = 0
			  AND (
				  (ct.cabin_type = 'Cabin A' AND LOWER(LTRIM(RTRIM(ct.controller_type))) = LOWER(LTRIM(RTRIM(temp.cabin_a_controller))))
				  OR
				  (ct.cabin_type = 'Cabin B' AND LOWER(LTRIM(RTRIM(ct.controller_type))) = LOWER(LTRIM(RTRIM(temp.cabin_b_controller))))
			  )
		) AS matched_ids
	)
	FROM [mas].[bulk_site_upload] temp
	WHERE Upl_Unique_Id = @Upl_Unique_Id
	  AND temp.UploadBy = @user_id;

	UPDATE temp
	SET 
		temp.cabin_a_ref_battery_type = (
			SELECT TOP 1 bt.battery_type_id
			FROM [ems_shared].[mas].[battery_type] bt
			WHERE bt.is_deleted = 0
			  AND LOWER(bt.battery_type) = LOWER(temp.cabin_a_battery_type)
		),
		temp.cabin_b_ref_battery_type = (
			SELECT TOP 1 bt.battery_type_id
			FROM [ems_shared].[mas].[battery_type] bt
			WHERE bt.is_deleted = 0
			  AND LOWER(bt.battery_type) = LOWER(temp.cabin_b_battery_type)
		)
	FROM [mas].[bulk_site_upload] temp
	WHERE temp.Upl_Unique_Id = @Upl_Unique_Id
	  AND temp.UploadBy = @user_id
	  AND temp.ValidateMessage IS NULL;

	UPDATE temp
	SET 
		temp.ref_fuel_tank_type = (
			SELECT TOP 1 sft.site_fuel_tank_type_id
			FROM [ems_shared].[mas].[site_fuel_tank_type] sft
			WHERE sft.is_deleted = 0
			  AND LOWER(sft.site_fuel_tank_type_name) = LOWER(temp.fuel_tank_type)
		)
	FROM [mas].[bulk_site_upload] temp
	WHERE temp.Upl_Unique_Id = @Upl_Unique_Id
	  AND temp.UploadBy = @user_id
	  AND temp.ValidateMessage IS NULL;

	UPDATE temp
	SET 
		temp.ref_genset_battery_type = (
			SELECT TOP 1 gbt.Genset_battery_type_id
			FROM @Genset_battery_type gbt
			WHERE LOWER(gbt.Genset_battery_type_name) = LOWER(temp.genset_battery_type)
		)
	FROM [mas].[bulk_site_upload] temp
	WHERE temp.Upl_Unique_Id = @Upl_Unique_Id
	  AND temp.UploadBy = @user_id
	  AND temp.ValidateMessage IS NULL;

 ---- If Already Exists Check    
    
  UPDATE temp SET temp.IsStatus = 2,
  temp.ValidateMessage = 'Site Name Already Exists.'    
   from [mas].[bulk_site_upload] as temp    
       WHERE EXISTS (    
                SELECT * FROM [mas].[site_info] tmp    
                 WHERE tmp.site_name = temp.site_name and tmp.is_deleted=0)             
         AND temp.ValidateMessage IS NULL    
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;    
    
  UPDATE temp SET temp.IsStatus = 2,
  temp.ValidateMessage = 'Site '+ temp.site_code+' Site Code Already Exists.'    
   from [mas].[bulk_site_upload] as temp    
       WHERE EXISTS (    
                SELECT * FROM [mas].[site_info] tmp    
                 WHERE tmp.is_deleted = 0    
                 AND (tmp.site_short_name) = temp.site_code and tmp.is_deleted=0)             
         AND temp.ValidateMessage IS NULL    
		 AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;    
            
             END;   -- END IF         	  

    UPDATE temp SET temp.IsStatus = 0 from [mas].[bulk_site_upload] as temp    
   Where temp.ValidateMessage IS NOT NULL    
   And temp.IsStatus != 2    
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;    
    
--===========Validation Logic End Here =================

	DECLARE @tblTmpsite VARCHAR(50), @tblTmpExeUser  VARCHAR(50)
	Select @tblTmpsite='tblTmpsite' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))   
 
	         
	DROP TABLE IF EXISTS #@tblTmpsite;  
	
	Select ROW_NUMBER() Over(Order by S_No) as Row_No, S_No,site_name,site_code,ref_region,ref_zone,ref_cluster,site_lat,site_long,location,site_address,
	ref_site_type,ref_site_mode,country_time_zone_id,ref_gateway_id,cabin_count,site_device_id,ref_site_incharge,ref_controllers_id,load_share,
	cabin_a_recti_brand,cabin_a_recti_product,cabin_b_recti_brand,cabin_b_recti_product,cabin_a_ref_battery_type,cabin_a_battery_brand,cabin_a_battery_model,
	cabin_b_ref_battery_type,cabin_b_battery_brand,cabin_b_battery_model,cabin_a_aircon_control,cabin_b_aircon_control,cabin_a_aircon_monitoring,cabin_b_aircon_monitoring,
	ref_fuel_tank_type,fuel_tank_length,fuel_tank_width,fuel_tank_height,fuel_tank_capacity,ref_genset_battery_type,genset_battery_type,heat_exchanger_count,IsStatus,IsActive,UploadDatetime,UploadBy,Upl_Unique_Id
	Into #@tblTmpsite
	from [mas].[bulk_site_upload] Where [UploadBy] = @user_id  and Upl_Unique_Id = @Upl_Unique_Id
	and  ValidateMessage IS NULL;
	

	Declare @SiteLoop int = 1, @SiteCnt int = 1;
	

	Select @SiteCnt = Isnull(Count(*),0) From #@tblTmpsite;
	
	
	DECLARE @ResultTable TABLE (
		MsgId INT,
		Msg varchar(50)
	);

-- Declare a variable to store the return value
DECLARE @ReturnValue int, @cabin_count int, 
    @cabin_a_aircon_monitoring INT ,
    @cabin_b_aircon_monitoring INT ,
	@cabin_a_aircon_control INT ,
    @cabin_b_aircon_control INT ,
    @aircon_condition VARCHAR(1) = 'B',
    @running_duration INT = 0,
    @aircon_on_temp INT = 28,
    @aircon_off_temp INT = 22,
	@aircon_count INT = 4;

DECLARE 
    @cabin_a_ref_battery_type INT ,
    @cabin_b_ref_battery_type INT ,
    @cabin_a_battery_brand NVARCHAR(100),
    @cabin_b_battery_brand NVARCHAR(100),
    @cabin_a_battery_model NVARCHAR(100),
    @cabin_b_battery_model NVARCHAR(100),
    @cabin_a_recti_brand NVARCHAR(100),
    @cabin_a_recti_product NVARCHAR(100),
	@cabin_b_recti_brand NVARCHAR(100),
    @cabin_b_recti_product NVARCHAR(100);


	While(@SiteLoop <= @SiteCnt)
	Begin 

		Declare
				@s_no int = 0,
				@site_id int = 0,
				@site_short_name varchar(10)='',
				@site_name varchar(100)='',
				@ref_company_id int = 1, 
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
				@actionType int =1,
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
				@type_table_1 [mas].[typ_cam_data_info];

		Select 
		@s_no = S_No,
		@site_short_name = site_code,
		@site_name = site_name,
		@ref_gateway = ref_gateway_id,
		@ref_site_type = ref_site_type,
		@ref_site_mode= ref_site_mode,
		@ref_region = ref_region,
		@ref_zone = ref_zone,
		@ref_cluster = ref_cluster,
		@site_address = site_address,
		@site_lat = site_lat,
		@site_long = site_long,
		@site_location = location,
		@country_time_zone_id = country_time_zone_id,	
		@site_device_id = site_device_id,
		@isactive = 0,
		@created_by = UploadBy,
		@fuel_tank_capacity = fuel_tank_capacity,
		@site_incharge = ref_site_incharge,
		@load_share = load_share,
		@fuel_tank_type = ref_fuel_tank_type,
		@fuellength = fuel_tank_length,
		@fuelwidth = fuel_tank_width,
		@fuelheight = fuel_tank_height,
		@genset_battery_type_id = ref_genset_battery_type,
		@site_controller_id = ref_controllers_id,
		@site_cabin_id = CASE WHEN cabin_count = 1 THEN '1'
							  WHEN cabin_count = 2 THEN '1,2' END,
		@cabin_a_aircon_monitoring = cabin_a_aircon_monitoring,
		@cabin_b_aircon_monitoring = cabin_b_aircon_monitoring,
		@cabin_a_aircon_control = cabin_a_aircon_control,
		@cabin_b_aircon_control = cabin_b_aircon_control,
		@cabin_count = cabin_count,
		@cabin_a_ref_battery_type = cabin_a_ref_battery_type,
		@cabin_b_ref_battery_type = cabin_b_ref_battery_type,
		@cabin_a_battery_brand = cabin_a_battery_brand,
		@cabin_a_battery_model = cabin_a_battery_model,	
		@cabin_b_battery_brand = cabin_b_battery_brand,
		@cabin_b_battery_model = cabin_b_battery_model,
		@cabin_a_recti_brand = cabin_a_recti_brand,
		@cabin_a_recti_product = cabin_a_recti_product,
		@cabin_b_recti_brand = cabin_b_recti_brand,
		@cabin_b_recti_product = cabin_b_recti_product,
		@heat_exchanger_count = heat_exchanger_count

		from #@tblTmpsite Where Row_No = @SiteLoop;

	
		-- Build Cabin A Aircon Configuration
		DECLARE @airocnconfigA NVARCHAR(MAX), @cabinconfigA NVARCHAR(MAX), @airocnconfigB NVARCHAR(MAX), @cabinconfigB NVARCHAR(MAX), @jsonA NVARCHAR(MAX), @jsonB NVARCHAR(MAX);

		IF EXISTS (SELECT 1 FROM [mas].[bulk_site_upload] WHERE UploadBy = @user_id AND Upl_Unique_Id = @Upl_Unique_Id AND ValidateMessage IS NULL 
		AND LOWER(LTRIM(RTRIM(gateway_type_name))) = LOWER(LTRIM(RTRIM('RMS - FULL FLEDGE'))))
		BEGIN
			SELECT @airocnconfigA = (
				SELECT
					0 AS ref_site_id,
					@site_name AS site_name,
					aircon_id AS ref_aircon_id,
					@aircon_condition AS aircon_condition,
					@running_duration AS running_duration,
					aircon_id AS ref_site_elmt_ctrlr_type_id,
					'io1' AS elmnt_ctrl_type
				FROM (
					SELECT TOP (@aircon_count) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS aircon_id
					FROM sys.objects
				) AS A
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
			);

			SELECT @cabinconfigA = (
				SELECT
					0 AS ref_site_id,
					1 AS ref_cabin_id,
					@aircon_on_temp AS aircon_on_temp,
					@aircon_off_temp AS aircon_off_temp,
					@cabin_a_aircon_monitoring AS aircon_count,
					1 AS cyclic_optinal,
					'io1' AS elmnt_ctrl_type
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
			);

			IF @cabin_count = 2
			BEGIN
				SELECT @airocnconfigB = (
					SELECT
						0 AS ref_site_id,
						@site_name AS site_name,
						aircon_id AS ref_aircon_id,
						@aircon_condition AS aircon_condition,
						@running_duration AS running_duration,
						(aircon_id + 8) AS ref_site_elmt_ctrlr_type_id, -- Offset controller ID
						'io2' AS elmnt_ctrl_type
					FROM (
						SELECT TOP (@aircon_count) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS aircon_id
						FROM sys.objects
					) AS B
					FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
				);

				SELECT @cabinconfigB = (
					SELECT
						0 AS ref_site_id,
						2 AS ref_cabin_id,
						@aircon_on_temp AS aircon_on_temp,
						@aircon_off_temp AS aircon_off_temp,
						@cabin_b_aircon_monitoring AS aircon_count,
						1 AS cyclic_optinal,
						'io2' AS elmnt_ctrl_type
					FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
				);
			END

			SELECT @site_aircon_map = N'[{ "airocnconfigA":['+ @airocnconfigA + '], "cabinconfigA":' + @cabinconfigA + IIF(@cabin_count = 2, ', "airocnconfigB":[' + @airocnconfigB + '], "cabinconfigB":' + @cabinconfigB , '')  + '}]'
		END
		ELSE
		BEGIN
			SET @site_aircon_map = '[]'
		END
	
		-- Build configs for Cabin A
		DECLARE @batteryConfigA NVARCHAR(MAX), @rectifierConfigA NVARCHAR(MAX);

		SELECT @batteryConfigA = (
			SELECT
				0 AS site_id,
				@site_name AS site_name,
				1 AS cabin_id,
				'Cabin A' AS cabin_type,
				@cabin_a_ref_battery_type AS battery_type_id,
				@cabin_a_battery_brand AS battery_brand,
				@cabin_a_battery_model AS battery_model
			FOR JSON PATH,WITHOUT_ARRAY_WRAPPER
		);

		SELECT @rectifierConfigA = (
			SELECT
				0 AS site_id,
				@site_name AS site_name,
				'Cabin A' AS cabin_type,
				@cabin_a_recti_brand AS recti_brand,
				@cabin_a_recti_product AS recti_product_name
			FOR JSON PATH,WITHOUT_ARRAY_WRAPPER
		);

		-- Build configs for Cabin B if @cabin_count = 2
		DECLARE @batteryConfigB NVARCHAR(MAX), @rectifierConfigB NVARCHAR(MAX);

		IF @cabin_count = 2
		BEGIN
			SELECT @batteryConfigB = (
				SELECT
					0 AS site_id,
					@site_name AS site_name,
					2 AS cabin_id,
					'Cabin B' AS cabin_type,
					@cabin_b_ref_battery_type AS battery_type_id,
					@cabin_b_battery_brand AS battery_brand,
					@cabin_b_battery_model AS battery_model
				FOR JSON PATH,WITHOUT_ARRAY_WRAPPER
			);

			SELECT @rectifierConfigB = (
				SELECT
					0 AS site_id,
					@site_name AS site_name,
					'Cabin B' AS cabin_type,
					@cabin_b_recti_brand AS recti_brand,
					@cabin_b_recti_product AS recti_product_name
				FOR JSON PATH,WITHOUT_ARRAY_WRAPPER
			);
		END

		DECLARE @batteryConfig NVARCHAR(MAX) = '[' + @batteryConfigA + IIF(@cabin_count = 2, ',' + @batteryConfigB, '') + ']';
		DECLARE @rectifierConfig NVARCHAR(MAX) = '[' + @rectifierConfigA + IIF(@cabin_count = 2, ',' + @rectifierConfigB, '') + ']';

		SET @site_rectifier_battery_config = N'[{"batteryConfig":' + @batteryConfig + ', "rectifierConfig":' + @rectifierConfig + '}]';

		-- Inserting values for @type_table_1
	
		INSERT INTO @type_table_1 ([ipAddress], [location], [aov], [ref_site_cam_id])
		VALUES ('', '0', '', 1); 

		-- Clear the data every row
		Delete from @ResultTable;
	
	
		-- Execute the stored procedure and insert the result into the table variable
		INSERT INTO @ResultTable (MsgId, Msg)
		EXEC @ReturnValue = [ems_shared].[mas].[usp_insert_update_dlt_sitemaster] @site_id, @site_short_name, @site_name, @ref_company_id, @ref_gateway,
		@ref_site_type, @ref_site_mode, @ref_region, @ref_zone, @ref_cluster, @site_address, @site_lat, @site_long, @site_location, @country_time_zone_id, @utc_offset,
		@site_device_id, @created_by, @fuel_tank_capacity, @site_incharge, @actionType, @isactive, @li_ion, @load_share, @heat_exchanger_count, @fuel_tank_type,@fuellength,@fuelwidth,
		@fuelheight,@genset_battery_type_id, @site_controller_id, @site_cabin_id, @site_aircon_map, @site_rectifier_battery_config, @type_table_1;
	

		---SELECT MsgId, Msg from @ResultTable;

		If Exists(Select * from @ResultTable where MsgId != 1)
		begin
		   Declare @ErrorMsg varchar(max)='';
		   Select @ErrorMsg = Msg from @ResultTable where MsgId != 1;
		   Update mas.bulk_site_upload set IsStatus = 0 , ValidateMessage = @ErrorMsg Where S_No = @s_no;
		end

		--SELECT @site_id, @site_short_name, @site_name, @ref_company_id, @ref_gateway,
		--@ref_site_type, @ref_site_mode, @ref_region, @ref_zone, @ref_cluster, @site_address, @site_lat, @site_long, @site_location, @country_time_zone_id, @utc_offset,
		--@site_device_id, @created_by, @fuel_tank_capacity, @site_incharge, @actionType, @isactive, @li_ion, @load_share, @heat_exchanger_count, @fuel_tank_type,@fuellength,@fuelwidth,
		--@fuelheight,@genset_battery_type_id, @site_controller_id, @site_cabin_id, @site_aircon_map, @site_rectifier_battery_config;

		Set @SiteLoop = @SiteLoop + 1;

	End

	
 Select @TotalRecords = Isnull(COUNT(*),0) from [mas].[bulk_site_upload] Where UploadBy = @user_id and Upl_Unique_Id = @Upl_Unique_Id;-- and device_id = 0;    
    
 Select @ExistsRecords = Isnull(COUNT(*),0) from [mas].[bulk_site_upload] Where UploadBy = @user_id and Upl_Unique_Id = @Upl_Unique_Id and IsStatus = 2; -- and device_id = 0;   
    
 Select @InsertedRecords = Isnull(COUNT(*),0) from [mas].[bulk_site_upload] Where UploadBy = @user_id and Upl_Unique_Id = @Upl_Unique_Id and IsStatus = 1; -- and device_id = 0;    
    
 Select @ErrorRecords = Isnull(COUNT(*),0) from [mas].[bulk_site_upload] Where UploadBy = @user_id and Upl_Unique_Id = @Upl_Unique_Id and IsStatus = 0; -- and device_id = 0;    
    
  
 

    Select @TotalRecords As TotalRecords, @InsertedRecords As InsertedRecords,@UpdatedRecords As UpdatedRecords,    
	@ErrorRecords As ErrorRecords, @ExistsRecords As ExistsRecords, 'TotalReport' As TableName

	Select 
	[ValidateMessage] AS 'ValidateMessage',
	[site_name] AS 'Site Name', 
	[site_code] AS 'Site Code', 
	[region_name] AS 'Region Name', 
	[zone_name] AS 'Zone Name', 
	[cluster_name] AS 'Cluster Name',
	[site_lat] AS 'Latitude', 
	[site_long] AS 'Longitutde', 
	[location] AS 'Location', 
	[site_address] AS 'Address', 
	[site_type] AS 'Site Type', 
	[site_mode] AS 'Site Mode',
	[country_time_zone_name] AS 'Country Time Zone', 
	[gateway_type_name] AS 'Gateway Type', 
	[cabin_count] AS 'Cabin Count', 
	[multi_device_name] AS 'Devices', 
	[site_incharge] AS 'Site Inchanrge', 
	[cabin_a_controller] AS 'Cabi A Controller', 
	[cabin_b_controller] AS 'Cabin B Controller',
	[load_share] AS 'Load Share', 
	[cabin_a_recti_brand] AS 'Cabin A Rectifier Brand', 
	[cabin_a_recti_product] AS 'Cabin A Rectifier Product', 
	[cabin_b_recti_brand] AS 'Cabin B Rectifier Brand', 
	[cabin_b_recti_product] AS 'Cabin B Rectifier Product', 
	[cabin_a_battery_type] AS 'Cabin A Battery Type', 
	[cabin_a_battery_brand] AS 'Cabin A Battery Brand',
	[cabin_a_battery_model] AS 'Cabin A Battery Model', 
	[cabin_b_battery_type] AS 'Cabin B Battery Type',
	[cabin_b_battery_brand] AS 'Cabin B Battery Brand', 
	[cabin_b_battery_model] AS 'Cabin B Battery Model', 
	[cabin_a_aircon_control] AS 'Cabin A Aircon Control', 
	[cabin_b_aircon_control] AS 'Cabin B Aircon Control', 
	[cabin_a_aircon_monitoring] AS 'Cabin A Aircon Monitoring', 
	[cabin_b_aircon_monitoring] AS 'Cabin B Aircon Monitoring',
	[fuel_tank_type] AS 'Fuel Tank Type',
	[fuel_tank_length] AS 'Fuel Tank Length', 
	[fuel_tank_width] AS 'Fuel Tank Width', 
	[fuel_tank_height] AS 'Fuel Tank Height', 
	[genset_battery_type] AS 'Genset Battery Type', 
	[heat_exchanger_count] AS 'Heat Exchanger Count',
	'userssite' as [SheetName] 
	From [mas].[bulk_site_upload] 
	where  UploadBy = @user_id and IsStatus != 1 and Upl_Unique_Id = @Upl_Unique_Id;     
	
	DROP TABLE #@tblTmpsite;
    
END;
