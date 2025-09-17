
--EXEC [ems_advance].[trans].[Cron_job_getdata]


CREATE PROCEDURE [trans].[Cron_job_getdateACB_tripdetails]
AS
BEGIN

   SET NOCOUNT ON;
    WITH RankedData AS (
        SELECT
            m_ip5, m_ip6,m_r5,m_r6, site_code,
            ROW_NUMBER() OVER (PARTITION BY site_code ORDER BY received_on DESC) AS RowNum
        FROM
            [ems_advance].[trans].[meter_data_mio]
        WHERE
            received_on >= DATEADD(minute, -10, GETDATE())
    )
    SELECT
        m_ip5, m_ip6,m_r5,m_r6, site_code
    FROM
        RankedData
    WHERE
        RowNum = 1;
END

