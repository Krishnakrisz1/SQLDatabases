
-- Exec [trans].[cron_job_getdata_grid_voltage_and_pf_alarm]

CREATE PROCEDURE [trans].[cron_job_getdata_grid_voltage_and_pf_alarm]
AS
BEGIN

WITH LatestData AS (
    SELECT 
        md.m_rv,
        md.m_yv,
        md.m_bv,
        md.m_tot_pf,
        md.site_id,
        md.site_code,
        md.received_on,
        ROW_NUMBER() OVER (PARTITION BY md.site_id ORDER BY md.received_on DESC) AS rn
    FROM trans.meter_data_piu md WITH(NOLOCK)
    WHERE (
        md.slave_ID IN (SELECT CAST(value AS INT) FROM STRING_SPLIT('21,43', ','))
        OR
        md.modbus_timer IN (SELECT CAST(value AS INT) FROM STRING_SPLIT('21,43', ','))
    ) 
    AND md.site_id IS NOT NULL
     AND md.received_on >= DATEADD(MINUTE, -10, GETDATE())
)
SELECT 
    t.m_rv,
    t.m_yv,
    t.m_bv,
    t.m_tot_pf,
    CASE
        WHEN t.m_rv <= ai.alert_set_val OR t.m_yv <= ai.alert_set_val OR t.m_bv <= ai.alert_set_val THEN 1
        WHEN t.m_rv >= ai.alert_clear_val OR t.m_yv >= ai.alert_clear_val OR t.m_bv >= ai.alert_clear_val THEN 0
        ELSE NULL
    END AS voltage_low_alert_status,
    CASE
        WHEN t.m_rv >= aif.alert_set_val OR t.m_yv >= aif.alert_set_val OR t.m_bv >= aif.alert_set_val THEN 1
        WHEN t.m_rv <= aif.alert_clear_val OR t.m_yv <= aif.alert_clear_val OR t.m_bv <= aif.alert_clear_val THEN 0
        ELSE NULL
    END AS voltage_high_alert_status,
    CASE
        WHEN t.m_tot_pf <= ailp.alert_set_val THEN 1
        WHEN t.m_tot_pf >= ailp.alert_clear_val THEN 0
        ELSE NULL
    END AS low_pf_alert_status,
    CASE
        WHEN t.m_tot_pf >= aihp.alert_set_val THEN 1
        WHEN t.m_tot_pf <= aihp.alert_clear_val THEN 0
        ELSE NULL
    END AS high_pf_alert_status,
    t.site_id,
    t.site_code,
    t.received_on
FROM LatestData t
LEFT JOIN [ems_shared].[mas].[alert_info] ai WITH(NOLOCK) ON ai.alert_id = 18
LEFT JOIN [ems_shared].[mas].[alert_info] aif WITH(NOLOCK) ON aif.alert_id = 19
LEFT JOIN [ems_shared].[mas].[alert_info] ailp WITH(NOLOCK) ON ailp.alert_id = 20   
LEFT JOIN [ems_shared].[mas].[alert_info] aihp WITH(NOLOCK) ON aihp.alert_id = 21   
WHERE t.rn = 1
ORDER BY t.site_id;



END

