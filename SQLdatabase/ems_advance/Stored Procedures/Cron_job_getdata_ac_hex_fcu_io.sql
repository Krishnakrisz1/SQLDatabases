
-- EXEC [ems_advance].[trans].[Cron_job_getdata_ac_hex_fcu_io]

CREATE PROCEDURE [trans].[Cron_job_getdata_ac_hex_fcu_io]
AS
BEGIN
	SET NOCOUNT ON;
    WITH RankedData AS (
        SELECT
            m_ip3, m_ip4, m_ip5, m_ip6, m_ip7, m_ip8, site_code,
            ROW_NUMBER() OVER (PARTITION BY site_code ORDER BY received_on DESC) AS RowNum
        FROM
            [ems_advance].[trans].[meter_data_io]
        WHERE
            received_on >= DATEADD(minute, -10, GETDATE())
    )
    SELECT
        m_ip3, m_ip4, m_ip5, m_ip6, m_ip7, m_ip8, site_code
    FROM
        RankedData
    WHERE
        RowNum = 1;
END