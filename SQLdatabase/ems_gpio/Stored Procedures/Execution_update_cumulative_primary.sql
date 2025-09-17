
-- Exec [ems_gpio].[mas].[Execution_update_cumulative_primary]
CREATE PROCEDURE [trans].[Execution_update_cumulative_primary]
      @temptable [trans].[typ_AirconGpio_Primary] READONLY 
  AS

BEGIN
 
 SET NOCOUNT ON; 
 BEGIN TRY
	BEGIN TRANSACTION
				DECLARE @site_id INT;
				DECLARE @aircon_id INT;
				DECLARE @aircon_ids VARCHAR(MAX);
				DECLARE @ref_site_elmt_ctrlr_type_id INT;


				IF OBJECT_ID('tempdb..#RecentGpioprimaryData') IS NOT NULL
					DROP TABLE #RecentGpioprimaryData;

				CREATE TABLE #RecentGpioprimaryData (
					site_id INT PRIMARY KEY,
					site_code varchar(25),
					m_r1 INT,
					m_r2 INT,
					m_r3 INT,
					m_r4 INT,
					received_on DATETIME
				);

				 INSERT INTO #RecentGpioprimaryData (site_id,site_code, m_r1, m_r2, m_r3, m_r4)
						SELECT 
							t.site_id, 
							t.site_code,
							t.m_r1, 
							t.m_r2, 
							t.m_r3, 
							t.m_r4
						FROM 
							@temptable t
       
            

				-- Step 4: Cursor to iterate over distinct site_ids joined with site_cabin_info
				DECLARE site_cursor CURSOR FOR
				SELECT DISTINCT m.site_id
				FROM #RecentGpioprimaryData m
				INNER JOIN [ems_gpio].[mas].[site_cabin_info] c WITH(NOLOCK)
					ON m.site_id = c.site_id 
				   AND c.cabin_id = 1 
				   AND c.autocontrol = 0
				   AND c.is_deleted = 0;

				OPEN site_cursor;
				FETCH NEXT FROM site_cursor INTO @site_id;

				WHILE @@FETCH_STATUS = 0
				BEGIN
					SET @aircon_ids = '';

					-- ** Scenario 1: Inner cursor to iterate over aircon_ids for current site_id **
					DECLARE aircon_cursor CURSOR FOR
					SELECT ref_aircon_id
					FROM [ems_gpio].[mas].[site_aircon_info] WITH(NOLOCK)
					WHERE ref_site_id = @site_id
					--  AND start_on IS NULL
					  AND elmnt_ctrl_type = 'io1'
					  AND aircon_condition = 'G';

					OPEN aircon_cursor;
					FETCH NEXT FROM aircon_cursor INTO @aircon_id;

					WHILE @@FETCH_STATUS = 0
					BEGIN
						SET @aircon_ids = @aircon_ids + CAST(@aircon_id AS VARCHAR(10)) + ',';
						FETCH NEXT FROM aircon_cursor INTO @aircon_id;
					END

					IF LEN(@aircon_ids) > 0
						SET @aircon_ids = LEFT(@aircon_ids, LEN(@aircon_ids) - 1);
					ELSE
						SET @aircon_ids = 'None';

					PRINT 'Site ID: ' + CAST(@site_id AS VARCHAR(10)) + ', Aircon IDs: ' + @aircon_ids;

					CLOSE aircon_cursor;
					DEALLOCATE aircon_cursor;

					-- Update start_on for air conditioners based on meter data
					UPDATE ac
					SET 
						start_on = CASE 
							WHEN ac.ref_aircon_id = 1 AND mdm.m_r1 = 0 THEN GETDATE()
							WHEN ac.ref_aircon_id = 2 AND mdm.m_r2 = 0 THEN GETDATE()
							WHEN ac.ref_aircon_id = 3 AND mdm.m_r3 = 0 THEN GETDATE()
							WHEN ac.ref_aircon_id = 4 AND mdm.m_r4 = 0 THEN GETDATE()
							ELSE ac.start_on
						END,
						stop_on = NULL
					FROM [ems_gpio].[mas].[site_aircon_info] ac WITH (NOLOCK)
					INNER JOIN #RecentGpioprimaryData mdm WITH (NOLOCK) ON ac.ref_site_id = mdm.site_id
					WHERE ac.ref_site_id = @site_id
					  AND ac.ref_aircon_id IN (1, 2, 3, 4)
					  AND ac.elmnt_ctrl_type = 'io1'
					  AND ac.is_deleted = 0
					  AND ac.aircon_condition = 'G'
					  AND ac.start_on IS NULL;

					  --AND ac.stop_on IS NULL;

					-- ** Scenario 2: Inner cursor to iterate over manual update aircon_ids and ref_site_elmt_ctrlr_type_id for current site_id **
					DECLARE manual_update_cursor CURSOR FOR
					SELECT DISTINCT sai.ref_aircon_id, sai.ref_site_elmt_ctrlr_type_id
					FROM [ems_gpio].[mas].[site_aircon_info] AS sai WITH(NOLOCK)
					INNER JOIN [ems_advance].[trans].[site_element_controller_info] AS seci WITH(NOLOCK)
						ON sai.ref_site_elmt_ctrlr_type_id = seci.ref_site_elmt_ctrlr_type_id
						AND seci.is_deleted = 1
					INNER JOIN [ems_gpio].[mas].[site_cabin_info] AS sci WITH(NOLOCK)
						ON sai.ref_site_id = sci.site_id
						AND sci.cabin_id = 1 
						AND sci.is_deleted = 0 
						AND sci.autocontrol = 0
					WHERE sai.aircon_action = 0 
					  AND sai.is_deleted = 0 
					  AND sai.elmnt_ctrl_type = 'io1' 
					  AND sai.ref_site_id = @site_id
					  AND sai.aircon_condition = 'G';

					OPEN manual_update_cursor;
					FETCH NEXT FROM manual_update_cursor INTO @aircon_id, @ref_site_elmt_ctrlr_type_id;

					WHILE @@FETCH_STATUS = 0
					BEGIN
						PRINT 'Site ID: ' + CAST(@site_id AS VARCHAR(10)) 
							  + ', Aircon ID: ' + CAST(@aircon_id AS VARCHAR(10)) 
							  + ', Ref Site Element Ctrl ID: ' + CAST(@ref_site_elmt_ctrlr_type_id AS VARCHAR(10));

						-- Update aircon_action, start_on, and cumulative_minutes based on relay status and meter data
						UPDATE sai
						SET aircon_action = 1,
          
						  cumulative_minutes = CASE 
				
								WHEN @ref_site_elmt_ctrlr_type_id = 1 AND mdm.m_r1 = 1 AND sai.cumulative_minutes > 0 and  sai.start_on is not null
								THEN DATEDIFF(MINUTE, sai.start_on, GETDATE()) + sai.cumulative_minutes
								WHEN @ref_site_elmt_ctrlr_type_id = 1 AND mdm.m_r1 = 1 AND sai.cumulative_minutes IS  NULL and  sai.start_on is not null
									THEN DATEDIFF(MINUTE, sai.start_on, GETDATE())
									WHEN @ref_site_elmt_ctrlr_type_id = 2 AND mdm.m_r2 = 1 AND sai.cumulative_minutes > 0  and  sai.start_on is not null
								THEN DATEDIFF(MINUTE, sai.start_on, GETDATE()) + sai.cumulative_minutes
								WHEN @ref_site_elmt_ctrlr_type_id = 2 AND mdm.m_r2 = 1 AND sai.cumulative_minutes IS  NULL and  sai.start_on is not null
									THEN DATEDIFF(MINUTE, sai.start_on, GETDATE())
									WHEN @ref_site_elmt_ctrlr_type_id = 3 AND mdm.m_r3 = 1 AND sai.cumulative_minutes > 0  and  sai.start_on is not null
								THEN DATEDIFF(MINUTE, sai.start_on, GETDATE()) + sai.cumulative_minutes
								WHEN @ref_site_elmt_ctrlr_type_id = 3 AND mdm.m_r3 = 1 AND sai.cumulative_minutes IS  NULL and  sai.start_on is not null 
									THEN DATEDIFF(MINUTE, sai.start_on, GETDATE())
									WHEN @ref_site_elmt_ctrlr_type_id = 4 AND mdm.m_r4 = 1 AND sai.cumulative_minutes > 0 and  sai.start_on is not null 
								THEN DATEDIFF(MINUTE, sai.start_on, GETDATE()) + sai.cumulative_minutes
								WHEN @ref_site_elmt_ctrlr_type_id = 4 AND mdm.m_r4 = 1 AND sai.cumulative_minutes IS  NULL
									THEN DATEDIFF(MINUTE, sai.start_on, GETDATE())
								ELSE  sai.cumulative_minutes
								
			
							END,
							start_on = CASE 
								WHEN @ref_site_elmt_ctrlr_type_id = 1 AND mdm.m_r1 = 1 THEN NULL
								WHEN @ref_site_elmt_ctrlr_type_id = 1 AND mdm.m_r1 = 0 THEN GETDATE()
								WHEN @ref_site_elmt_ctrlr_type_id = 2 AND mdm.m_r1 = 1 THEN NULL
								WHEN @ref_site_elmt_ctrlr_type_id = 2 AND mdm.m_r1 = 0 THEN GETDATE()
								WHEN @ref_site_elmt_ctrlr_type_id = 3 AND mdm.m_r1 = 1 THEN NULL
								WHEN @ref_site_elmt_ctrlr_type_id = 3 AND mdm.m_r1 = 0 THEN GETDATE()
								WHEN @ref_site_elmt_ctrlr_type_id = 4 AND mdm.m_r1 = 1 THEN NULL
								WHEN @ref_site_elmt_ctrlr_type_id = 4 AND mdm.m_r1 = 0 THEN GETDATE()
								ELSE sai.start_on
							END,
							stop_on = CASE 
								WHEN @ref_site_elmt_ctrlr_type_id = 1 AND mdm.m_r1 = 1 THEN GETDATE()
								WHEN @ref_site_elmt_ctrlr_type_id = 1 AND mdm.m_r1 = 0 THEN NULL
								WHEN @ref_site_elmt_ctrlr_type_id = 2 AND mdm.m_r1 = 1 THEN GETDATE()
								WHEN @ref_site_elmt_ctrlr_type_id = 2 AND mdm.m_r1 = 0 THEN NULL
								WHEN @ref_site_elmt_ctrlr_type_id = 3 AND mdm.m_r1 = 1 THEN GETDATE()
								WHEN @ref_site_elmt_ctrlr_type_id = 3 AND mdm.m_r1 = 0 THEN NULL
								WHEN @ref_site_elmt_ctrlr_type_id = 4 AND mdm.m_r1 = 1 THEN GETDATE()
								WHEN @ref_site_elmt_ctrlr_type_id = 4 AND mdm.m_r1 = 0 THEN NULL
								ELSE sai.stop_on
							END
						FROM [ems_gpio].[mas].[site_aircon_info] sai WITH(NOLOCK)
						INNER JOIN #RecentGpioprimaryData mdm WITH(NOLOCK) ON sai.ref_site_id = mdm.site_id
						WHERE sai.ref_aircon_id = @aircon_id
						  AND sai.ref_site_elmt_ctrlr_type_id = @ref_site_elmt_ctrlr_type_id
						  AND sai.ref_site_id = @site_id
						  AND sai.elmnt_ctrl_type = 'io1'
							AND sai.aircon_condition = 'G';

						FETCH NEXT FROM manual_update_cursor INTO @aircon_id, @ref_site_elmt_ctrlr_type_id;
					END

					CLOSE manual_update_cursor;
					DEALLOCATE manual_update_cursor;

					FETCH NEXT FROM site_cursor INTO @site_id;
				END

				CLOSE site_cursor;
				DEALLOCATE site_cursor;


				DROP TABLE #RecentGpioprimaryData;
  COMMIT TRANSACTION
	END TRY
     BEGIN CATCH
        IF (XACT_STATE() <> 0)
            BEGIN
                ROLLBACK TRANSACTION
            END

      
		-- SELECT @MsgId [Column1],@Msg [Column2]
     END CATCH
END