
 -- Exec [mas].[usp_get-mst_site_info_list] 0,0,0,78,0,'',0,1
CREATE Procedure [mas].[usp_get-mst_site_info_list]      
(       
--Declare    
 @region_id int = 0,            
 @zone_id   int = 0,            
 @cluster_id int = 0,                        
 @user_id int = 0,      
 @is_activestatus int = 0,   -- 0= All, 1 = Active, 2 = InActive       
 @searchtext varchar(256)='',      
 @pagenumber int = 3,          
 @viewrecords int = 10      
      
)      
As      
Begin 

If(@pagenumber > 0)      
       set @pagenumber = @pagenumber - 1; 
	   
	   Declare @role_id nvarchar(100);

	  select @role_id = role_id from mas.user_role where role_id = (select ref_role_id from mas.user_info where s_no = @user_id);

	 IF @role_id = 1
	 Begin
	 
		 SELECT *,MIN(row_no) OVER() AS minvalue, MAX(row_no) OVER() AS maxvalue FROM(
		 Select Row_Number() Over(Order by msi.created_date DESC)  as row_no,      
		 msi.s_no,msi.site_id,msi.site_short_name,msi.site_name,msi.ref_gateway_type,msi.ref_site_type,msi.ref_site_mode,msi.ref_region,msi.ref_zone,msi.ref_cluster,msi.site_incharge,
		msi.site_lat,msi.site_long,msi.site_address,ISNULL(msi.site_location,'') AS site_location,msi.is_deleted,msi.country_time_zone_id,msi.ref_company_id,msi.fuel_tank_capacity,Isnull(msi.dsl_cons_per_hr,0) as diesel_consumption, msi.load_share,msi.heat_exchanger_count,
		 ri.region_code, ri.region_name,zi.zone_code,zi.zone_name,ci.cluster_code,ci.cluster_name,coi.company_name, msi.li_ion,CONCAT(ui.user_first_name, ' ', ui.user_last_name) AS user_name,
		 case when isnull(msi.is_deleted,0) = 0 then 'Active' else 'Inactive' end as site_status, sftt.length, sftt.width, sftt.height, sftt.ref_fuel_tank_type,msi.genset_battery_type_id,
		 '' as modify_by, msi.updated_date as modify_on,
		 COUNT(msi.site_id) OVER() AS totalcount
		 from [mas].[site_info] as msi with(nolock)
		 left outer join mas.region_info as ri with(nolock) on ri.region_id = msi.ref_region
		 left outer join mas.zone_info as zi with(nolock) on zi.zone_id = msi.ref_zone
		 left outer join mas.cluster_info as ci with(nolock) on ci.cluster_id = msi.ref_cluster
		 left outer join mas.company_info as coi with(nolock) on coi.company_id = msi.ref_company_id
		 left outer join mas.user_info as ui with(nolock) on ui.s_no = msi.site_incharge
		 left outer join [mas].[site_fuel_tank_measurement_info] as sftt with(nolock) on sftt.ref_site_id = msi.site_id
		 left outer join [mas].[site_fuel_tank_type]  as sf with(nolock) on sf.site_fuel_tank_type_id =sftt.[ref_fuel_tank_type]
		 --left outer join mas.group_site_map_info as mui with(nolock) on mui.ref_site = msi.site_id
		 --left outer join mas.user_role as mur with(nolock) on  mur.role_id =
		 --left outer join mas.site_device_mapping as dm with(nolock) on msi.site_id = dm.site_id 
		 Where (Isnull(@is_activestatus,0) = 0 Or msi.is_deleted =  case when @is_activestatus = 1 then 0 when @is_activestatus = 2 then 1 end) 
		 AND (ISNULL(@region_id,0) = 0 OR msi.ref_region =@region_id)            
		 AND (ISNULL(@zone_id,0) = 0 OR msi.ref_zone = @zone_id)            
		 AND (ISNULL(@cluster_id,0) = 0 OR msi.ref_cluster = @cluster_id) 
		 -- AND mui.ref_user = @user_id
		 -- And(ISNULL(@searchtext,'') = '' Or msi.site_short_name like '%' + @searchtext +'%')      
		 --Order by msi.is_deleted         
		 --OFFSET @pagenumber * @viewrecords ROWS         
		 --FETCH NEXT @viewrecords ROWS ONLY 
		 ) As FinalData 
		end
	else
	begin
	  
		 SELECT *,MIN(row_no) OVER() AS minvalue, MAX(row_no) OVER() AS maxvalue FROM(
		 Select Row_Number() Over(Order by msi.created_date DESC)  as row_no,      
		 msi.s_no,msi.site_id,msi.site_short_name,msi.site_name,msi.ref_gateway_type,msi.ref_site_type,msi.ref_site_mode,msi.ref_region,msi.ref_zone,msi.ref_cluster,msi.site_incharge,
		 msi.site_lat,msi.site_long,msi.site_address,ISNULL(msi.site_location,'') AS site_location,msi.is_deleted,msi.country_time_zone_id,msi.ref_company_id,msi.fuel_tank_capacity,Isnull(msi.dsl_cons_per_hr,0) as diesel_consumption, msi.load_share,msi.heat_exchanger_count,
	      ri.region_code, ri.region_name,zi.zone_code,zi.zone_name,ci.cluster_code,ci.cluster_name,coi.company_name, msi.li_ion,CONCAT(ui.user_first_name, ' ', ui.user_last_name) AS user_name,
		 case when isnull(msi.is_deleted,0) = 0 then 'Active' else 'Inactive' end as site_status,sftt.length, sftt.width, sftt.height, sftt.ref_fuel_tank_type ,msi.genset_battery_type_id,
		 '' as modify_by, msi.updated_date as modify_on,
		 COUNT(msi.site_id) OVER() AS totalcount
		 from [mas].[site_info] as msi with(nolock)
		 left outer join mas.region_info as ri with(nolock) on ri.region_id = msi.ref_region
		 left outer join mas.zone_info as zi with(nolock) on zi.zone_id = msi.ref_zone
		 left outer join mas.cluster_info as ci with(nolock) on ci.cluster_id = msi.ref_cluster
		 left outer join mas.company_info as coi with(nolock) on coi.company_id = msi.ref_company_id
		  left outer join mas.user_info as ui with(nolock) on ui.s_no = msi.site_incharge
		 left outer join mas.group_site_map_info as mui with(nolock) on mui.ref_site = msi.site_id
		 left outer join [mas].[site_fuel_tank_measurement_info] as sftt with(nolock) on sftt.ref_site_id = msi.site_id
		 left outer join [mas].[site_fuel_tank_type]  as sf with(nolock) on sf.site_fuel_tank_type_id =sftt.[ref_fuel_tank_type]
		 --left outer join mas.user_role as mur with(nolock) on  mur.role_id =
		 --left outer join mas.site_device_mapping as dm with(nolock) on msi.site_id = dm.site_id 
		 Where (Isnull(@is_activestatus,0) = 0 Or msi.is_deleted =  case when @is_activestatus = 1 then 0 when @is_activestatus = 2 then 1 end) 
		 --and mui.is_deleted = 0
		 AND (ISNULL(@region_id,0) = 0 OR msi.ref_region =@region_id)            
		 AND (ISNULL(@zone_id,0) = 0 OR msi.ref_zone = @zone_id)            
		 AND (ISNULL(@cluster_id,0) = 0 OR msi.ref_cluster = @cluster_id) 
		  AND mui.ref_user = @user_id
	) As FinalData
  End
End






--DELETE FROM mas.site_info WHERE site_id =119;

--select * from mas.group_site_map_info

--update mas.site_info set ref_gateway=1 where  site_id =1; 