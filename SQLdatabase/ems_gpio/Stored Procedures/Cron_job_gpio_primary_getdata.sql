
-- EXEC [ems_gpio].[trans].[Cron_job_gpio_primary_getdata]


CREATE PROCEDURE [trans].[Cron_job_gpio_primary_getdata]
AS
BEGIN
	SET NOCOUNT ON;
    

    -- Use a Common Table Expression (CTE) to rank the data by site_code and received_on
   WITH RankedData AS (
        SELECT
            m_ip1, m_ip2, m_ip3, m_ip4, m_ip5, m_ip6, m_ip7, m_ip8, m_r1, m_r2, m_r3, m_r4, m_r5,m_r6,m_r8,site_code,site_id,m_rtd1,
            ROW_NUMBER() OVER (PARTITION BY site_code ORDER BY received_on DESC) AS RowNum
        FROM
            [trans].[gpio_data_primary]  
        WHERE
            received_on >= DATEADD(minute, -10, GETDATE())
    )
    SELECT
        m_ip1, m_ip2, m_ip3, m_ip4, m_ip5, m_ip6, m_ip7, m_ip8, m_r1, m_r2, m_r3, m_r4, m_r5, m_r6,m_r8, site_code,site_id,m_rtd1
    FROM
        RankedData
    WHERE
        RowNum = 1; 
END
