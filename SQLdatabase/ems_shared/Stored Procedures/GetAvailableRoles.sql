CREATE PROCEDURE [dbo].[GetAvailableRoles]
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS(SELECT 1 FROM Roles)
    BEGIN
        SELECT RoleName, RoleDescription, 'Edit' AS [Action], 'Edit Icon' AS [Action Icon], 'Delete' AS [Action], 'Delete Icon' AS [Action Icon]
        FROM Roles;
    END
    ELSE
    BEGIN
        SELECT 'No data found' AS RoleName, '' AS RoleDescription, '' AS [Action], '' AS [Action Icon], '' AS [Action], '' AS [Action Icon];
    END
END
