-- Exec [mas].[usp_get_user_temp_pwd] 'BF3CEBBB-7BD0-4EB4-A246-FC993D29DAEA'
CREATE Procedure [mas].[usp_get_user_temp_pwd](
	@user_key varchar(64) = ''
)
As
Begin

	Select user_temp_password,
	convert(varchar(200),DecryptByPassPhrase('key',Convert(varbinary(200),user_temp_password))) as decrypt_pwd
	From mas.user_info where user_key = @user_key;  
End
