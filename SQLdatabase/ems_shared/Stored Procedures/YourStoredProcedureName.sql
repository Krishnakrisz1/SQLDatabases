CREATE PROCEDURE [dbo].[YourStoredProcedureName]
(
    @user_id int = 0,
    @mode_id int = 1,
    @region_id int = 0,
    @zone_id int = 0,
    @searchtext varchar(128) = '',
    @isactive int = 1
)
AS
BEGIN
    -- Your stored procedure code goes here
    DECLARE @some_other_variable int -- Declare a new variable with a unique name
    
    -- Example of using input parameters in a stored procedure
    IF (@mode_id = 1)
    BEGIN
        SELECT *
        FROM YourTable
        WHERE user_id = @user_id
            AND region_id = @region_id
            AND zone_id = @zone_id
            AND isactive = @isactive
            AND (searchtext = '' OR searchtext LIKE '%' + @searchtext + '%')
    END; -- Terminate the IF statement with a semicolon
END; -- Terminate the stored procedure with a semicolon
