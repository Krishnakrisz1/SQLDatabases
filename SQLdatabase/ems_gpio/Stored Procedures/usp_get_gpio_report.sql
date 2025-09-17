-- Exec [trans].[usp_get_gpio_report] 14, '2025-07-24', '2025-07-24'
CREATE PROCEDURE [trans].[usp_get_gpio_report]
(
	@site_id INT ,
    @start_date DATETIME,
    @end_date DATETIME 
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE 
		@controller_code_A VARCHAR(15),
		@controller_code_B VARCHAR(15),
		@ref_gateway_type INT,
		@cabin_count INT;
	-- Controller codes
	SELECT 
        @controller_code_A = MAX(CASE WHEN cabin_type = 'Cabin A' THEN controller_code END),
        @controller_code_B = MAX(CASE WHEN cabin_type = 'Cabin B' THEN controller_code END)
    FROM [ems_shared].[exi_mas].[site_controller_info] WITH(NOLOCK)
    WHERE ref_site = @site_id AND is_deleted = 0;
	SELECT  @cabin_count = ref_cabin_count FROM  [ems_shared].[mas].[site_info] si  WITH(NOLOCK) WHERE si.site_id = @site_id;

	-- Alarm history for Cabin A
	;WITH AlarmHistory_A AS (
		SELECT 
			site_id, controller_code, received_on, alarm_id, is_resolved,
			ROW_NUMBER() OVER (PARTITION BY  alarm_id ORDER BY received_on DESC) AS rn
		FROM [ems_basic].[exi_trans].[exi_sys_traps_info] WITH(NOLOCK)
		WHERE site_id = @site_id
		  AND controller_code = @controller_code_A
		  AND alarm_id IN (1, 7)
		  AND received_on >= DATEADD(DAY, 0, DATEDIFF(DAY, 0, @start_date))
		  AND received_on <  DATEADD(DAY, 1, DATEDIFF(DAY, 0, @end_date) + 1)
	),
	-- Alarm history for Cabin B
	AlarmHistory_B AS (
		SELECT 
			site_id, controller_code, received_on, alarm_id, is_resolved,
			ROW_NUMBER() OVER (PARTITION BY  alarm_id ORDER BY received_on DESC) AS rn
		FROM [ems_basic].[exi_trans].[exi_sys_traps_info] WITH(NOLOCK)
		WHERE site_id = @site_id
		  AND controller_code = @controller_code_B
			  AND alarm_id IN (1, 7)
		  AND received_on >= DATEADD(DAY, 0, DATEDIFF(DAY, 0, @start_date))
		  AND received_on <  DATEADD(DAY, 1, DATEDIFF(DAY, 0, @end_date) + 1)
	)
	-- Materialize json mapping once into temp table
	SELECT 
		mci.ref_module,
		mci.col_name,
		JSON_VALUE(j.[value], '$.id') AS id,
		JSON_VALUE(j.[value], '$.value') AS status_text
	INTO #JsonMapping
	FROM [ems_shared].[mas].[module_columns_info] mci WITH(NOLOCK)
	CROSS APPLY OPENJSON(mci.json_data) j
	WHERE mci.is_display = 1
		AND (
			(mci.ref_module = 6 AND mci.col_name IN ('m_ip1','m_ip2','m_ip3','m_ip4','m_ip5','m_ip6','m_ip7','m_ip8'))
			OR (mci.ref_module = 4 AND mci.col_name IN ('m_ip1','m_ip2','m_ip3'))
			);
	-- Cabin A: Index-friendly
	SELECT 
		--'Cabin A' AS cabin_type,
		CASE WHEN si.ref_gateway_type = 2 OR si.ref_gateway_type = 4 THEN 'Cabin A'
		ELSE null END AS cabin_type,
		gdp.site_id,		
		CONCAT(CONVERT(VARCHAR(30), gdp.received_on, 103),' ', CONVERT(VARCHAR(30), gdp.received_on, 108)) as received_on,
		gdp.received_on as data_receievd,
		ISNULL(CAST(gdp.m_rtd1 AS VARCHAR), '') AS cabin_temp,
		ISNULL(CAST(gdp.m_rtd2 AS VARCHAR), '') AS ambient_temp,
		jm1.status_text AS door_status,
		jm2.status_text AS smoke_status,
		jm3.status_text AS ground_status,
		jm4.status_text AS ars_recti_status,
		jm5.status_text AS ars2_status,
		jm6.status_text AS spd_status,
		ISNULL(CAST(CASE WHEN ISNULL(a1.is_resolved, 1) = 0 THEN 'ON' ELSE 'OFF' END AS VARCHAR), '') AS mfr_status,
		ISNULL(CAST(CASE WHEN ISNULL(a2.is_resolved, 1) = 0 THEN 'ON' ELSE 'OFF' END AS VARCHAR), '') AS aol_status
	INTO #CabinAResult
	FROM [trans].[gpio_data_primary] gdp WITH(NOLOCK)
	LEFT JOIN [ems_shared].[mas].[site_info] si   ON gdp.site_id = si.site_id
	LEFT JOIN #JsonMapping jm1 ON jm1.col_name = 'm_ip1' AND jm1.ref_module = 6 AND jm1.id = gdp.m_ip1
	LEFT JOIN #JsonMapping jm2 ON jm2.col_name = 'm_ip2' AND jm2.ref_module = 6 AND jm2.id = gdp.m_ip2
	LEFT JOIN #JsonMapping jm3 ON jm3.col_name = 'm_ip3' AND jm3.ref_module = 6 AND jm3.id = gdp.m_ip3
	LEFT JOIN #JsonMapping jm4 ON jm4.col_name = 'm_ip4' AND jm4.ref_module = 6 AND jm4.id = gdp.m_ip4
	LEFT JOIN #JsonMapping jm5 ON jm5.col_name = 'm_ip5' AND jm5.ref_module = 6 AND jm5.id = gdp.m_ip5
	LEFT JOIN #JsonMapping jm6 ON jm6.col_name = 'm_ip6' AND jm6.ref_module = 6 AND jm6.id = gdp.m_ip6	
	OUTER APPLY (
		SELECT TOP 1 is_resolved
		FROM [ems_basic].[exi_trans].[exi_sys_traps_info]  WITH(NOLOCK)
		WHERE alarm_id = 1
			AND site_id = gdp.site_id
			AND controller_code = @controller_code_A
			AND received_on <= gdp.received_on
		ORDER BY received_on DESC
	) a1
	OUTER APPLY (
		SELECT TOP 1 is_resolved
		FROM [ems_basic].[exi_trans].[exi_sys_traps_info] WITH(NOLOCK)
		WHERE alarm_id = 7
			AND site_id = gdp.site_id
			AND controller_code = @controller_code_A
			AND received_on <= gdp.received_on
		ORDER BY received_on DESC
	) a2
	WHERE gdp.site_id = @site_id
		--AND CAST(gdp.received_on AS date) BETWEEN CAST(@start_date AS date)AND CAST(@end_date AS date);
		AND gdp.received_on >= DATEADD(DAY, 0, DATEDIFF(DAY, 0, @start_date))
		AND gdp.received_on <  DATEADD(DAY, 1, DATEDIFF(DAY, 0, @end_date) + 1)

	-- Cabin B: join latest received_on from primary per site and timestamp
	SELECT 
		--'Cabin B' AS cabin_type,
		CASE WHEN si.ref_gateway_type = 2 OR si.ref_gateway_type = 4 THEN 'Cabin B'
		ELSE null END AS cabin_type,
		gds.site_id,
		CONCAT(CONVERT(VARCHAR(30), gds.received_on, 103),' ', CONVERT(VARCHAR(30), gds.received_on, 108)) as received_on,
		gds.received_on as data_receievd,
		ISNULL(CAST(gds.m_rtd1 AS VARCHAR), '') AS cabin_temp,
		--gds.m_rtd2
		ISNULL(CAST('' AS VARCHAR), '') AS ambient_temp,
		jm1.status_text AS door_status,
		jm2.status_text AS smoke_status,
		--jm3.status_text 
		'' AS ground_status,
		jm4.status_text AS ars_recti_status,
		jm5.status_text AS ars2_status,
		jm6.status_text AS spd_status,
		ISNULL(CAST(CASE WHEN ISNULL(a1.is_resolved, 1) = 0 THEN 'ON' ELSE 'OFF' END AS VARCHAR), '') AS mfr_status,
		ISNULL(CAST(CASE WHEN ISNULL(a2.is_resolved, 1) = 0 THEN 'ON' ELSE 'OFF' END AS VARCHAR), '') AS aol_status
	INTO #CabinBResult
	FROM [trans].[gpio_data_secondary] gds WITH(NOLOCK)
	OUTER APPLY (
		SELECT TOP 1 gdp.m_ip7, gdp.m_ip8, gdp.m_ip3
		FROM [trans].[gpio_data_primary] gdp WITH(NOLOCK)
		WHERE gdp.site_id = gds.site_id
			AND gdp.received_on BETWEEN DATEADD(SECOND, -60, gds.received_on) AND DATEADD(SECOND, 60, gds.received_on)
    ORDER BY ABS(DATEDIFF(SECOND, gds.received_on, gdp.received_on))
	) gdp
	LEFT JOIN [ems_shared].[mas].[site_info] si WITH(NOLOCK)   ON gds.site_id = si.site_id
	LEFT JOIN #JsonMapping jm1 ON jm1.col_name = 'm_ip7' AND jm1.ref_module = 6 AND jm1.id = gdp.m_ip7
	LEFT JOIN #JsonMapping jm2 ON jm2.col_name = 'm_ip8' AND jm2.ref_module = 6 AND jm2.id = gdp.m_ip8
	--LEFT JOIN #JsonMapping jm3 ON jm3.col_name = 'm_ip3' AND jm3.ref_module = 6 AND jm3.id = gdp.m_ip3
	LEFT JOIN #JsonMapping jm4 ON jm4.col_name = 'm_ip1' AND jm4.ref_module = 4 AND jm4.id = gds.m_ip1
	LEFT JOIN #JsonMapping jm5 ON jm5.col_name = 'm_ip2' AND jm5.ref_module = 4 AND jm5.id = gds.m_ip2
	LEFT JOIN #JsonMapping jm6 ON jm6.col_name = 'm_ip3' AND jm6.ref_module = 4 AND jm6.id = gds.m_ip3
	OUTER APPLY (
		SELECT TOP 1 is_resolved
		FROM [ems_basic].[exi_trans].[exi_sys_traps_info]  WITH(NOLOCK)
		WHERE alarm_id = 1
			AND site_id = gds.site_id
			AND controller_code = @controller_code_B
			AND received_on <= gds.received_on
		ORDER BY received_on DESC
	) a1
	OUTER APPLY (
		SELECT TOP 1 is_resolved
		FROM [ems_basic].[exi_trans].[exi_sys_traps_info] WITH(NOLOCK)
		WHERE alarm_id = 7
			AND site_id = gds.site_id
			AND controller_code = @controller_code_B
			AND received_on <= gds.received_on
		ORDER BY received_on DESC
	) a2
		WHERE gds.site_id = @site_id
		--AND CAST(gds.received_on AS date) BETWEEN CAST(@start_date AS date)AND CAST(@end_date AS date);
		AND gds.received_on >= DATEADD(DAY, 0, DATEDIFF(DAY, 0, @start_date))
		AND gds.received_on <  DATEADD(DAY, 1, DATEDIFF(DAY, 0, @end_date) + 1)
 

	IF (@cabin_count = 1)
	BEGIN
		SELECT * FROM #CabinAResult
		ORDER BY received_on DESC;
	END 
	ELSE IF (@cabin_count = 2)
	BEGIN
		-- Final Union
		SELECT  cabin_type,
				site_id,
				received_on,
				cabin_temp,ambient_temp,
				door_status COLLATE DATABASE_DEFAULT AS door_status,
				smoke_status COLLATE DATABASE_DEFAULT AS smoke_status,
				ground_status COLLATE DATABASE_DEFAULT AS ground_status,
				ars_recti_status COLLATE DATABASE_DEFAULT AS ars_recti_status,
				ars2_status COLLATE DATABASE_DEFAULT AS ars2_status,
				spd_status COLLATE DATABASE_DEFAULT AS spd_status,
				mfr_status,
				aol_status,
				data_receievd
		FROM #CabinAResult
		UNION ALL
		SELECT  cabin_type,
				site_id,
				received_on,
				cabin_temp,ambient_temp,
				door_status COLLATE DATABASE_DEFAULT AS door_status,
				smoke_status COLLATE DATABASE_DEFAULT AS smoke_status,
				ground_status COLLATE DATABASE_DEFAULT AS ground_status,
				ars_recti_status COLLATE DATABASE_DEFAULT AS ars_recti_status,
				ars2_status COLLATE DATABASE_DEFAULT AS ars2_status,
				spd_status COLLATE DATABASE_DEFAULT AS spd_status,
				mfr_status,
				aol_status,
				data_receievd
		FROM #CabinBResult
	END
	-- Clean up
	DROP TABLE #JsonMapping, #CabinAResult, #CabinBResult;
END