--  EXEC [trans].[usp_get_aircon_report] 12, '2025-07-01','2025-07-04'
CREATE PROCEDURE [trans].[usp_get_aircon_report]
    @site_id INT,
    @start_date DATETIME,
    @end_date DATETIME
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE 
        @cabin_count INT,
        @cabina_count INT,
        @cabinb_count INT,
        @ref_gateway INT = 0,
        @max_tempa INT = 0,
        @min_tempa INT = 0,
        @max_tempb INT = 0,
        @min_tempb INT = 0;

    SELECT @ref_gateway = ref_gateway 
    FROM [ems_shared].[mas].[site_info] WITH (NOLOCK)
    WHERE site_id = @site_id;

    SELECT @cabin_count = COUNT(*)
    FROM [ems_gpio].[mas].[site_cabin_info] WITH (NOLOCK)
    WHERE site_id = @site_id AND is_deleted = 0;

    PRINT @cabin_count;

    DECLARE @SlaveIDs TABLE (
        cabin_id INT,
        cabin_name VARCHAR(10),
        aircon_name VARCHAR(20),
        aircon_id INT,
        IDList NVARCHAR(MAX)
    );

    IF (@cabin_count >= 1)
    BEGIN
        SELECT @cabina_count = aircon_count, @max_tempa = max_temp, @min_tempa = min_temp
        FROM [ems_gpio].[mas].[site_cabin_info] WITH (NOLOCK)
        WHERE site_id = @site_id AND cabin_id = 1;

        IF (@cabina_count >= 1) INSERT INTO @SlaveIDs VALUES (1, 'Cabin A', 'Aircon 1', 1, '22,44');
        IF (@cabina_count >= 2) INSERT INTO @SlaveIDs VALUES (1, 'Cabin A', 'Aircon 2', 2, '23,45');
        IF (@cabina_count >= 3) INSERT INTO @SlaveIDs VALUES (1, 'Cabin A', 'Aircon 3', 3, '24,46');
        IF (@cabina_count >= 4) INSERT INTO @SlaveIDs VALUES (1, 'Cabin A', 'Aircon 4', 4, '25,47');
    END

    IF (@cabin_count >= 2)
    BEGIN
        SELECT @cabinb_count = aircon_count, @max_tempb = max_temp, @min_tempb = min_temp
        FROM [ems_gpio].[mas].[site_cabin_info] WITH (NOLOCK)
        WHERE site_id = @site_id AND cabin_id = 2;

        IF (@cabinb_count >= 1) INSERT INTO @SlaveIDs VALUES (2, 'Cabin B', 'Aircon 1', 1, '26,48');
        IF (@cabinb_count >= 2) INSERT INTO @SlaveIDs VALUES (2, 'Cabin B', 'Aircon 2', 2, '27,49');
        IF (@cabinb_count >= 3) INSERT INTO @SlaveIDs VALUES (2, 'Cabin B', 'Aircon 3', 3, '28,50');
        IF (@cabinb_count >= 4) INSERT INTO @SlaveIDs VALUES (2, 'Cabin B', 'Aircon 4', 4, '29,51');
    END

    SELECT 
        s.cabin_id, s.cabin_name, s.aircon_name, s.aircon_id, md.ref_gateway, md.site_id, md.site_code, md.m_rtd1, md.m_rtd2,
        CASE WHEN cabin_id = 1 THEN @max_tempa
             WHEN cabin_id = 2 THEN @max_tempb
        END AS max_temp,
        CASE WHEN cabin_id = 1 THEN @min_tempa
             WHEN cabin_id = 2 THEN @min_tempb
        END AS min_temp,
        CONCAT(CONVERT(VARCHAR(30), md.received_on, 103), ' ', CONVERT(VARCHAR(30), md.received_on, 108)) as received_on,
        md.received_on AS received_on1,
        md.received_on_utc,
        md.moule_id,
        md.Eb_Dg_running_status,
        md.m_eb_run_hr as running_hours,
        CASE 
            WHEN TRY_CAST(md.m_yi AS DECIMAL(10,2)) > 0 THEN 'ON'
            ELSE 'OFF'
        END AS aircon_status,
        md.m_rv as r_voltage,
        md.m_yv as y_voltage,
        md.m_bv as b_voltage,
        md.m_ri as r_current,
        md.m_yi as y_current,
        md.m_bi as b_current,
        md.m_tot_kw as site_power_consumption,
        md.m_eb_kwh as total_energy_consumption,
        CAST('null' AS VARCHAR(50)) AS running_status_val,
        CASE 
            WHEN md.m_rv = 0.0 AND md.m_yv > 0.0 AND md.m_bv = 0.0 THEN 'Single Phase'
            WHEN md.m_rv > 0.0 AND md.m_yv > 0.0 AND md.m_bv > 0.0 THEN 'Three Phase'
            ELSE ''
        END as site_type
    INTO #temp_aircon_data
    FROM ems_advance.trans.meter_data_piu md WITH(NOLOCK)
    JOIN @SlaveIDs s
        ON md.ref_gateway = @ref_gateway
       AND (
            md.slave_ID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(s.IDList, ','))
            OR md.modbus_timer IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(s.IDList, ','))
           )
    WHERE CAST(md.received_on AS DATE) BETWEEN @start_date AND @end_date
    ORDER BY md.received_on DESC;

    SELECT 
        j.id, 
        j.val
    INTO #module_column_info
    FROM [ems_shared].[mas].[module_columns_info] mci WITH (NOLOCK)
    CROSS APPLY OPENJSON(mci.json_data)
        WITH (
            id VARCHAR(10) '$.id',
            val VARCHAR(10) '$.value'
        ) AS j
    WHERE mci.ref_module = 3
      AND mci.col_name = 'Eb_Dg_running_status';

    UPDATE tad
    SET tad.running_status_val = mci.val
    FROM #temp_aircon_data AS tad 
    LEFT JOIN #module_column_info mci ON mci.id = tad.Eb_Dg_running_status;

    -- ✅ SEMICOLON ADDED — REQUIRED BEFORE CTE
    WITH Numbers AS (
        SELECT TOP (200000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n
        FROM sys.columns c1
        CROSS JOIN sys.columns c2
    ),
    SourceRows AS (
        SELECT *, ROW_NUMBER() OVER (ORDER BY received_on1 DESC) - 1 AS rn
        FROM #temp_aircon_data
    ),
    TotalCount AS (
        SELECT COUNT(*) AS cnt FROM #temp_aircon_data
    )
    SELECT 
        s.site_id,
        s.site_code,
        s.cabin_name,
        s.cabin_id,
        s.aircon_id,
        s.aircon_name,
        ISNULL(s.running_status_val, '') AS running_status_val,
        s.aircon_status,
        s.running_hours,
        s.m_rtd1,
        s.m_rtd2,
        s.max_temp,
        s.min_temp,
        s.r_voltage,
        s.y_voltage,
        s.b_voltage,
        s.r_current,
        s.y_current,
        s.b_current,
        s.site_type,
        s.site_power_consumption,
        s.total_energy_consumption,
        s.received_on,
        s.received_on1
    FROM Numbers n
    CROSS JOIN TotalCount tc
    JOIN SourceRows s ON s.rn = n.n % tc.cnt
    ORDER BY n.n;

    DROP TABLE #temp_aircon_data;
    DROP TABLE #module_column_info;
END

