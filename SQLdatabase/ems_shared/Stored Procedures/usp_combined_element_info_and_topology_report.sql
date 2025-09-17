
create PROCEDURE [mas].[usp_combined_element_info_and_topology_report]
(
    @site_id int = 0,
    @user_id int = 0
)
AS
BEGIN
    DECLARE @tblTmpSiteElemt VARCHAR(50);
    SELECT @tblTmpSiteElemt = 'tblTmpSiteElemt' + CONVERT(VARCHAR(10), CAST(RAND() * 1000000 AS INT))

    DROP TABLE IF EXISTS #@tblTmpSiteElemt;

    DECLARE @tblTmpSiteDtls VARCHAR(50);
    SELECT @tblTmpSiteDtls = 'tbltmpsitedtls' + CONVERT(VARCHAR(10), CAST(RAND() * 1000000 AS INT))

    DROP TABLE IF EXISTS #@tblTmpSiteDtls;

    -- Element Controller Info
    DECLARE @tblTempRecord TABLE (
        row_no int identity(1, 1),
        site_id int NULL,
        site_code varchar(64) NULL,
        ref_site_elmt_ctrlr_type_id int NULL,
        operate_mode_id int NULL,
        col_names varchar(64),
        col_value varchar(8),
        mod_column_id int,
        col_display_name varchar(64),
        is_display bit,
        start_datetime datetime NULL,
        end_datetime datetime NULL,
        start_minval decimal(18, 2) NULL,
        end_maxval decimal(18, 2) NULL
    )

    SELECT TOP 1 * INTO #@tblTmpSiteElemt
    FROM [ems_advance].trans.meter_data_mio
    WHERE CONVERT(date, received_on) = CONVERT(date, GETDATE())
        AND site_id = @site_id
    ORDER BY received_on DESC;

    INSERT INTO @tblTempRecord (col_names, col_value, site_id, site_code)
    SELECT u.ColumnName, u.ColumnValue, t.site_id, t.site_code
    FROM #@tblTmpSiteElemt AS t
    CROSS APPLY (VALUES
        ('m_r1', t.m_r1),
        ('m_r2', t.m_r2),
        ('m_r3', t.m_r3),
        ('m_r4', t.m_r4),
        ('m_r5', t.m_r5),
        ('m_r6', t.m_r6),
        ('m_r7', t.m_r7),
        ('m_r8', t.m_r8)
    ) AS u (ColumnName, ColumnValue);

    UPDATE tmp SET tmp.mod_column_id = mtmc.mod_column_id,
        tmp.col_display_name = mtmc.col_display_name, tmp.is_display = mtmc.is_display
    FROM @tblTempRecord AS tmp
    INNER JOIN mas.module_columns_info AS mtmc ON tmp.col_names = mtmc.col_name
    WHERE mtmc.ref_module = 6;

    UPDATE tmp SET tmp.operate_mode_id = msto.operate_mode_id,
        tmp.ref_site_elmt_ctrlr_type_id = msto.ref_site_elmt_ctrlr_type_id
    FROM @tblTempRecord AS tmp
    INNER JOIN mas.site_element_control_operate_mode AS msto ON tmp.[site_id] = msto.[site_id]
    WHERE msto.is_deleted = 0 AND tmp.mod_column_id = msto.mod_column_id;

    UPDATE tmp SET tmp.start_datetime = msecs.start_datetime, tmp.end_datetime = msecs.end_datetime,
        tmp.start_minval = msecs.start_minval, tmp.end_maxval = msecs.end_maxval
    FROM @tblTempRecord AS tmp
    INNER JOIN mas.site_element_control_scheduler AS msecs ON tmp.[site_id] = msecs.[site_id]
    WHERE msecs.is_deleted = 0 AND tmp.mod_column_id = msecs.mod_column_id;

    SELECT row_no, site_id, site_code, ISNULL(operate_mode_id, 0) AS operate_mode_id,
        ISNULL(ref_site_elmt_ctrlr_type_id, 0) AS ref_site_elmt_ctrlr_type_id,
        col_names, col_value, mod_column_id,
        col_display_name, is_display,
        start_datetime, end_datetime,
        start_minval, end_maxval
    FROM @tblTempRecord;

    -- Topology Report
    DECLARE @ref_gateway int = 0;
    SELECT @ref_gateway = ref_gateway FROM [ems_shared].[mas].[site_info] WHERE site_id = @site_id;

    INSERT INTO #@tblTmpSiteDtls (site_device_id, site_device_name, data_frequency, ref_module_id, received_on, received_on_utc, is_available)
    SELECT msdt.site_device_id, msdt.site_device_name, sdpt.data_frequency,
        ISNULL(msdt.ref_module_id, 0) AS ref_module_id, msdm.received_on, msdm.received_on_utc, msdm.is_available
    FROM [mas].[site_device_type] AS msdt WITH(NOLOCK)
    LEFT JOIN [mas].[site_device_mapping] AS msdm WITH(NOLOCK)
    LEFT JOIN [mas].[site_info] AS msi WITH(NOLOCK) ON msdm.site_id = msi.site_id
    ON msdt.site_device_id = msdm.site_device_id AND msdm.site_id = @site_id
    LEFT JOIN mas.security_device_mapping AS sdpt WITH(NOLOCK) ON sdpt.site_id = msi.site_id
    WHERE msdt.is_deleted = 0;

    UPDATE tmp SET tmp.diff_minutes = DATEDIFF(MINUTE, tmp.stddatetime, tmp.countrydatetime)
    FROM #@tblTmpSiteDtls AS tmp WITH(NOLOCK)
    WHERE tmp.received_on_utc IS NOT NULL;

    UPDATE tmp SET tmp.site_health_status_id = (
            SELECT TOP 1 matched_site_device_health_id FROM (SELECT
                    CASE
                        WHEN site_down_minuts_min <= tmp.diff_minutes AND (site_down_minuts_max >= tmp.diff_minutes OR ISNULL(site_down_minuts_max, 0) = 0) THEN site_device_health_id
                        ELSE NULL END AS matched_site_device_health_id
                FROM [mas].[site_device_health_status]) AS Final
            WHERE matched_site_device_health_id IS NOT NULL)
    FROM #@tblTmpSiteDtls AS tmp WITH(NOLOCK)
    WHERE tmp.received_on_utc IS NOT NULL;

    UPDATE tmp SET tmp.site_active_status_id = CASE WHEN DATEDIFF(MINUTE, tmp.stddatetime, tmp.countrydatetime) <= tmp.data_frequency THEN 0 ELSE 1 END
    FROM #@tblTmpSiteDtls AS tmp WITH(NOLOCK);

    UPDATE tmp SET tmp.site_active_status_id = 1
    FROM #@tblTmpSiteDtls AS tmp WITH(NOLOCK)
    WHERE tmp.received_on IS NULL;

    UPDATE tmp SET tmp.site_active_status = CASE WHEN site_active_status_id = 0 THEN 'Connected' WHEN site_active_status_id = 1 THEN 'Not Connected' ELSE 'Not Available' END
    FROM #@tblTmpSiteDtls AS tmp WITH(NOLOCK);

    UPDATE tmp SET alertcount = (
            SELECT ISNULL(COUNT(*), 0) FROM ems_advance.trans.instant_data_alert AS trnalrt
            WHERE tmp.ref_module_id = trnalrt.ref_module_id AND trnalrt.site_id = @site_id
            AND trnalrt.is_resolved = 0)
    FROM #@tblTmpSiteDtls AS tmp WITH(NOLOCK)
    WHERE tmp.received_on_utc IS NOT NULL;

    SELECT * FROM #@tblTmpSiteDtls ORDER BY received_on DESC;

    DROP TABLE IF EXISTS #@tblTmpSiteElemt;
    DROP TABLE IF EXISTS #@tblTmpSiteDtls;
END
