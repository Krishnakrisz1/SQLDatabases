
-- Exec [trans].[cron_job_getdata_genset_battery_alarm]

CREATE  PROCEDURE [trans].[cron_job_getdata_genset_battery_alarm]
AS
BEGIN
WITH RankedData AS (
    SELECT
        [s_no],
        [ref_columns],
        [ref_gateway],
        [ref_gateway_code],
        [Battery_Voltage],
        [Battery_Undervoltage_Warning],
        [received_on],
        [logged_on],
        [site_id],
        [site_code],
        [received_on_utc],
        ROW_NUMBER() OVER (PARTITION BY [site_id] ORDER BY [received_on] DESC) AS rn
    FROM [ems_advance].[trans].[meter_data_BTCharger] WITH(NOLOCK)
),
LatestPerSite AS (
    SELECT *
    FROM RankedData
    WHERE rn = 1 
    AND received_on >= DATEADD(MINUTE, -13, GETDATE())
),
SiteStatus AS (
    SELECT
        s.site_id,
        CASE WHEN (
            SELECT COUNT(*)
            FROM (
                SELECT TOP 3 Battery_Voltage
                FROM [ems_advance].[trans].[meter_data_BTCharger] WITH(NOLOCK)
                WHERE site_id = s.site_id
                ORDER BY received_on DESC
            ) AS t
            WHERE t.Battery_Voltage = 0.0
        ) = 3
        THEN 1
        ELSE 0
        END AS [genset_battery_lost_status]
    FROM LatestPerSite s
)
SELECT 
    si.genset_battery_type_id,
    CASE 
        WHEN (si.genset_battery_type_id = 12 AND r.Battery_Voltage <= 10.8) 
          OR (si.genset_battery_type_id = 24 AND r.Battery_Voltage <= 21.6) 
        THEN 1
        ELSE 0
    END AS genset_battery_health_status,
    r.Battery_Undervoltage_Warning,
    ss.[genset_battery_lost_status],
    r.site_code
FROM LatestPerSite r
JOIN SiteStatus ss ON r.site_id = ss.site_id
LEFT JOIN [ems_shared].[mas].[site_info] si WITH(NOLOCK) ON r.site_id = si.site_id
ORDER BY r.[site_id]


End
