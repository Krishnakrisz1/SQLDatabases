CREATE PROCEDURE [dbo].[allsitestatus]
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
			If(@mode_id = 1) --// Get Region Data    
 Begin    
   select * from mas.region_info as ri with(nolock)    
   Where (ISNULL(@isactive,0) = 0 Or ISNULL(ri.is_deleted,0) = case When @isactive= 2 Then 1 else 0 end)

 End    
    
 If(@mode_id = 2) --// Get Zone Data    
 Begin    
   select * from  mas.zone_info  as zi with(nolock)    
   Where zi.is_deleted = 0 and zi.ref_region = @region_id;    
 End    
    
 If(@mode_id = 3) --// Get Cluster Data    
 Begin    
   select * from  mas.cluster_info as ci with(nolock)    
   Where ci.is_deleted = 0 and ci.ref_region = @region_id  
   and ci.ref_zone = @zone_id;    
 End      
    END; -- Terminate the IF statement with a semicolon
END; -- Terminate the stored procedure with a semicolon
