-- Exec [mas].[usp_user_info_cred_opt] 1,0,'','007',1,'TESTLA','QA','M',NULL,1,'876545656','testlaqa@gmail.com',NULL,NULL,'',NULL,1,0  -- Portal User
-- Exec [mas].[usp_user_info_cred_opt] 1,1,'','008',1,'TESTLA','EXE','F',NULL,1,'876545651','testlaexe@gmail.com',NULL,NULL,'',NULL,1,0  -- Exe User
 
CREATE Procedure [mas].[usp_user_info_cred_opt](
--declare
    @mode_id int = 0,
    @device_id    int = 0,
    @user_key varchar(64) = '',
    @user_code varchar(32)='',
    @ref_role_id    int = 0,
    @user_first_name    varchar(64) = '',
    @user_last_name    varchar(64) = '',
    @user_gender    varchar(64) = '',
    @user_dob    date = '',
    @ref_company_type    int = 0,
    @user_mobile_no    varchar(64) = '',
    @user_mail_id    varchar(64) = '',
    @is_password_expired bit = 0,
    @password_expired_on    datetime = '',
    @user_temp_password    varchar(64) = '',
    @password_expired_off    datetime = '',
    @user_id int = 0,
    @is_deleted bit = 0,
    @site_access_ids nvarchar(max) = ''
    ---- If added to param here need to update [mas].[usp_bulk_user_import_validate] store procedure also.
)
As
Begin
 
    DECLARE @MsgId INT = 0, @Msg VARCHAR(max) = '',@cur_user_id int = 0;
    Declare @EncryptPwd varbinary(200),@typetable varchar(300),@maxPIdVal INT;
    Set @ref_company_type = 1;
     DECLARE @ref_current_role_id INT;
    BEGIN TRANSACTION
    BEGIN TRY
 
    Declare @gs_map_id int = 0;
 
    Select @gs_map_id = ISNULL(max(gs_map_id),0) from [mas].[group_site_map_info];

	  SELECT previlege_id,ref_role_id,ref_header_menu,ref_child_menu,is_deleted,created_by,created_date,is_add,is_edit,is_delete,is_view,is_full_access,
				is_landingpage,is_file_upload into #@typetable
				FROM [mas].[menu_previleges] 
			    WHERE ref_role_id = @ref_role_id;
    --====== Add a new user start =========
 
    if(@mode_id = 1)
    begin
        DECLARE @maxVal INT
        SELECT @maxVal = ISNULL(max([s_no]),1) from [mas].[user_info];
 
        DBCC CHECKIDENT('[mas].[user_info]', RESEED, @maxVal)
 
        if Exists(Select * from [mas].[user_info] Where user_mail_id like '%'+@user_mail_id + '%')
        begin                
            Select @MsgId = 0, @Msg = 'Email Id already exists.';    
        end
 
        else if(@device_id = 0)    -- Portal
        begin            
 
            Declare @user_code_id int = 0,@password varbinary(200),@password_expired_date datetime;
            Declare @PatientIDPrefix varchar(64) = '', @PatientIDPadLeft varchar(64) = '000', @PatientIDSuffix varchar(64) = '';
            Select top 1 @user_code_id = convert(int,user_code) from mas.user_info Where device_id = 0 Order by convert(int,user_code) desc
            if(isnull(@user_code_id,0) = 0)
               set @user_code_id = 1;
            else
               set @user_code_id = @user_code_id + 1;
 
			   

 
           Select Top 1 @user_code =  Convert(varchar(64),@PatientIDPrefix) +     
           Case When LEN(@PatientIDPadLeft) >= LEN(@user_code_id) Then REPLICATE('0',LEN(@PatientIDPadLeft)-LEN(RTRIM(@user_code_id))) + RTRIM(@user_code_id) 
           Else RTRIM(@user_code_id) END + Convert(varchar(64),@PatientIDSuffix)
 
 
          -- Select @user_code As SiteCode
			 set @password = EncryptByPassPhrase('key', 'Welcome@2024');
			 set @password_expired_date = GETDATE() + 365;
             insert into [mas].[user_info](ref_role_id,user_code,user_first_name,user_last_name,user_gender,user_dob,ref_company_type,
             user_mobile_no,user_mail_id,password_expired_on,is_deleted,created_by,created_date,user_key,device_id,user_temp_password)
 
             Select @ref_role_id,@user_code,@user_first_name,@user_last_name,@user_gender,@user_dob,@ref_company_type,
             @user_mobile_no,@user_mail_id,@password_expired_date,0,@user_id,getutcdate(),newid(),@device_id,@password
 
             SELECT @cur_user_id = SCOPE_IDENTITY();                          
 
 
             Insert Into mas.group_site_map_info(gs_map_id,ref_site,ref_user,is_deleted,created_by,created_date)
             Select (@gs_map_id + ROW_NUMBER() Over(order by value)) as gs_map_id, value as s_id, @cur_user_id As u_id,
             0 as is_status,@user_id as cuid,GETDATE() as cdate From STRING_SPLIT(@site_access_ids, ',')
 
                
				 
				--select * from #@typetable;
					SELECT @maxPIdVal = ISNULL(max([previlege_id]),1) from [mas].[user_menu_previleges];
				INSERT INTO [mas].[user_menu_previleges] (ref_user_id,ref_header_menu,ref_child_menu,is_add,is_edit,is_delete,is_view,is_file_upload,is_full_access,previlege_id,is_landingpage,created_by,created_date)		
					select			
					@maxVal + 1,			--ISNULL(UniqueID,0), 
					ref_header_menu,
					ref_child_menu,
					is_add,
					is_edit,
					is_delete,
					is_view,
					is_file_upload,
					is_full_access,					
					@maxPIdVal + Row_number() over(order by ref_header_menu),
					is_landingpage,
					@user_id ,
					getdate()
					FROM #@typetable;
 
             Select @MsgId = 1, @Msg = 'User Info Created Successfully.' 
        end
 
 
        else if(@device_id = 1) -- Exe User
        begin                
             Select @EncryptPwd = EncryptByPassPhrase('key', @user_temp_password) 
             Select @user_code = 'EXE00' + Convert(varchar, (Isnull(Count(device_id),0) + 1))  from [mas].[user_info] Where device_id = 1
 
 
             if(isnull(@user_code,'') = '')
                set @user_code = 'EXE001';
 
 
             if Exists(Select * from mas.group_site_map_info as mgsp with(nolock)
                 Inner join mas.user_info as exe with(nolock) on mgsp.ref_user = exe.s_no
                 Where exe.device_id = 1 and exe.is_deleted = 0 and mgsp.ref_site In (Select * From STRING_SPLIT(@site_access_ids, ',')))
             begin                
                Select @MsgId = 0, @Msg = 'Site Code Already Mapped.';    
             end
             else
             begin
                 insert into [mas].[user_info](ref_role_id,user_code,user_mail_id,ref_company_type,is_password_expired,password_expired_on,password_expired_off,
                 user_temp_password, is_deleted,created_by,created_date,user_key,device_id)
 
                 Select 6,@user_code, @user_mail_id,@ref_company_type, @is_password_expired,@password_expired_on,@password_expired_off,
                 @EncryptPwd,0,@user_id,getutcdate(),newid(),@device_id                
 
                 SELECT @cur_user_id = SCOPE_IDENTITY();    
 
                 Insert Into mas.group_site_map_info(gs_map_id,ref_site,ref_user,is_deleted,created_by,created_date)
                 Select (@gs_map_id + ROW_NUMBER() Over(order by value)) as gs_map_id, value as s_id, @cur_user_id As u_id,
                 0 as is_status,@user_id as cuid,GETDATE() as cdate From STRING_SPLIT(@site_access_ids, ',')

				 	
 
 
                 Select @MsgId = 1, @Msg = 'User Info Created Successfully.'      
             end
        end
 
 
    end
 
 
--====== Add a new user end =========
 
 
--====== Edit User info start =======
 
 
    If(@mode_id = 2)
    begin 
        Select @cur_user_id = s_no from [mas].[user_info] Where user_key = @user_key;
 
 
           if Exists(Select * from [mas].[user_info] Where user_mail_id like '%'+@user_mail_id + '%')
            begin    
               Declare @Exist_User_key varchar(64)='';
 
 
               Select top 1 @Exist_User_key = user_key  from [mas].[user_info] Where user_mail_id like '%'+@user_mail_id + '%';
 
 
               if(lower(@Exist_User_key) != lower(@user_key))
                    Select @MsgId = 0, @Msg = 'Email Id already exists.';    
               else
               begin
 
            if(@device_id = 0)    -- Portal
            begin                  
			
                SET @ref_current_role_id = (SELECT  ref_role_id
                            FROM [ems_shared].[mas].[user_info]
                            WHERE s_no = @cur_user_id);
			   IF @ref_current_role_id <> @ref_role_id
				  BEGIN
				   UPDATE ump
						SET ump.ref_header_menu = tt.ref_header_menu,
						ump.is_add = tt.is_add,
						ump.is_edit = tt.is_edit,
						ump.is_delete = tt.is_delete,
						ump.is_view = tt.is_view,
						ump.is_file_upload = tt.is_file_upload,
						ump.is_full_access = tt.is_full_access,
						ump.is_landingpage = tt.is_landingpage,
						ump.is_deleted = 0,
						ump.updated_by = @user_id ,
						ump.updated_date = getdate()
						FROM [mas].[user_menu_previleges] as ump 
						INNER JOIN #@typetable as tt ON ump.ref_header_menu = tt.ref_header_menu
						WHERE ump.ref_user_id = @cur_user_id
                 
				  END
                 Update [mas].[user_info] Set ref_role_id = @ref_role_id, user_first_name = @user_first_name,user_last_name = @user_last_name,user_gender = @user_gender,
                 user_dob= @user_dob,user_mobile_no = @user_mobile_no,user_mail_id = @user_mail_id,updated_by = @user_id,updated_date =  GETDATE()
                 where s_no = @cur_user_id;
 
                 -- Inactive the previous select Site code for user 
                 Update mas.group_site_map_info Set is_deleted = 1, updated_by = @user_id, updated_date = GETDATE()
                 Where ref_user = @cur_user_id and ref_site Not In (Select * From STRING_SPLIT(@site_access_ids, ','));

				  Update mas.group_site_map_info Set is_deleted = 0, updated_by = @user_id, updated_date = GETDATE()
                 Where ref_user = @cur_user_id and ref_site  In (Select * From STRING_SPLIT(@site_access_ids, ','));
 
                 -- Newly choosed sites added.
                 Insert Into mas.group_site_map_info(gs_map_id,ref_site,ref_user,is_deleted,created_by,created_date)
                 Select (@gs_map_id + ROW_NUMBER() Over(order by value)) as gs_map_id,value as s_id, @cur_user_id As u_id,
                 0 as is_status,@user_id as cuid,GETDATE() as cdate From STRING_SPLIT(@site_access_ids, ',')
                 Where value Not In (Select ref_site from mas.group_site_map_info where ref_user = @cur_user_id)
            
				
                  
                 Select @MsgId = 1, @Msg = 'User Info Updated Successfully.' 
            end
 
 
            else if(@device_id = 1) -- Exe User
            begin                
                 Select @EncryptPwd = EncryptByPassPhrase('key', @user_temp_password);
 
                 if Exists(Select * from mas.group_site_map_info as mgsp with(nolock)
                 Inner join mas.user_info as exe with(nolock) on mgsp.ref_user = exe.s_no
                  Where exe.device_id = 1 and exe.is_deleted = 0 and mgsp.ref_site = @site_access_ids and mgsp.ref_user !=  (select s_no from mas.user_info where user_mail_id = @user_mail_id))
                 begin
 
 
                      Select @MsgId = 0, @Msg = 'Site Code Already Mapped To Another User.';    
                 end
                 else
                 begin
                     Update [mas].[user_info] Set is_password_expired = @is_password_expired ,password_expired_on = @password_expired_on,
                     password_expired_off = @password_expired_off,user_temp_password = @EncryptPwd,updated_by = @user_id,
                     updated_date = getdate() Where s_no = @cur_user_id;    
 
                     -- Inactive the previous select Site code for user 
                     Update mas.group_site_map_info Set is_deleted = 1, updated_by = @user_id, updated_date = GETDATE()
                     Where ref_user = @cur_user_id --and ref_site Not In (Select * From STRING_SPLIT(@site_access_ids, ','));
 
                    -- Newly choosed sites added.
                     Insert Into mas.group_site_map_info(gs_map_id,ref_site,ref_user,is_deleted,created_by,created_date)
                     Select (@gs_map_id + ROW_NUMBER() Over(order by value)) as gs_map_id, value as s_id, @cur_user_id As u_id,
                     0 as is_status,@user_id as cuid,GETDATE() as cdate From STRING_SPLIT(@site_access_ids, ',')
 
 
                     Select @MsgId = 1, @Msg = 'User Info Updated Successfully.'      
                 end
            end
 
 
        end
    end
 
end
 
 
--====== Edit User info end =======
 
 
 
--====== User info active status start =======
 
 
    If(@mode_id = 3)
    begin 
        Select @cur_user_id = s_no from [mas].[user_info] Where user_key = @user_key;
 
            if(@device_id = 0)    -- Portal
            begin                                    
                 Update [mas].[user_info] Set is_deleted = @is_deleted,updated_by = @user_id,updated_date =  GETDATE()
                 Where s_no = @cur_user_id;
 
                 -- Inactive the previous select Site code for user 
                 Update mas.group_site_map_info Set is_deleted = @is_deleted, updated_by = @user_id, updated_date = GETDATE()
                 Where ref_user = @cur_user_id;
 
                 Select @MsgId = 1, @Msg = 'User Info Status Updated Successfully.' 
            end
 
 
            else if(@device_id = 1) -- Exe User
            begin                
 
 
                Update [mas].[user_info] Set is_password_expired = @is_password_expired, is_deleted = @is_deleted,
                updated_by = @user_id,updated_date = getdate()  Where s_no = @cur_user_id;
 
                -- Inactive the previous select Site code for user 
                Update mas.group_site_map_info Set is_deleted = @is_deleted, updated_by = @user_id, updated_date = GETDATE()
                Where ref_user = @cur_user_id;
 
                Select @MsgId = 1, @Msg = 'User Info Status Updated Successfully.'      
 
 
            end    
    end
 
 
--====== User info active status end =======
 
 
--====== Get User info start =======
 
 
    If(@mode_id = 4)
    begin 
        Select @cur_user_id = s_no from [mas].[user_info] Where user_key = @user_key;
        Select @MsgId = count(*) from [mas].[group_site_map_info] where is_deleted = 0 and ref_user = @cur_user_id;
 
 
        Select @Msg = 'Get User Info'
    end
 drop table #@typetable;
 
--====== Get User info status end =======
 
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
 
 
End