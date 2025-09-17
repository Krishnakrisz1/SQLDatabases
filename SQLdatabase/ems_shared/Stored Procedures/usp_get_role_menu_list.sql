 -- Exec [mas].[usp_get_role_menu_list] 1,3057,2,1
 --Exec [mas].[usp_get_role_menu_list] 0,0,0,0 = Add
 --Exec [mas].[usp_get_role_menu_list] 1,0,1,1 = Role level access check
 -- Exec [mas].[usp_get_role_menu_list] 1,1,2,1 = User level access check 
CREATE procedure [mas].[usp_get_role_menu_list]
(     
--declare
	@role_id int = 0, 
    @user_id int = 0,
    @mode  int = 0, -- 0 = Add, 1 = Role level access in Edit/ View, 2 = User level access in Edit/ View 
    @active_status int = 0  -- 0 = All,  1 = Active, 2 = Inactive 
)
AS
BEGIN
	IF (@mode =0)
	BEGIN
		select  hmi.header_menu_id,
						hmi.header_menu,
						ISNULL(cmi.child_menu_id,0) as child_menu_id,
						ISNULL(cmi.child_menu,'') as child_menu,
						ISNULL(ump.is_add, Isnull(mp.is_add,0)) as is_add,        
						ISNULL(ump.is_edit, Isnull(mp.is_edit,0)) as is_edit,
						ISNULL(ump.is_delete, Isnull(mp.is_delete,0)) as is_delete,
						ISNULL(ump.is_view, Isnull(mp.is_view,0)) as is_view,
						ISNULL(ump.is_file_upload, Isnull(mp.is_file_upload,0)) as is_file_upload,
						ISNULL(ump.is_full_access, Isnull(mp.is_full_access,0)) as is_full_access,
						ISNULL(ump.is_landingpage, Isnull(mp.is_landingpage,0)) as is_landingpage
				from [mas].[header_menu_info] as hmi with (nolock)
				left outer join [mas].[menu_previleges] as mp  with (nolock) on mp.ref_header_menu = hmi.header_menu_id AND ref_role_id = @role_id
				left outer join [mas].[child_menu_info] as cmi  with (nolock) on cmi.ref_header_menu_id = hmi.header_menu_id AND cmi.child_menu_id = mp.ref_child_menu				
				left outer join [mas].[user_menu_previleges] as ump  with (nolock) on ump.ref_header_menu = hmi.header_menu_id 
				AND cmi.child_menu_id = ump.ref_child_menu AND ref_user_id = @user_id	
			  WHERE (ISNULL(@active_status,0) = 0 Or hmi.is_deleted = case when @active_status = 1 then 0 when @active_status = 2 then 1 end)	order by hmi.header_menu_id
			 
	END
	IF(@mode = 1)
	BEGIN
	IF EXISTS (SELECT 'X' FROM [mas].[menu_previleges] WHERE ref_role_id = @role_id)
	BEGIN
		select hmi.header_menu_id,
		hmi.header_menu,
		ISNULL(cmi.child_menu_id,0) as child_menu_id,
		ISNULL(cmi.child_menu,'') as child_menu,
		ISNULL(mp.is_add,0) as is_add,
		ISNULL(mp.is_edit,0) as is_edit,
		ISNULL(mp.is_delete,0) as is_delete,
		ISNULL(mp.is_view,0) as is_view,
		ISNULL(mp.is_file_upload,0) as is_file_upload,
		ISNULL(mp.is_full_access,0) as is_full_access,
		ISNULL(mp.is_landingpage,0) as is_landingpage
		from  [mas].[header_menu_info] as hmi 
		left outer join [mas].[menu_previleges] as mp on mp.ref_header_menu = hmi.header_menu_id and  mp.ref_role_id = @role_id	
		--from  [mas].[menu_previleges] as mp
		--left outer join [mas].[header_menu_info] as hmi on hmi.header_menu_id = mp.ref_header_menu 
		left outer join [mas].[child_menu_info] as cmi with (nolock) on cmi.ref_header_menu_id = hmi.header_menu_id and cmi.child_menu_id = mp.ref_child_menu
		left outer join [mas].[menu_previleges] as ump  with (nolock) on ump.ref_header_menu = hmi.header_menu_id and cmi.child_menu_id = ump.ref_child_menu
		WHERE (ISNULL(@active_status,0) = 0 Or hmi.is_deleted = case when @active_status = 1 then 0 when @active_status = 2 then 1 end)	order by hmi.header_menu_id
		--and  mp.ref_role_id = @role_id
	END
	ELSE
		BEGIN
			select hmi.header_menu_id,
			hmi.header_menu,
			ISNULL(cmi.child_menu_id,0) as child_menu_id,
			ISNULL(cmi.child_menu,'') as child_menu,
			ISNULL(mp.is_add,0) as is_add,
			ISNULL(mp.is_edit,0) as is_edit,
			ISNULL(mp.is_delete,0) as is_delete,
			ISNULL(mp.is_view,0) as is_view,
			ISNULL(mp.is_file_upload,0) as is_file_upload,
			ISNULL(mp.is_full_access,0) as is_full_access,
			ISNULL(mp.is_landingpage,0) as is_landingpage
			from [mas].[header_menu_info] as hmi
					left outer join [mas].[child_menu_info] as cmi with (nolock) on cmi.ref_header_menu_id = hmi.header_menu_id
					left outer join [mas].[menu_previleges] as mp with (nolock) on mp.ref_header_menu = hmi.header_menu_id    
					AND cmi.child_menu_id = mp.ref_child_menu
			WHERE (ISNULL(@active_status,0) = 0 Or hmi.is_deleted = case when @active_status = 1 then 0 when @active_status = 2 then 1 end) order by hmi.header_menu_id	
		END	
	END
	IF(@mode = 2)
	BEGIN
	IF EXISTS(SELECT 'X' FROM [mas].[user_menu_previleges] WHERE ref_user_id = @user_id )
	BEGIN
		select hmi.header_menu_id,
		hmi.header_menu,
		ISNULL(cmi.child_menu_id,0) as child_menu_id,
		ISNULL(cmi.child_menu,'') as child_menu,
		ISNULL(ump.is_add,0) as is_add,
		ISNULL(ump.is_edit,0) as is_edit,
		ISNULL(ump.is_delete,0) as is_delete,
		ISNULL(ump.is_view,0) as is_view,
		ISNULL(ump.is_file_upload,0) as is_file_upload,
		ISNULL(ump.is_full_access,0) as is_full_access,
		ISNULL(ump.is_landingpage,0) as is_landingpage
		from  [mas].[user_menu_previleges] as ump
		left outer join [mas].[header_menu_info] as hmi with (nolock) on hmi.header_menu_id = ump.ref_header_menu 
		left outer join [mas].[child_menu_info] as cmi with (nolock) on cmi.ref_header_menu_id = hmi.header_menu_id and cmi.child_menu_id = ump.ref_child_menu
		left outer join [mas].[menu_previleges] as mp with (nolock) on mp.ref_header_menu = hmi.header_menu_id and cmi.child_menu_id = mp.ref_child_menu and ref_role_id = @role_id
		WHERE (ISNULL(@active_status,0) = 0 Or hmi.is_deleted = case when @active_status = 1 then 0 when @active_status = 2 then 1 end)
		and ump.ref_user_id = @user_id
		order by hmi.header_menu_id
	END
	ELSE IF EXISTS(SELECT 'X' FROM [mas].[menu_previleges] WHERE ref_role_id = @role_id)
	BEGIN
		select hmi.header_menu_id,
		hmi.header_menu,
		ISNULL(cmi.child_menu_id,0) as child_menu_id,
		ISNULL(cmi.child_menu,'') as child_menu,
		ISNULL(mp.is_add,0) as is_add,
		ISNULL(mp.is_edit,0) as is_edit,
		ISNULL(mp.is_delete,0) as is_delete,
		ISNULL(mp.is_view,0) as is_view,
		ISNULL(mp.is_file_upload,0) as is_file_upload,
		ISNULL(mp.is_full_access,0) as is_full_access,
		ISNULL(mp.is_landingpage,0) as is_landingpage
		from  [mas].[menu_previleges] as mp
		left outer join [mas].[header_menu_info] as hmi with (nolock) on hmi.header_menu_id = mp.ref_header_menu 
		left outer join [mas].[child_menu_info] as cmi with (nolock) on cmi.ref_header_menu_id = hmi.header_menu_id and cmi.child_menu_id = mp.ref_child_menu
		left outer join [mas].[menu_previleges] as ump with (nolock) on ump.ref_header_menu = hmi.header_menu_id and cmi.child_menu_id = ump.ref_child_menu
		WHERE (ISNULL(@active_status,0) = 0 Or hmi.is_deleted = case when @active_status = 1 then 0 when @active_status = 2 then 1 end)	
		and  mp.ref_role_id = @role_id 
		order by hmi.header_menu_id
	END
	ELSE
	BEGIN
		BEGIN
			select hmi.header_menu_id,
			hmi.header_menu,
			ISNULL(cmi.child_menu_id,0) as child_menu_id,
			ISNULL(cmi.child_menu,'') as child_menu,
			ISNULL(mp.is_add,0) as is_add,
			ISNULL(mp.is_edit,0) as is_edit,
			ISNULL(mp.is_delete,0) as is_delete,
			ISNULL(mp.is_view,0) as is_view,
			ISNULL(mp.is_file_upload,0) as is_file_upload,
			ISNULL(mp.is_full_access,0) as is_full_access,
			ISNULL(mp.is_landingpage,0) as is_landingpage
			from [mas].[header_menu_info] as hmi
					left outer join [mas].[child_menu_info] as cmi with (nolock) on cmi.ref_header_menu_id = hmi.header_menu_id
					left outer join [mas].[menu_previleges] as mp with (nolock) on mp.ref_header_menu = hmi.header_menu_id    
					AND cmi.child_menu_id = mp.ref_child_menu
			WHERE (ISNULL(@active_status,0) = 0 Or hmi.is_deleted = case when @active_status = 1 then 0 when @active_status = 2 then 1 end) order by hmi.header_menu_id	
		END
	END
	END
END

