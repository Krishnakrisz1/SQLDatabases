
CREATE PROCEDURE [mas].[usp_role_toggle_Status]
(
    @role_id INT = 0,
    @is_active INT = 0
)
AS
BEGIN
   -- Set the Is_Deleted column based on the ActivityStatus
    UPDATE [mas].[user_role]
    SET is_deleted = @is_active
    WHERE role_id = @role_id;

    -- Display a popup message
    DECLARE @message VARCHAR(100) = 
        CASE WHEN @is_active = 0 THEN 'Role activated.' ELSE 'Role deactivated.' END;
    RAISERROR(@message, 0, 1) WITH NOWAIT;
END

--Exec [mas].[usp_role_info_cred_opt] 2,2,3,Admin

--Select * from [mas].[user_role]
