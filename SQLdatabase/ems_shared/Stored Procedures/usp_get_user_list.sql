
--- exec [mas].[usp_get_user_list]  3,0
CREATE PROCEDURE [mas].[usp_get_user_list]
(    
    @ref_role_id int = 0,    
    @active_status int = 0  -- 0 = All,  1 = Active, 2 = Inactive 
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT s_no, ref_role_id, user_code, is_deleted, concat(user_first_name, user_last_name) as user_name 
	from [mas].[user_info] with(nolock) where ref_role_id= @ref_role_id 
And device_id = 0
	And (ISNULL(@active_status,0) = 0 Or is_deleted =  case when @active_status = 1 then 0 when @active_status = 2 then 1 end) and is_deleted =0
	   
END;
