
-- EXEC [ems_advance].[trans].[Cron_job_getdata]


CREATE PROCEDURE [trans].[Cron_job_getdata]
AS
BEGIN
	SET NOCOUNT ON;
    WITH RankedData AS (
        SELECT
            m_ip1, m_ip2, m_ip3, m_ip4, m_ip5, m_ip6, m_ip7, m_ip8, m_r1, m_r2, m_r3, m_r4, m_r5,m_r6,m_r8,site_code,
            ROW_NUMBER() OVER (PARTITION BY site_code ORDER BY received_on DESC) AS RowNum
        FROM
            [ems_advance].[trans].[meter_data_mio]
        WHERE
            received_on >= DATEADD(minute, -10, GETDATE())
    )
    SELECT
        m_ip1, m_ip2, m_ip3, m_ip4, m_ip5, m_ip6, m_ip7, m_ip8, m_r1, m_r2, m_r3, m_r4, m_r5, m_r6,m_r8, site_code
    FROM
        RankedData
    WHERE
        RowNum = 1;
END
