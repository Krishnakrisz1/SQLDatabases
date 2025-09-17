
-- Exec [mas].[usp_get_max_alert_code]
CREATE PROCEDURE [mas].[usp_get_max_alert_code]
AS
BEGIN
    SET NOCOUNT ON;

    WITH AlertPrefix AS (
        SELECT 
            ref_device,
            alert_code,
            battery_type_id,
            -- Extract prefix (all leading non-digit characters)
            LEFT(alert_code, PATINDEX('%[0-9]%', alert_code) - 1) AS alert_prefix
        FROM [ems_shared].[mas].[alert_info]
        WHERE LEFT(alert_code, PATINDEX('%[0-9]%', alert_code) - 1) <> 'SITE'
    ),
    AlertNumber AS (
        SELECT 
            ref_device,
            battery_type_id,
            alert_prefix,
            MAX(CAST(SUBSTRING(alert_code, LEN(alert_prefix) + 1, LEN(alert_code)) AS INT)) AS max_number
        FROM AlertPrefix
        GROUP BY ref_device, battery_type_id, alert_prefix
    ),
    ConditionalBTMOD AS (
        -- Only add BTMOD if no record exists for ref_device = 10 and battery_type_id = 3
        SELECT 
            10 AS ref_device,
            3 AS battery_type_id,
            'BTMOD' AS alert_prefix,
            'BTMOD001' AS next_alert_code
        WHERE NOT EXISTS (
            SELECT 1
            FROM [ems_shared].[mas].[alert_info]
            WHERE ref_device = 10 AND battery_type_id = 3
        )
    ),
    ConditionalHeatEx AS (
        -- Only add HEX if no record exists for ref_device = 8
        SELECT 
            8 AS ref_device,
            0 AS battery_type_id,
            'HEX' AS alert_prefix,
            'HEX001' AS next_alert_code
        WHERE NOT EXISTS (
            SELECT 1
            FROM [ems_shared].[mas].[alert_info]
            WHERE ref_device = 8
        )
    )
    SELECT 
        ref_device,
        battery_type_id,
        alert_prefix,
        max_alert_code
    FROM (
        SELECT ref_device, battery_type_id, alert_prefix, alert_prefix + RIGHT('000' + CAST((max_number + 1) AS VARCHAR(10)), 3) AS max_alert_code FROM AlertNumber
        UNION ALL
        SELECT ref_device, battery_type_id, alert_prefix, next_alert_code FROM ConditionalBTMOD
        UNION ALL
        SELECT ref_device, battery_type_id, alert_prefix, next_alert_code FROM ConditionalHeatEx
    ) AS CombinedResults
    ORDER BY ref_device, battery_type_id, alert_prefix;
END