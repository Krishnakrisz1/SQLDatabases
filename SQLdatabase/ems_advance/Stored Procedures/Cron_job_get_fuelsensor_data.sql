-- EXEC [trans].[Cron_job_get_fuelsensor_data]
CREATE PROCEDURE [trans].[Cron_job_get_fuelsensor_data]
AS
BEGIN
SET NOCOUNT ON;
	DECLARE  @tmptblGetLastTenMinsData varchar(255), @tmptblMasterData varchar(255);
	WITH RankedData AS (
        SELECT
			site_id, m_fuel,site_code,
            ROW_NUMBER() OVER (PARTITION BY site_code ORDER BY received_on DESC) AS RowNum
        FROM
            [ems_advance].[trans].[meter_data_fuel]
        WHERE
            received_on >= DATEADD(minute, -10, GETDATE())
    )
    SELECT
         site_id, m_fuel, site_code		 
		INTO #tmptblGetLastTenMinsData
    FROM
        RankedData
    WHERE
        RowNum = 1;

	SELECT tmtb.site_id,
    tmtb.m_fuel,
    sftt.height as fuel_tank_capacity,
     FORMAT((tmtb.m_fuel / sftt.height * 100), 'N2') AS remining_percentage,
    CASE 
        WHEN (tmtb.m_fuel / sftt.height * 100) <= 20 THEN 1
        ELSE 0
    END AS is_below_critical,
    sftt.site_code
FROM 
    #tmptblGetLastTenMinsData AS tmtb
INNER JOIN [ems_shared].[mas].[site_fuel_tank_measurement_info] AS sftt WITH (NOLOCK) ON sftt.ref_site_id = tmtb.site_id

WHERE 
    sftt.is_deleted = 0;
END