-- exec [mas].[usp_get_element_controller_info] 16,116

CREATE PROCEDURE [mas].[usp_get_element_controller_info]
(
    @site_id INT = 0,
    @user_id INT = 0
)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Temp table for meter data
        DROP TABLE IF EXISTS #TempMeterData;
        SELECT TOP 1 * INTO #TempMeterData
        FROM [ems_advance].trans.meter_data_mio WITH (NOLOCK)
        WHERE CONVERT(DATE, received_on) = CONVERT(DATE, GETDATE())
          AND site_id = @site_id
        ORDER BY received_on DESC;

        -- Temp table for records
        DECLARE @tblTempRecord TABLE(
            row_no INT IDENTITY(1,1),
            site_id INT NULL,
            site_code VARCHAR(64) NULL,
            ref_site_elmt_ctrlr_type_id INT NULL,
            operate_mode_id INT NULL,
            col_names VARCHAR(64),
            col_value VARCHAR(8),
            mod_column_id INT,
            col_display_name VARCHAR(64),
            is_display BIT,
            start_datetime DATETIME NULL,
            end_datetime DATETIME NULL,
            start_minval DECIMAL(18,2) NULL,
            end_maxval DECIMAL(18,2) NULL
        );

        -- Insert meter data
        INSERT INTO @tblTempRecord (col_names, col_value, site_id, site_code)
        SELECT u.ColumnName, u.ColumnValue, t.site_id, t.site_code
        FROM #TempMeterData AS t
        CROSS APPLY (VALUES
            ('m_r1', t.m_r1),
            ('m_r2', t.m_r2),
            ('m_r3', t.m_r3),
            ('m_r4', t.m_r4),
            ('m_r5', t.m_r5),
            ('m_r6', t.m_r6),
            ('m_r8', t.m_r8)
        ) AS u(ColumnName, ColumnValue);

        -- Update module info
        UPDATE tmp
        SET mod_column_id = mtmc.mod_column_id,
            col_display_name = mtmc.col_display_name,
            is_display = mtmc.is_display
        FROM @tblTempRecord AS tmp
        INNER JOIN mas.module_columns_info AS mtmc
            ON tmp.col_names = mtmc.col_name
        WHERE mtmc.ref_module = 6;

        -- Update operation modes
        UPDATE tmp
        SET operate_mode_id = msto.operate_mode_id,
            ref_site_elmt_ctrlr_type_id = msto.ref_site_elmt_ctrlr_type_id
        FROM @tblTempRecord AS tmp
        INNER JOIN mas.site_element_control_operate_mode AS msto
            ON tmp.site_id = msto.site_id
        WHERE msto.is_deleted = 0
          AND tmp.mod_column_id = msto.mod_column_id;

        -- Update scheduler info
        UPDATE tmp
        SET start_datetime = msecs.start_datetime,
            end_datetime = msecs.end_datetime,
            start_minval = msecs.start_minval,
            end_maxval = msecs.end_maxval
        FROM @tblTempRecord AS tmp
        INNER JOIN mas.site_element_control_scheduler AS msecs
            ON tmp.site_id = msecs.site_id
        WHERE msecs.is_deleted = 0
          AND tmp.mod_column_id = msecs.mod_column_id;

		 
        -- Final output table
        SELECT 
            row_no, site_id, site_code, 
            ISNULL(operate_mode_id, 0) AS operate_mode_id,
            ISNULL(ref_site_elmt_ctrlr_type_id, 0) AS ref_site_elmt_ctrlr_type_id,
            col_names, col_value, mod_column_id,
            col_display_name, is_display,
            start_datetime, end_datetime,
            start_minval, end_maxval
        INTO #FinalData
        FROM @tblTempRecord;
		--select * from #FinalData
        -- Handle NA Aircons (uncomment when needed)
      

        -- Final select
		   SELECT 
		tmp.row_no,
		tmp.site_id,
		tmp.site_code,
		tmp.operate_mode_id,
		tmp.ref_site_elmt_ctrlr_type_id,
		tmp.col_names,
		tmp.col_value,
		tmp.mod_column_id,
		tmp.col_display_name,
		tmp.is_display,
		 -- CAST(
			--	CASE 
			--		WHEN info.aircon_condition = 'B' THEN 0
			--		ELSE tmp.is_display
			--	END AS BIT
			--) AS is_display,
		tmp.start_datetime,
		tmp.end_datetime,
		tmp.start_minval,
		tmp.end_maxval,
		CASE 
			WHEN info.aircon_condition = 'G' THEN ''
			WHEN info.aircon_condition = 'B' THEN ''
			WHEN info.aircon_condition = 'NA' THEN 'Not Available'
			ELSE NULL -- or specify default value
		END AS aircon_working_type
	FROM #FinalData AS tmp
	LEFT JOIN [ems_aircon].[mas].[site_aircon_info] AS info
		ON tmp.site_id = info.ref_site_id     
		AND tmp.ref_site_elmt_ctrlr_type_id = info.ref_site_elmt_ctrlr_type_id  
		AND info.elmnt_ctrl_type = 'io1'
	WHERE 
		(info.ref_site_id = @site_id AND info.aircon_condition IN ('G', 'B', 'NA'))
		OR info.ref_site_id IS NULL  -- Changed from ref_site_elmt_ctrlr_type_id to ref_site_id
	ORDER BY tmp.row_no;

	
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
