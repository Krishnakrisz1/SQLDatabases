-- Exec [mas].[usp_verify_user_validation] 'superadmin@gmail.com','Welcome@2023',0  
-- Exec [mas].[usp_verify_user_validation]  'sitemanager@gmail.com','Welcome@2024',0  
-- Exec [mas].[usp_verify_user_validation] 'technician@gmail.com','Technician1@123',1  
-- Exec [mas].[usp_verify_user_validation] 'testlaqa@gmail.com','Welcome@2023',0 
CREATE Procedure [mas].[usp_verify_user_validation]  
(

 @useremailid varchar(256) = '',  
 @userpassword varchar(256) = '',  
 @device_id int = 0    
)  
As  
Begin  
  
 If Exists(Select * from mas.user_info as mui with(nolock) Where mui.is_deleted = 0 And Lower(mui.user_mail_id) = Lower(@useremailid) And device_id = @device_id)  
 Begin  
  
  If Exists(Select * from mas.user_info as mui with(nolock) Where mui.is_deleted = 0 And Lower(mui.user_mail_id) = Lower(@useremailid) And is_password_expired = 0 And password_expired_on >= GETDATE())  
  Begin  
    If Exists(Select * from mas.user_info as mui with(nolock) Where mui.is_deleted = 0 And Lower(mui.user_mail_id) = Lower(@useremailid) And is_password_expired = 0 And password_expired_on >= GETDATE() And DecryptByPassPhrase('key',user_temp_password) = @userpassword )  
	BEGIN
		 Declare @EncryptPwd varbinary(200);  
		 DECLARE @Password VARCHAR(64);
		SET @Password = 'Welcome@2024'; -- Hardcoded password 
		Update [ems_shared].[mas].[user_info] set last_login_datetime  = GETDATE()
		where user_mail_id = @useremailid;
		 --Select @Encrypt = EncryptByPassPhrase('key', @userpassword)   
		 Select @EncryptPwd = EncryptByPassPhrase('key', @Password) 
		 Select case when Isnull(mui.s_no,0) != 0 then mui.s_no else 0 end as is_affected,  
		 case when Isnull(mui.s_no,0) != 0 then mui.user_first_name else 'Not found user' end as errormsg,   
		 mui.s_no, mui.user_key, mui.ref_role_id, mui.user_code, mui.user_first_name, mui.user_last_name,     
		 mui.user_gender, mui.user_dob, mui.ref_company_type, mui.user_mobile_no, mui.user_mail_id, mui.user_pin_no,  
		 mui.is_manager, mur.role_id,  mur.role_name,  
		 DATEDIFF(MINUTE,GetDate(),password_expired_on) As login_allow_minutes,
		 --Convert(Datetime,DATEADD(MINUTE,15,(SYSDATETIMEOFFSET() AT TIME ZONE 'Singapore Standard Time')))
		 Convert(Datetime,SYSDATETIMEOFFSET() AT TIME ZONE 'Singapore Standard Time') as exe_logoutTime,
		 isnull(ump.is_landingpage,isNull(mp.is_landingpage,0)) as is_landingpage, isnull(ump.ref_header_menu,isNULL(mp.ref_header_menu,0)) as header_menu_id,
		 mci.logo_path,mui.is_dark_theme
		 from mas.user_info as mui with(nolock)    
		 left join mas.user_role as mur with(nolock) on mui.ref_role_id = mur.role_id      
		 left join mas.user_menu_previleges as ump with(nolock) on mui.s_no = ump.ref_user_id and ump.is_landingpage = 1 and ump.ref_user_id = 1
		 left join mas.menu_previleges as mp with(nolock) on mur.role_id = mp.ref_role_id and mp.is_landingpage = 1 and mp.ref_role_id = 1
		 left join mas.company_info as mci with(nolock) on mci.company_id = mui.ref_company_type  
		 Where mui.is_deleted = 0  And Lower(mui.user_mail_id) = Lower(@useremailid)        
		And DecryptByPassPhrase('key',user_temp_password) = DecryptByPassPhrase('key',@EncryptPwd)  
		 And is_password_expired = 0 And password_expired_on >= GETDATE(); 
	END
	ELSE 
	BEGIN
	 Select 0 As is_affected, 'Invalid Password - Please Contact System Administrator.' as errormsg;  
	END
  End  
  Else  
  Begin  
   Select 0 As is_affected, 'Login session expired. contact your System Administrator.' as errormsg;  
  End  
 End  
 Else  
 Begin  
    Select 0 As is_affected, 'You don''t have access. contact System Administrator.' as errormsg;  
 End     
End; 