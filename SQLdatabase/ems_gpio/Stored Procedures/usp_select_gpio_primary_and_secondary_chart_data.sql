

-- Exec [trans].[usp_select_gpio_primary_and_secondary_chart_data] 12,'','',0
CREATE PROCEDURE [trans].[usp_select_gpio_primary_and_secondary_chart_data] (
	--declare
	@site_id INT = 0
	,@p_fromdate DATE = ''
	,@p_todate DATE = ''
	,@p_month INT = 0
	)
AS
BEGIN
	-- Declare variables for table names and counters
DECLARE @tblMain VARCHAR(100),
        @tblTmpMIOdata VARCHAR(50),
        @tblTmpIOdata VARCHAR(50),
        @DataFound INT = 0,
        @DataFound1 INT = 0;

-- Create a temporary table #tblTmpMIOdata to store sensor/module data for module_id = 6 (likely MIO sensors)
SELECT si.sensor_id AS sensorid,
       si.sensor_name AS sensor,
       mci.col_name AS paramname,
       mci.col_display_name
INTO #tblTmpMIOdata
FROM [ems_shared].mas.site_sensor_map_info AS ssm WITH (NOLOCK)
LEFT JOIN [ems_shared].mas.sensor_info AS si WITH (NOLOCK) 
    ON si.sensor_id = ssm.ref_sensor_id AND ssm.is_display = 1
LEFT JOIN [ems_shared].mas.module_columns_info AS mci WITH (NOLOCK) 
    ON mci.ref_module = ssm.ref_module_id
WHERE ref_module_id = 6 -- Filter for Module ID 6
  AND mci.is_display = 1
  AND ssm.ref_site = @site_id -- Filter by site
  AND mci.col_name LIKE 'm_rtd%' -- Filter columns starting with 'm_rtd'
  AND mci.col_name IS NOT NULL;

-- Count number of records in MIO temp table
DECLARE @M_COUNT INT = 0;
SELECT @M_COUNT = COUNT(*) FROM #tblTmpMIOdata;

-- Create a temporary table #tblTmpIOdata to store sensor/module data for module_id = 4 (likely IO sensors)
SELECT si.sensor_id AS sensorid,
       si.sensor_name AS sensor,
       mci.col_name AS paramname,
       mci.col_display_name
INTO #tblTmpIOdata
FROM [ems_shared].mas.site_sensor_map_info AS ssm WITH (NOLOCK)
LEFT JOIN [ems_shared].mas.sensor_info AS si WITH (NOLOCK) 
    ON si.sensor_id = ssm.ref_sensor_id AND ssm.is_display = 1
LEFT JOIN [ems_shared].mas.module_columns_info AS mci WITH (NOLOCK) 
    ON mci.ref_module = ssm.ref_module_id
WHERE ref_module_id = 4 -- Filter for Module ID 4
  AND mci.is_display = 1
  AND SSM.ref_site = @site_id -- Filter by site
  AND mci.col_name LIKE 'm_rtd%' -- Filter columns starting with 'm_rtd'
  AND mci.col_name IS NOT NULL;

-- Count number of records in IO temp table
DECLARE @I_COUNT INT = 0;
SELECT @I_COUNT = COUNT(*) FROM #tblTmpIOdata;

-- Variable declarations for dynamic queries and final output tables
DECLARE @SetQuery NVARCHAR(max) = '',
        @SetQuery1 NVARCHAR(max) = '',
        @ColToSelect NVARCHAR(max) = '',
        @ColToSelect1 NVARCHAR(max) = '',
        @miotbl VARCHAR(50),
        @iotbl VARCHAR(50);

-- Define cutoff time: last 36 hours from current time
DECLARE @CutoffTime DATETIME = DATEADD(HOUR, -36, GETDATE());

-- Populate #miotbl with aggregated MIO sensor data from gpio_data_primary (last 36 hours)
SELECT 2 AS rowaffect,
       CONVERT(DATETIME, received_on) AS 'TransDate',
       CAST(AVG(m_rtd1) AS DECIMAL(18, 2)) AS mio_m_rtd1,
       CAST(AVG(m_rtd2) AS DECIMAL(18, 2)) AS mio_m_rtd2,
       0.00 AS io_m_rtd1,
       0.00 AS io_m_rtd2
INTO #miotbl
FROM [trans].[gpio_data_primary] WITH (NOLOCK)
WHERE site_id = @site_id
  AND m_rtd3 = 0.0 -- Optional filter based on m_rtd3 value
  AND received_on >= @CutoffTime -- Filter for last 36 hours
GROUP BY CAST(received_on AS DATETIME)
ORDER BY received_on DESC;

-- Populate #iotbl with aggregated IO sensor data from gpio_data_secondary (last 36 hours)
SELECT 2 AS rowaffect,
       CONVERT(DATETIME, received_on) AS 'TransDate',
       CAST(AVG(m_rtd1) AS DECIMAL(18, 2)) AS io_m_rtd1,
       CAST(AVG(m_rtd2) AS DECIMAL(18, 2)) AS io_m_rtd2,
       0.00 AS mio_m_rtd1,
       0.00 AS mio_m_rtd2
INTO #iotbl
FROM [trans].[gpio_data_secondary] WITH (NOLOCK)
WHERE site_id = @site_id
  AND m_rtd3 = 0.0 -- Optional filter based on m_rtd3 value
  AND received_on >= @CutoffTime -- Filter for last 36 hours
GROUP BY CAST(received_on AS DATETIME)
ORDER BY received_on DESC;

-- Table variable to combine and format the final output
DECLARE @tbldemo TABLE (
    rowaffect INT,
    TransDate DATETIME,
    formatted_received_on DATE,
    mio_m_rtd1 DECIMAL(18, 2) NULL,
    mio_m_rtd2 DECIMAL(18, 2) NULL,
    io_m_rtd1 DECIMAL(18, 2) NULL,
    io_m_rtd2 DECIMAL(18, 2) NULL
);

-- Insert minute-wise combined data into @tbldemo using FULL JOIN between MIO and IO data
INSERT INTO @tbldemo (
    rowaffect,
    TransDate,
    mio_m_rtd1,
    mio_m_rtd2,
    io_m_rtd1,
    io_m_rtd2,
    formatted_received_on
)
SELECT COALESCE(m.rowaffect, i.rowaffect) AS rowaffect,
       COALESCE(m.TransDate, i.TransDate) AS TransDate,
       m.mio_m_rtd1,
       m.mio_m_rtd2,
       i.io_m_rtd1,
       i.io_m_rtd2,
       CAST(COALESCE(m.TransDate, i.TransDate) AS DATE) AS formatted_received_on
FROM (
    -- Aggregate MIO data by minute
    SELECT MIN(rowaffect) AS rowaffect,
           DATEADD(MINUTE, DATEDIFF(MINUTE, 0, TransDate), 0) AS TransDate,
           AVG(mio_m_rtd1) AS mio_m_rtd1,
           AVG(mio_m_rtd2) AS mio_m_rtd2
    FROM #miotbl
    WHERE TransDate IS NOT NULL
      AND TransDate >= @CutoffTime -- Ensure only last 36 hours
    GROUP BY DATEADD(MINUTE, DATEDIFF(MINUTE, 0, TransDate), 0)
) AS m
FULL JOIN (
    -- Aggregate IO data by minute
    SELECT MIN(rowaffect) AS rowaffect,
           DATEADD(MINUTE, DATEDIFF(MINUTE, 0, TransDate), 0) AS TransDate,
           AVG(io_m_rtd1) AS io_m_rtd1,
           AVG(io_m_rtd2) AS io_m_rtd2
    FROM #iotbl
    WHERE TransDate IS NOT NULL
      AND TransDate >= @CutoffTime -- Ensure only last 36 hours
    GROUP BY DATEADD(MINUTE, DATEDIFF(MINUTE, 0, TransDate), 0)
) AS i ON m.TransDate = i.TransDate;

-- Final select: return all data from the last 36 hours, ordered by timestamp
SELECT *
FROM @tbldemo
WHERE TransDate >= @CutoffTime
ORDER BY TransDate asc;

-- Clean up temporary tables
DROP TABLE #tblTmpMiodata;
DROP TABLE #tblTmpIOdata;
DROP TABLE #miotbl;
	DROP TABLE #iotbl;
END

