-- Exec [mas].[usp_get_user_page_permission]1,1,1,1,1  
CREATE PROCEDURE [mas].[usp_get_user_page_permission]  
--Declare  
(  
  @ref_role_id INT =0,  
  @ref_user_id INT=0,  
  @ref_header_menu INT=0,  
  @ref_child_menu_id INT =0,  
  @is_active_status INT =0  
  )  
  AS  
BEGIN  
  
Select  
  
  Isnull(mump.ref_user_id,0) as ref_user_id,  
  Isnull(mpm.ref_role_id,0) as ref_role_id,   
  Isnull(mhm.header_menu_id,0) as header_menu_id,  
  Isnull(mhm.header_menu,'') as header_menu,  
  Isnull(mhm.header_menu_desc,'') as header_menu_desc,  
  convert(bit,Isnull(mhm.is_deleted,1)) as hdr_is_deleted,  
  Isnull(mhm.redirect_url,'') as redirect_url,  
  Isnull(mcm.redirect_url,'') as chd_redirect_url,
  isnull(mhm.fy_icon,'') as fy_icon,  
  Isnull(mcm.fy_icon,'') as chd_fy_icon, 
  Isnull(mhm.menu_image,'') as menu_image,  
  Isnull(mcm.menu_image,'') as chd_menu_image,  
  isnull(ref_header_menu_id,0) as ref_header_menu_id,
  Isnull(mcm.child_menu_id,0) as child_menu_id,  
  Isnull(mcm.child_menu,'') as child_menu,  
  Isnull(mcm.child_menu_desc,'') as child_menu_desc,  
  convert(bit,Isnull(mcm.is_deleted,1)) as chd_is_deleted,  
  ISNULL(mump.previlege_id, Isnull(mpm.previlege_id,0)) as previlege_id,  
  ISNULL(mump.is_add, Isnull(mpm.is_add,0)) as is_add,    
  ISNULL(mump.is_edit, Isnull(mpm.is_edit,0)) as is_edit,  
  ISNULL(mump.is_delete, Isnull(mpm.is_delete,0)) as is_delete,  
  ISNULL(mump.is_view, Isnull(mpm.is_view,0)) as is_view,  
  ISNULL(mump.is_file_upload, Isnull(mpm.is_file_upload,0)) as is_file_upload,  
  ISNULL(mump.is_full_access, Isnull(mpm.is_full_access,0)) as is_full_access,
  ISNULL(mump.is_landingpage,ISNULL(mpm.is_landingpage,0)) as is_landingpage
  
--FROM mas.header_menu_info as mhm with(nolock)  
--left outer join mas.child_menu_info as mcm with(nolock) on mhm.header_menu_id = mcm.ref_header_menu_id  and mcm.is_deleted = 0 
--left outer join mas.user_menu_previleges as mump with(nolock) on mump.ref_header_menu = mhm.header_menu_id
--and mump.ref_user_id = @ref_user_id and mump.is_deleted = 0  
----left outer join mas.user_menu_permission as mump with(nolock) on mump.ref_header_menu = mhm.header_menu_id  
--left outer join mas.menu_previleges as mpm ON mpm.ref_header_menu = mhm.header_menu_id  and mpm.is_deleted = 0  
--WHERE mpm.ref_role_id = @ref_role_id and mhm.is_deleted = 0 
  
----AND mpm.ref_header_menu = @ref_header_menu 

 FROM mas.header_menu_info as mhm  
left outer join mas.child_menu_info as mcm on mhm.header_menu_id = mcm.ref_header_menu_id and mcm.is_deleted = 0 
left outer join mas.menu_previleges as mpm ON mpm.ref_header_menu = mhm.header_menu_id 
left outer join mas.user_menu_previleges as mump on mump.ref_header_menu = mhm.header_menu_id   
WHERE mpm.ref_role_id = @ref_role_id
and mump.ref_user_id = @ref_user_id
and mhm.is_deleted = 0 
  
END