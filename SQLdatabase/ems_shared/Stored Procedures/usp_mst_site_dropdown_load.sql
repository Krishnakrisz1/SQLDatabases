/****** Object:  StoredProcedure [mas].[usp_mst_site_dropdown_load]    Script Date: 5/26/2023 1:12:12 PM ******/

/****** Object:  StoredProcedure [mas].[usp_mst_site_dropdown_load]    Script Date: 5/26/2023 12:45:36 PM ******/

--  exec [mas].[usp_mst_site_dropdown_load] 11,1
CREATE Procedure [mas].[usp_mst_site_dropdown_load]
( 
--declare
  @mode_id int  = 0,
  @isactive int = 0
)    
    
As
Begin 

 If(@mode_id = 1)  --// site_mode  
 Begin  
   select site_mode_id,	site_mode from [mas].[site_mode] as sm with(nolock)  
   Where (ISNULL(@isactive,0) = 0 Or ISNULL(sm.is_deleted,0) = case When @isactive= 2 Then 1 else 0 end)
 End  
  
 If(@mode_id = 2) --// Get site_type Data  
 Begin  
   select site_type_id,	site_type from [mas].[site_type]  as zi with(nolock)  
   Where (ISNULL(@isactive,0) = 0 Or ISNULL(zi.is_deleted,0) = case When @isactive= 2 Then 1 else 0 end) 
 End  
  
 If(@mode_id = 3) --// Get gateway_info Data  
 Begin  
   select gateway_type_id,gateway_type from  [mas].[gateway_type] as ci with(nolock)  
   Where ci.is_deleted = 0 order by s_no
   --(ISNULL(@isactive,0) = 0 Or ISNULL(ci.is_deleted,0) = case When @isactive= 2 Then 1 else 0 end)     
 End   
 If(@mode_id = 4) --// Get timeZone Data  
 Begin  
   select country_time_zone_id,Concat(country_time_zone_name,' ~ ', utc_offset) as country_time_zone_name,utc_offset from [mas].[country_time_zone_info] as tz with(nolock)  
   Where  (ISNULL(@isactive,0) = 0 Or ISNULL(tz.is_deleted,0) = case When @isactive= 2 Then 1 else 0 end)     
 End 
 If(@mode_id = 5) --// Get site_device_name Data  
 Begin  
   select site_device_id,site_device_name from [mas].[site_device_type] as sdt with(nolock)  
   Where ISNULL(sdt.is_deleted,0) = 0 ORDER BY site_device_name ASC;
 End 
 If(@mode_id = 6) --// Get company name Data  
 Begin  
   select company_id,company_name from [mas].company_info as ci with(nolock)  
   Where ISNULL(ci.is_deleted,0) = 0;
 End 
 If(@mode_id = 7)
 Begin
    select s_no as user_id,concat(user_first_name,' ' ,user_last_name) as user_name from [mas].[user_info] as ui with(nolock)  
	 Where ISNULL(ui.is_deleted,0) = 0 and device_id = 0;
 End
 If(@mode_id = 8)
 Begin
    select site_fuel_tank_type_id, site_fuel_tank_type_name from [mas].[site_fuel_tank_type] as sftt with(nolock)  
	 Where ISNULL(sftt.is_deleted,0) = 0;
 End
 If(@mode_id = 9)
 Begin
    select cabin_type_id, cabin_type from [mas].[site_cabin_type] as sct with(nolock)  
	 Where ISNULL(sct.is_deleted,0) = 0;
 End
 If(@mode_id = 10)
 Begin
    select [controller_type_id], CONCAT([controller_type],' - ' ,[cabin_type]) as controller_name from [mas].[site_controller_type] as sct with(nolock)  
	 Where ISNULL(sct.is_deleted,0) = 0;
 End
 If(@mode_id = 11)
 Begin
    select  battery_type_id,battery_type  from [mas].[battery_type]  as bt with(nolock)  
	 Where ISNULL(bt.is_deleted,0) = 0;
 End

End




