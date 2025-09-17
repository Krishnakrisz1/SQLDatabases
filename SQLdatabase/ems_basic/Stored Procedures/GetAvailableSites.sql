CREATE PROCEDURE [dbo].[GetAvailableSites]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        ROW_NUMBER() OVER(ORDER BY SiteCode) AS [S. No],
        SiteCode, 
        SiteName, 
        Region, 
        Zone, 
        Cluster, 
        Status,
        CASE
            WHEN Status = 'Active' THEN 1
            ELSE 0
        END AS [Active],
        CASE
            WHEN Status = 'Inactive' THEN 1
            ELSE 0
        END AS [Inactive],
        NULL AS [Action],
        NULL AS [Action icons]
    FROM 
        Site
    WHERE 
        -- Add any filters you need here
        Status IN ('Active', 'Inactive')
    ORDER BY 
        SiteCode;
END