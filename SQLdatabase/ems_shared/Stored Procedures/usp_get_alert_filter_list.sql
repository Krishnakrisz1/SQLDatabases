
-- Exec  [mas].[usp_get_alert_filter_list] '1','all'
CREATE PROCEDURE [mas].[usp_get_alert_filter_list]
(
    @gateway_type VARCHAR(5), 
    @device_id    VARCHAR(5) 
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        ai.alert_id,
        ai.alert_code,
        CASE 
            WHEN bt.battery_type IS NOT NULL
                 AND LTRIM(RTRIM(ai.gateway_type_list)) = '4'
            THEN ai.alert_desc + ' - ' + bt.battery_type
            ELSE ai.alert_desc
        END AS alert_desc,
        ai.gateway_type_list,
        ai.ref_device AS device_id,
        ai.battery_type_id
    FROM 
        ems_shared.mas.alert_info AS ai WITH(NOLOCK)
        LEFT JOIN ems_shared.mas.battery_type AS bt WITH(NOLOCK) 
               ON bt.battery_type_id = ai.battery_type_id
    WHERE 
        @gateway_type IN (
            SELECT LTRIM(RTRIM(value)) 
            FROM STRING_SPLIT(ai.gateway_type_list, ',')
        )
        AND 
        (
            @device_id = 'all' 
            OR ai.ref_device IN (
                SELECT LTRIM(RTRIM(value)) 
                FROM STRING_SPLIT(@device_id, ',')
            )
        );
END

