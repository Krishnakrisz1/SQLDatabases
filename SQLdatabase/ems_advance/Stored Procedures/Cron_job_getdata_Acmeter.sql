
--EXEC [ems_advance].[trans].[Cron_job_getdata_Acmeter]

-- select * from [ems_advance].[trans].[meter_data_piu] ORDER BY received_on DESC 

CREATE PROCEDURE [trans].[Cron_job_getdata_Acmeter]
AS
BEGIN
	SET NOCOUNT ON;
    WITH RankedData AS (
        SELECT
            Eb_Dg_running_status,
            m_avg_ph_v,
			m_avg_ph_i,
			m_tot_pf,
            site_code,
            CASE
                WHEN m_avg_ph_v < 222 THEN 1
                WHEN m_avg_ph_v > 250 THEN 2
                WHEN m_avg_ph_v >= 222 AND m_avg_ph_v <= 250 THEN 0
            END AS m_avg_ph_v_status,
			CASE
                WHEN m_avg_ph_i < 222 THEN 1
                WHEN m_avg_ph_i > 250 THEN 2
                WHEN m_avg_ph_i >= 222 AND m_avg_ph_i <= 250 THEN 0
            END AS m_avg_ph_i_status,
			CASE
                WHEN m_tot_pf > 0.2 THEN 0
                WHEN m_tot_pf < 0.2 THEN 1
               
            END AS m_tot_pf_status,
            ROW_NUMBER() OVER (PARTITION BY site_code ORDER BY received_on DESC) AS RowNum
        FROM
            [ems_advance].[trans].[meter_data_piu]
        WHERE
            received_on >= DATEADD(MINUTE, -10, GETDATE()) and (slave_ID = 21.0 OR modbus_timer = 21.0)
    
    )
    SELECT
        Eb_Dg_running_status,
        m_avg_ph_v,
        m_avg_ph_v_status,
		m_avg_ph_i,
		m_avg_ph_i_status,
		m_tot_pf,
		m_tot_pf_status,
		site_code
    FROM
        RankedData
    WHERE
        RowNum = 1;
END
