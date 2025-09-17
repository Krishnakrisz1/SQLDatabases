
/*
Declare @type_table mas.typ_menu_access_privilege    
    
   INSERT @type_table VALUES (30,1,0,1,1,1,1,0,1,0)
   INSERT @type_table VALUES (30,2,0,1,1,1,1,0,1,0)
   INSERT @type_table VALUES (30,3,0,1,1,1,1,0,1,0)
   INSERT @type_table VALUES (30,4,0,1,1,1,1,0,1,0)
   INSERT @type_table VALUES (30,5,0,1,1,1,1,0,1,0)
   INSERT @type_table VALUES (30,6,0,1,1,1,1,1,1,0)
   INSERT @type_table VALUES (30,7,0,1,1,1,1,0,1,0)
   INSERT @type_table VALUES (30,8,0,1,1,1,1,0,1,0)
   INSERT @type_table VALUES (30,9,0,1,1,1,1,0,1,0)
   INSERT @type_table VALUES (30,10,0,1,1,1,1,0,1,0)
 Exec [mas].[usp_role_info_cred_opt] 30,'Quality Analyser','QA',0,2,0,0,@type_table
 Exec [mas].[usp_role_info_cred_opt] 1,'','',1,3,0,0,null

 */

CREATE procedure [mas].[usp_role_info_cred_opt]
(
--Declare
@role_id int = 0,
@role_name varchar(30)='',
@role_description varchar(256) = '',
@active_status int =0, -- 0 Active 1 Inactive
@action int =0, -- 1 Add 2 Edit 3 Delete
@user_id int = 0,
@ref_user_id int= 0,
@type_table [mas].[typ_menu_access_privilege] READONLY
)
AS
BEGIN



--Declare @accessprivileges mas.typ_menu_access_privilege    
    
  -- INSERT @accessprivileges VALUES (1,1,1,0,0,1,1)  	

	DECLARE @MsgId INT, @Msg VARCHAR(250),@IsDataExist bit = 0,@rowNumber INT;
	DECLARE @maxVal INT,@maxPrevilegeVal INT,@maxRoleId INT,@maxPIdVal INT, @tmptbltype_table varchar(255), @tmpInsert_type_table varchar(255),
	@Header_menu_id int;

	BEGIN TRANSACTION
    BEGIN TRY

	--SET @rowNumber = (select Row_number() over(order by ref_role_id ) + 1 from [mas].[menu_previleges]);

	--select Row_number() over(order by ref_role_id ) + 1 from [mas].[menu_previleges]
	IF (@action = 1)
		BEGIN
		IF EXISTS(SELECT 'X' FROM [mas].[user_role] WHERE Lower(role_name) = Lower(@role_name))
		BEGIN
			SET @IsDataExist = 1
			SET @MsgId = 0
			SET @Msg = 'Role already exists.'
		END
		IF (@IsDataExist = 0)
		BEGIN
		
			
			SELECT @maxVal = ISNULL(max([s_no]),1) from [mas].[user_role];
			  

			DBCC CHECKIDENT('[mas].[user_role]', RESEED, @maxVal)
			
			SELECT @maxRoleId = ISNULL(max([role_id]),1) from [mas].[user_role];
			
			Set @role_id = @maxRoleId + 1;

			INSERT INTO [mas].[user_role]([role_id],[role_name],[role_description],[created_by])
			VALUES(@role_id,@role_name,@role_description,@user_id)			
			
			SELECT @maxPrevilegeVal = ISNULL(max([s_no]),1)  from [mas].[menu_previleges];
						  
			DBCC CHECKIDENT('[mas].[menu_previleges]', RESEED, @maxPrevilegeVal)

			SELECT @maxPIdVal = ISNULL(max([previlege_id]),1) from [mas].[menu_previleges];
			
			
			INSERT INTO [mas].[menu_previleges] (ref_role_id,ref_header_menu,ref_child_menu, is_add,is_edit,is_delete,is_view,is_file_upload,is_full_access,previlege_id,is_landingpage)
			select			
			@role_id,		
			Header_Menu_ID,
			Child_Menu_ID,
			Is_Add,
			Is_Edit,
			Is_Delete,
			Is_View,
			Is_Fileupload,
			Is_Fullaccess,			
			@maxPIdVal + Row_number() over(order by Header_Menu_ID),
			Is_LandingPage			
			FROM @type_table 	
				
			Update [mas].[menu_previleges]
			set is_deleted = 0
			where ref_role_id = @role_id

			Update [mas].[menu_previleges]
			set created_by = @user_id,
				created_date = getdate()
			where ref_role_id = @role_id
			
			SET @MsgId = 1
			SET @Msg = 'Role created successfully.'
		END
	END
	IF (@action =2)
	BEGIN
		IF (@role_id > 0)
		BEGIN
			UPDATE [mas].[user_role]
			SET role_name = @role_name,
			role_description = @role_description,
			updated_by = @user_id ,
			updated_date = getdate()
			WHERE role_id = @role_id
			  		
			IF(@ref_user_id > 0)
			BEGIN
				IF EXISTS (SELECT 'X' FROM [mas].[user_menu_previleges] WHERE ref_user_id = @ref_user_id)
				BEGIN
				
				UPDATE ump
					SET ump.ref_header_menu = tt.Header_Menu_ID,
					ump.is_add = tt.Is_Add,
					ump.is_edit = tt.Is_Edit,
					ump.is_delete = tt.Is_Delete,
					ump.is_view = tt.Is_View,
					ump.is_file_upload = tt.Is_Fileupload,
					ump.is_full_access = tt.Is_Fullaccess,
					ump.is_landingpage = tt.Is_LandingPage,
					ump.is_deleted = 0,
					ump.updated_by = @user_id ,
					ump.updated_date = getdate()
					FROM [mas].[user_menu_previleges] as ump 
					INNER JOIN @type_table as tt ON ump.ref_header_menu = tt.Header_Menu_ID
					WHERE ump.ref_user_id = @ref_user_id
					
					SET @MsgId = 2
					SET @Msg = 'User level permissions Updated Successfully.'				
				END
				ELSE
				BEGIN
					SELECT @maxPrevilegeVal = ISNULL(max([s_no]),1)  from [mas].[user_menu_previleges];
						  
					DBCC CHECKIDENT('[mas].[user_menu_previleges]', RESEED, @maxPrevilegeVal)

					SELECT @maxPIdVal = ISNULL(max([previlege_id]),1) from [mas].[user_menu_previleges];			
		
					INSERT INTO [mas].[user_menu_previleges] (ref_user_id,ref_header_menu,is_add,is_edit,is_delete,is_view,is_file_upload,is_full_access,previlege_id,is_landingpage,created_by,created_date)		
					select			
					@ref_user_id,			--ISNULL(UniqueID,0), 
					Header_Menu_ID,
					Is_Add,
					Is_Edit,
					Is_Delete,
					Is_View,
					Is_Fileupload,
					Is_Fullaccess,					
					@maxPIdVal + Row_number() over(order by Header_Menu_ID),
					Is_LandingPage,
					@user_id ,
					getdate()
					FROM @type_table

					SET @MsgId = 2
					SET @Msg = 'User level permissions Saved Successfully.'	
				END				
				
			END
			ELSE IF(@role_id > 0)
			BEGIN
				UPDATE mp
				SET mp.ref_header_menu = tt.Header_Menu_ID,
				mp.is_add = tt.Is_Add,
				mp.is_edit = tt.Is_Edit,
				mp.is_delete = tt.Is_Delete,
				mp.is_view = tt.Is_View,
				mp.is_file_upload = tt.Is_Fileupload,
				mp.is_full_access = tt.Is_Fullaccess,
				mp.is_landingpage = tt.Is_LandingPage,
				mp.updated_by = @user_id ,
				mp.updated_date = getdate()
				FROM [mas].[menu_previleges] as mp 
				INNER JOIN @type_table as tt ON mp.ref_header_menu = tt.Header_Menu_ID	 
				where mp.ref_role_id = @role_id		
				
				
				select * into  #@tmptbltype_table from @type_table
				--select * from  #@tmptbltype_table 
				select * into  #@tmpInsert_type_table from #@tmptbltype_table as tmp
				where tmp.Header_Menu_ID not in (select ref_header_menu from [mas].[menu_previleges] as mp where ref_role_id = @role_id)

				--select * into #@tmpInsert_type_table from #@tmptbltype_table where Header_Menu_ID = @Header_menu_id
				--print @Header_menu_id

				--select * from #@tmpInsert_type_table 
				SELECT @maxPrevilegeVal = ISNULL(max([s_no]),1)  from [mas].[menu_previleges];
						  
				DBCC CHECKIDENT('[mas].[menu_previleges]', RESEED, @maxPrevilegeVal)

				SELECT @maxPIdVal = ISNULL(max([previlege_id]),1) from [mas].[menu_previleges];
			
			
				INSERT INTO [mas].[menu_previleges] (ref_role_id,ref_header_menu,ref_child_menu, is_add,is_edit,is_delete,is_view,is_full_access,previlege_id,is_landingpage, is_file_upload, created_by, created_date)
				SELECT @role_id,
				ttab.Header_Menu_ID,
				0,
				ttab.Is_Add,
				ttab.Is_Edit,
				ttab.Is_Delete,
				ttab.Is_View,
				ttab.Is_Fullaccess,
				@maxPIdVal + Row_number() over(order by Header_Menu_ID),
				ttab.Is_LandingPage,
				ttab.Is_Fileupload,
				@user_id,
				GETDATE()
				FROM #@tmpInsert_type_table as ttab
				

				--Update [mas].[menu_previleges]
				--set is_deleted = 0
				--where ref_role_id = @role_id

				SET @MsgId = 2
				SET @Msg = 'Role level access permissions Updated Successfully.'
				
			END
			
		END
	END
	IF (@action = 3)
	BEGIN
		IF EXISTS(SELECT 'X' FROM [mas].[user_info] WHERE ref_role_id = @role_id)
		BEGIN
		IF ( @active_status = 1)
			BEGIN
			SET @MsgId = 4
			SET @Msg = 'The role is already mapped to a user. Please assign the user to a different role and proceed.'
			END
		END
		ELSE
		BEGIN
			UPDATE [mas].[user_role]
			SET is_deleted = @active_status
			WHERE role_id = @role_id

			SET @MsgId = 3
				
			IF (@active_status = 0)
			BEGIN
				SET @Msg = 'Role Activated Successfully.'
			END
			ELSE IF (@active_status = 1)
			BEGIN
				SET @Msg = 'Role Deactivated Successfully.'
			END
		END
	END
	COMMIT TRANSACTION
	END TRY
     BEGIN CATCH
        IF (XACT_STATE() <> 0)
            BEGIN
                ROLLBACK TRANSACTION
            END

        SET @MsgId= -1 --ERROR_NUMBER()
		SET @Msg=ERROR_MESSAGE()
		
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


