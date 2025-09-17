--Exec [mas].[usp_get_role_page_permission]
CREATE procedure [mas].[usp_get_role_page_permission]
(
@role_id INT = 0
)
AS
BEGIN
select ur.role_id,ur.role_name,ur.role_description,
hmi.header_menu,mp.is_add,mp.is_delete,mp.is_edit,mp.is_view,mp.is_full_access,mp.previlege_id
from [mas].[user_role] as ur with(nolock)
inner join [mas].[menu_previleges] as mp on ur.role_id = mp.ref_role_id
inner join [mas].[header_menu_info] as hmi on hmi.header_menu_id = mp.ref_header_menu
where mp.ref_role_id = @role_id
END
