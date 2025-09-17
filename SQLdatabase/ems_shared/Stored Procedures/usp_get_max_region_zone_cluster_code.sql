-- Exec [mas].[usp_get_max_region_zone_cluster_code] 
CREATE PROCEDURE [mas].[usp_get_max_region_zone_cluster_code] 
AS
BEGIN
SELECT
    (SELECT
        'R' + RIGHT('000' + CAST(
            ISNULL(MAX(CAST(SUBSTRING(region_code, 2, LEN(region_code) - 1) AS INT)), 0) + 1
            AS VARCHAR(10)
        ), 3)
     FROM [ems_shared].[mas].[region_info] with(nolock)
     WHERE LEFT(region_code, 1) = 'R'
       AND ISNUMERIC(SUBSTRING(region_code, 2, LEN(region_code) - 1)) = 1
    ) AS max_region_code,

    (SELECT
        'Z' + RIGHT('000' + CAST(
            ISNULL(MAX(CAST(SUBSTRING(zone_code, 2, LEN(zone_code) - 1) AS INT)), 0) + 1
            AS VARCHAR(10)
        ), 3)
     FROM [ems_shared].[mas].[zone_info] with(nolock)
     WHERE LEFT(zone_code, 1) = 'Z'
       AND ISNUMERIC(SUBSTRING(zone_code, 2, LEN(zone_code) - 1)) = 1
    ) AS max_zone_code,

    (SELECT
        'C' + RIGHT('000' + CAST(
            ISNULL(MAX(CAST(SUBSTRING(cluster_code, 2, LEN(cluster_code) - 1) AS INT)), 0) + 1
            AS VARCHAR(10)
        ), 3)
     FROM [ems_shared].[mas].[cluster_info] with(nolock)
     WHERE LEFT(cluster_code, 1) = 'C'
       AND ISNUMERIC(SUBSTRING(cluster_code, 2, LEN(cluster_code) - 1)) = 1
    ) AS max_cluster_code

END