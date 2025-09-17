CREATE PROCEDURE [dbo].[FetchUserInfoColumns]
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT s_no, ref_role_id, user_code, user_first_name FROM User_info;
END;
