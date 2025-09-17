-- Exec [mas].[usp_get_mst_user_list] 0,0,0,0,0,0,0,0,'',1,10
CREATE Procedure [mas].[usp_get_mst_user_list]( 
--Declare 
 @device_id int = 0,   
 @region_id int = 0,            
 @zone_id   int = 0,            
 @cluster_id int = 0,  
 @site_id  int = 0, 
 @ref_role_id int = 0,
 @user_id int = 0,      
 @is_active int = 0,   -- 0 = All, 1 = Active, 2 = InActive       
 @searchtext varchar(256)='',      
 @pagenumber int = 0,          
 @viewrecords int = 10    
)  
As  
Begin  
  
  Declare @filterPortal int = 0, @filterExe int = 0;

 --- Portal Users List DeviceId = 0 based start ---   
  if(Isnull(@device_id,-1) = 0 and (Isnull(@region_id, 0) != 0  OR Isnull(@zone_id, 0) != 0 OR Isnull(@cluster_id, 0) != 0 OR Isnull(@site_id, 0) != 0))
   Set @filterPortal = 1;

Select Row_Number() Over(Order by ui.created_date Desc)  as row_no,
ui.s_no,  
user_key,  
device_id,  
ref_role_id, 
ISNULL(ur.role_name,'') as role_name,
user_code,  
user_first_name,  
user_last_name,  
user_gender,  
user_dob,  
ref_company_type,  
user_mobile_no,  
user_mail_id,  
user_pin_no,  
is_manager,  
is_first_user,  
is_password_expired,  
password_expired_on,  
password_expired_off,  
ui.is_deleted,  
case when ui.is_deleted = 0 then 'Active' when ui.is_deleted = 1 then 'Inactive' else '' end as active_status,
Isnull(ui.updated_by,ui.created_by) As modify_by,  
Isnull(ui.updated_date,ui.created_date) As modify_date  
from mas.user_info as ui with(nolock)
left outer join mas.user_role as ur with(nolock) on ui.ref_role_id = ur.role_id
Where ui.device_id = 0 and (ISNULL(@ref_role_id,0) = 0 Or ref_role_id = @ref_role_id)
and (ISNULL(@is_active,0) = 0 Or ui.is_deleted = case when isnull(@is_active,0) = 2 then 1 else 0 end)
And ( ISNULL(@filterPortal,0) = 0 Or
ui.s_no in( Select Isnull(msgm.ref_user,0) as ref_users  from mas.site_info as msi with(nolock)
left join mas.group_site_map_info as msgm with(nolock) on msi.site_id = msgm.ref_site
where(ISNULL(@region_id,0) = 0 Or msi.ref_region = @region_id)
and(ISNULL(@zone_id,0) = 0 Or msi.ref_zone = @zone_id)
and(ISNULL(@cluster_id,0) = 0 Or msi.ref_cluster = @cluster_id)
and(ISNULL(@site_id,0) = 0 Or msi.site_id = @site_id)
)) 
order by s_no,is_deleted  
  
 --- Portal Users List DeviceId = 0 based end ----   
  
 --- Exe User List DeviceId = 0 based start -----  
   if(Isnull(@device_id,-1) = 1 and (Isnull(@region_id, 0) != 0  OR Isnull(@zone_id, 0) != 0 OR Isnull(@cluster_id, 0) != 0 OR Isnull(@site_id, 0) != 0))
   Set @filterExe = 1;

Select Row_Number() Over(Order by ui.created_date Desc)  as row_no,
ui.s_no,  
user_key,  
device_id,  
ref_role_id,  
user_code,  
user_first_name,  
user_last_name,  
user_gender,  
user_dob,  
ref_company_type,  
user_mobile_no,  
user_mail_id,  
user_pin_no,  
is_manager,  
is_first_user,  
convert(bit,Isnull(is_password_expired,1)) as is_password_expired,
password_expired_on,  
password_expired_off,  
convert(bit,Isnull(ui.is_deleted,1)) as  is_deleted,
case when ui.is_deleted = 0 then 'Active' when ui.is_deleted = 1 then 'Inactive' else '' end as active_status,
Isnull(ui.updated_by,ui.created_by) As modify_by,  
Isnull(ui.updated_date,ui.created_date) As modify_date,
Isnull(si.site_id,0) As site_id,
Isnull(si.site_short_name,'') As site_short_name,
Isnull(si.site_name,'') As site_name,
Isnull(si.site_address,'') as site_address
from mas.user_info as ui with(nolock)
left outer join mas.group_site_map_info as msg with(nolock) on msg.ref_user =  ui.s_no
left join mas.site_info as si with(nolock) on msg.ref_site  = si.site_id 
where device_id = 1 and msg.is_deleted = 0 and(ISNULL(@site_id,0) = 0 Or si.site_id = @site_id)
and (ISNULL(@is_active,0) = 0 Or ui.is_deleted = case when isnull(@is_active,0) = 2 then 1 else 0 end)
And ( ISNULL(@filterExe,0) = 0 Or
ui.s_no in( Select Isnull(msgm.ref_user,0) as ref_users  from mas.site_info as msi with(nolock)
left join mas.group_site_map_info as msgm with(nolock) on msi.site_id = msgm.ref_site
where(ISNULL(@region_id,0) = 0 Or msi.ref_region = @region_id)
and(ISNULL(@zone_id,0) = 0 Or msi.ref_zone = @zone_id)
and(ISNULL(@cluster_id,0) = 0 Or msi.ref_cluster = @cluster_id)
and(ISNULL(@site_id,0) = 0 Or msi.site_id = @site_id)
)) 
order by ui.s_no,ui.is_deleted  
  
--- Exe User List DeviceId = 0 based end -----  
  
End     
