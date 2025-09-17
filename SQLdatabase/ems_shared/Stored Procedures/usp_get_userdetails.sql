-- Exec [mas].[usp_get_userdetails] 'superadmin@gmail.com',0,'',''
-- Exec [mas].[usp_get_userdetails] '',3,'',''
-- Exec [mas].[usp_get_userdetails] '',0,'','7898653565'
CREATE procedure [mas].[usp_get_userdetails]
(
	@useremailid varchar(256) = '',
	@userid int = 0,
	@userkey varchar(64) = '',
	@mobileno varchar(64) = ''
)
As
Begin

		Select 
		mui.s_no,
		mui.user_key,
		mui.ref_role_id,
		mui.user_code,
		mui.user_first_name,
		mui.user_last_name,
		mui.user_gender,
		mui.user_dob,
		mui.ref_company_type,
		mui.user_mobile_no,
		mui.user_mail_id,
		mui.user_pin_no,
		mui.is_manager,
		mur.role_id,
		mur.role_name

		from mas.user_info as mui with(nolock)

		inner join mas.user_role as mur with(nolock) on mui.ref_role_id = mur.role_id

		Where mui.is_deleted = 0 --And mui.user_mail_id = @useremailid
		And (ISNULL(@useremailid,'') = '' Or lower(mui.user_mail_id) = LOWER(@useremailid))

		AND (ISNULL(@userid,0) = 0 Or mui.s_no = @userid)

		AND (ISNULL(@userkey,'') = '' Or mui.user_key = @userkey)
		AND (ISNULL(@mobileno,'') = '' Or mui.user_mobile_no = @mobileno)

End;

-- Select * from mas.user_info
