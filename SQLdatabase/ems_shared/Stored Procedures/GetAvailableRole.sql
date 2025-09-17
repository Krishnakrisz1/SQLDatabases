CREATE PROCEDURE GetAvailableRole
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM Roles)
    BEGIN
        SELECT RoleName, RoleDescription
        FROM Roles;
    END
    ELSE
    BEGIN
        SELECT 'No data found' AS Message;
    END
END
