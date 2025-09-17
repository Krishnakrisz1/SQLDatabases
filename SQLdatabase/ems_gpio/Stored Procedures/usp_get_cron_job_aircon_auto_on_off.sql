
-- Exec [ems_aircon].[mas].[usp_get_cron_job_aircon_auto_on/off]
CREATE PROCEDURE [mas].[usp_get_cron_job_aircon_auto_on/off]

AS
BEGIN
    -- Update aircon statuses for all sites
    UPDATE ac
    SET aircon_status = CASE 
        WHEN ref_site_elmt_ctrlr_type_id = 1 AND mdm.m_r1 = 1 THEN 'off'
        WHEN ref_site_elmt_ctrlr_type_id = 1 AND mdm.m_r1 = 0 THEN 'on'
        WHEN ref_site_elmt_ctrlr_type_id = 2 AND mdm.m_r2 = 1 THEN 'off'
        WHEN ref_site_elmt_ctrlr_type_id = 2 AND mdm.m_r2 = 0 THEN 'on'
        WHEN ref_site_elmt_ctrlr_type_id = 3 AND mdm.m_r3 = 1 THEN 'off'
        WHEN ref_site_elmt_ctrlr_type_id = 3 AND mdm.m_r3 = 0 THEN 'on'
        WHEN ref_site_elmt_ctrlr_type_id = 4 AND mdm.m_r4 = 1 THEN 'off'
        WHEN ref_site_elmt_ctrlr_type_id = 4 AND mdm.m_r4 = 0 THEN 'on'
    END
    FROM [ems_gpio].[mas].[site_aircon_info] AS ac
    INNER JOIN (
        SELECT TOP 1 WITH TIES 
            site_id, 
            m_r1, 
            m_r2, 
            m_r3, 
            m_r4,
            received_on
        FROM [ems_advance].[trans].[meter_data_mio]
        WHERE received_on >= DATEADD(MINUTE, -10, GETDATE())
        ORDER BY ROW_NUMBER() OVER (
            PARTITION BY site_id 
            ORDER BY received_on DESC
        )
    ) AS mdm ON ac.ref_site_id = mdm.site_id
    WHERE ac.ref_site_elmt_ctrlr_type_id IN (1,2,3,4) 
    AND ac.elmnt_ctrl_type = 'io1';

    -- Declare site cursor
    DECLARE site_cursor CURSOR FOR
    SELECT 
        sci.site_id, 
        sci.max_temp, 
        sci.min_temp
    FROM [ems_gpio].[mas].[site_cabin_info] sci
    WHERE sci.autocontrol = 1 AND sci.edge_control = 0 
      AND sci.is_deleted = 0;

    -- Site variables
    DECLARE @site_id INT, @max_temp INT, @min_temp INT;
    DECLARE @currtmp INT,@aircon_auto_update int;

    OPEN site_cursor;
    FETCH NEXT FROM site_cursor INTO @site_id, @max_temp, @min_temp;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Get current temperature for site
        SELECT TOP 1 @currtmp = m_rtd1 
        FROM [ems_advance].[trans].[meter_data_mio]
        WHERE site_id = @site_id 
          AND received_on >= DATEADD(MINUTE, -10, GETDATE())
          AND m_rtd3 = 0.0 AND m_rtd1 <> 0.0
        ORDER BY received_on DESC;

		 declare @BadAirconID INT;

		 SELECT TOP 1 @BadAirconID = ref_aircon_id
            FROM [ems_gpio].[mas].[site_aircon_info]
            WHERE aircon_status = 'on'
              AND aircon_condition = 'B'
              AND elmnt_ctrl_type = 'io1'
              AND ref_site_id = @site_id
            ORDER BY cumulative_minutes ASC, ref_aircon_id ASC;

			 IF @BadAirconID IS NOT NULL
            BEGIN
                DECLARE @BParam4 INT = @BadAirconID; 
                DECLARE @BParam5 INT = @BadAirconID + 24; 

                EXEC [ems_shared].[mas].[usp_update_element_control] 
                    @site_id, @BParam4,0,2, @BParam5,1,'io1';
            END

			UPDATE sai
				SET sai.aircon_action = 1,
				  sai.cumulative_minutes = CASE 
                        WHEN sai.running_minutes > 0 
                        THEN sai.cumulative_minutes + sai.running_minutes 
                        ELSE sai.running_minutes
                    END,
				sai.running_minutes = 0,
              
                    sai.start_on = NULL,
                    sai.stop_on = GETDATE()
				FROM [ems_gpio].[mas].[site_aircon_info] sai
				JOIN [ems_advance].[trans].[site_element_controller_info] seci
					ON sai.ref_site_id = seci.site_id
					AND sai.ref_site_elmt_ctrlr_type_id = seci.ref_site_elmt_ctrlr_type_id
					AND  seci.elemnt_ctrl_type = 'io1'
				WHERE sai.aircon_action = 0 
				  AND seci.is_deleted = 1 and sai.aircon_status = 'off';

				   DECLARE @OncurrairconCount INT;
			SELECT @OncurrairconCount = COUNT(*)
			FROM  [ems_gpio].[mas].[site_aircon_info]
			WHERE [aircon_status] = 'on' AND aircon_condition = 'Good';

		--IF (@currtmp > @min_temp AND @currtmp <= @max_temp  And @OncurrairconCount > 0 )
  --      BEGIN
		--update[ems_aircon].[mas].[site_aircon_info]
		--	set start_on = getdate()
		--	where aircon_status = 'on' and start_on is null and aircon_condition = 'Good' AND ref_site_id = @site_id;

		--	 update [ems_aircon].[mas].[site_aircon_info] 
		--	 set running_minutes =  DATEDIFF(MINUTE,start_on, getdate()) 
		--	 where aircon_condition ='Good' and aircon_status = 'on' AND ref_site_id = @site_id;

		--	  SELECT TOP 1 *FROM [ems_aircon].[mas].[site_aircon_info]
		--    WHERE running_minutes >= aircon_duration and aircon_status = 'on'  AND ref_site_id = @site_id;

		--	Declare @off_aircon_id int,@ref_aircon_id int;
		--   SELECT @ref_aircon_id = ref_aircon_id 
		--	FROM [ems_aircon].[mas].[site_aircon_info]
		--	WHERE [aircon_duration] >= [running_minutes] and aircon_status = 'on'  AND ref_site_id = @site_id;

		--	 SELECT TOP 1 @off_aircon_id = ref_aircon_id
		--	FROM [ems_aircon].[mas].[site_aircon_info]
		--	WHERE site_id = @site_id and aircon_status = 'off' and aircon_condition = 'Good';

		--	DECLARE @curr_OffairconCount INT;
		--		SELECT @curr_OffairconCount = COUNT(*)
		--		FROM [ems_aircon].[mas].[site_aircon_info]
		--		WHERE [aircon_status] = 'off' AND aircon_condition = 'Good'  AND ref_site_id = @site_id;
		--	print @off_aircon_id;
				
		--		IF (@curr_OffairconCount = 0)
		--		BEGIN		
		--			WITH TargetAircon AS (
		--				SELECT TOP 1 ref_aircon_id
		--				FROM [ems_aircon].[mas].[site_aircon_info]
		--				WHERE 
		--					[aircon_status] = 'on' AND
		--					[running_minutes] >= [aircon_duration]
		--				ORDER BY 
		--				[running_minutes] DESC ,
		--				[cumulative_minutes] DESC,
		--				ref_aircon_id ASC  
		--				)
		--			UPDATE ac
		--			SET 
		--				[aircon_status] = 'off',
		--				[running_minutes] = 0,
		--				[cumulative_minutes] = 
		--					CASE 
		--						WHEN [running_minutes] = 0 
		--						THEN [cumulative_minutes] 
		--						ELSE [cumulative_minutes] +  running_minutes 
		--					END,
		--				[start_on] = NULL,
		--				[stop_on] = GETDATE()
		--			FROM [ems_aircon].[mas].[site_aircon_info] ac
		--			INNER JOIN TargetAircon ta ON ac.ref_aircon_id = ta.ref_aircon_id;
		--			DECLARE @RowCount INT;
		--			SET @RowCount = @@ROWCOUNT;
		--			 DECLARE @2OffairconCount INT;

		--			SELECT @2OffairconCount = COUNT(*)
		--			FROM [ems_aircon].[mas].[site_aircon_info]
		--			WHERE [aircon_status] = 'off' AND aircon_condition = 'Good';


		--			IF (@RowCount > 0 and @2OffairconCount > 1)
		--			IF @RowCount > 0
		--			BEGIN
		--			WITH CTE AS (
		--				SELECT TOP 1 ref_aircon_id
		--				FROM [ems_aircon].[mas].[site_aircon_info]
		--				WHERE [aircon_status] = 'off' AND aircon_condition = 'Good'
		--				ORDER BY 
		--					[cumulative_minutes] ASC,  -- Primary order by cumulative_minutes
		--					ref_aircon_id ASC            -- Secondary order by aircon_id if cumulative_minutes are the same

		--			)
		--			UPDATE [ems_aircon].[mas].[site_aircon_info]
		--			SET [aircon_status] = 'on',
		--				[start_on] = GETDATE(),
		--				[stop_on] = NULL
		--			WHERE ref_aircon_id IN (SELECT ref_aircon_id FROM CTE);
		--				PRINT 'Success: Aircon status updated successfully.';
		--			END
		--		END

		--		ELSE
		--		BEGIN
		--		WITH CTE AS (
		--		SELECT TOP 1 ref_aircon_id
		--		FROM [ems_aircon].[mas].[site_aircon_info]
		--		WHERE [running_minutes] >= [aircon_duration] AND [aircon_status] = 'on'
		--		ORDER BY 
		--			[running_minutes] DESC,
		--			[cumulative_minutes] DESC,
		--			ref_aircon_id ASC
		--			 )
		--		UPDATE [ems_aircon].[mas].[site_aircon_info]
		--		SET [aircon_status] = 'off',
		--			[running_minutes] = 0,
		--			[cumulative_minutes] =
		--				CASE
		--					WHEN [running_minutes] = 0 THEN [cumulative_minutes]
		--					ELSE [cumulative_minutes] + running_minutes
		--				END,
		--			[start_on] = NULL,
		--			[stop_on] = GETDATE()
		--		WHERE ref_aircon_id IN (SELECT ref_aircon_id FROM CTE);

		--		DECLARE @RowCount1 INT;
		--		SET @RowCount1 = @@ROWCOUNT;

		--		 DECLARE @1OffairconCount INT
		--		SELECT @1OffairconCount = COUNT(*)
		--		FROM [ems_aircon].[mas].[site_aircon_info]
		--		WHERE [aircon_status] = 'off' AND aircon_condition = 'Good';

		--			IF (@RowCount1 > 0 and @1OffairconCount > 1)
		--			BEGIN
		--			WITH CTE AS (
		--				SELECT TOP 1 ref_aircon_id
		--				FROM [ems_aircon].[mas].[site_aircon_info]
		--				WHERE [aircon_status] = 'off' AND aircon_condition = 'Good'
		--				ORDER BY 
		--					[cumulative_minutes] ASC,  -- Primary order by cumulative_minutes
		--					ref_aircon_id ASC            -- Secondary order by aircon_id if cumulative_minutes are the same

		--			)
		--			UPDATE [ems_aircon].[mas].[site_aircon_info]
		--			SET [aircon_status] = 'on',
		--				[start_on] = GETDATE(),
		--				[stop_on] = NULL
		--			WHERE ref_aircon_id IN (SELECT ref_aircon_id FROM CTE);
		--				PRINT 'Success: Aircon status updated successfully.';
		--			END

		--		END

		--  PRINT 'HI'
		--END

        -- Temperature control logic
      --  ELSE 
		IF (@currtmp < @min_temp)
        BEGIN
		
            -- Step 1: Update running minutes for active air conditioners
				UPDATE [ems_gpio].[mas].[site_aircon_info]
				SET running_minutes = DATEDIFF(MINUTE, start_on, GETDATE())
				WHERE aircon_condition = 'G' 
				  AND aircon_status = 'on' 
				  AND elmnt_ctrl_type = 'io1' 
				  AND ref_site_id = @site_id;

				-- Step 2: Turn off ACs using a cursor
				DECLARE ac_off_cursor CURSOR FOR
				SELECT ref_aircon_id 
				FROM [ems_gpio].[mas].[site_aircon_info]
				WHERE aircon_condition = 'G' 
				  AND aircon_status = 'on' 
				  AND elmnt_ctrl_type = 'io1' 
				  AND ref_site_id = @site_id;

				DECLARE @airconid INT;
				

				OPEN ac_off_cursor;
				FETCH NEXT FROM ac_off_cursor INTO @airconid;

				WHILE (@@FETCH_STATUS = 0)
				BEGIN
					-- Get the current aircon_auto_update value
					SELECT @aircon_auto_update = aircon_action
					FROM [ems_gpio].[mas].[site_aircon_info]
					WHERE ref_aircon_id = @airconid 
					  AND ref_site_id = @site_id;

					-- Only proceed if aircon_auto_update is 1 or NULL
					IF (@aircon_auto_update = 1 OR @aircon_auto_update IS NULL)
					BEGIN
						DECLARE @Param INT = @airconid;  
						DECLARE @Param1 INT = @airconid + 24; 

						-- Execute the stored procedure to turn off the AC
						EXEC [ems_shared].[mas].[usp_update_element_control] 
							@site_id, @Param, 0, 2, @Param1, 1, 'io1';

						-- Update aircon_auto_update to 0
						UPDATE [ems_gpio].[mas].[site_aircon_info]
						SET aircon_action = 0 
						WHERE ref_aircon_id = @airconid 
						  AND ref_site_id = @site_id 
						  AND elmnt_ctrl_type = 'io1';
					END

					FETCH NEXT FROM ac_off_cursor INTO @airconid;
				END

				CLOSE ac_off_cursor;
				DEALLOCATE ac_off_cursor;

				-- Step 3: Update aircon_auto_update to 1 based on matching conditions
			
        END
        ELSE IF (@currtmp >= @max_temp)
        BEGIN
            -- Update running minutes
            UPDATE [ems_gpio].[mas].[site_aircon_info]
            SET running_minutes = DATEDIFF(MINUTE, start_on, GETDATE())
            WHERE aircon_condition = 'G' 
              AND aircon_status = 'on' 
              AND elmnt_ctrl_type = 'io1'
              AND ref_site_id = @site_id;

            -- Update start times
            UPDATE [ems_gpio].[mas].[site_aircon_info]
            SET start_on = GETDATE()
            WHERE aircon_condition = 'G' 
              AND aircon_status = 'on' 
              AND elmnt_ctrl_type = 'io1'
              AND ref_site_id = @site_id
              AND start_on IS NULL;

			  UPDATE [ems_gpio].[mas].[site_aircon_info]
			  set stop_on = null
			   WHERE  aircon_status = 'on' 
              AND elmnt_ctrl_type = 'io1'
              AND ref_site_id = @site_id and stop_on is not null

            -- Find best candidate to turn ON
            DECLARE @UpdatedAirconID INT;

            SELECT TOP 1 @UpdatedAirconID = ref_aircon_id
            FROM [ems_gpio].[mas].[site_aircon_info]
            WHERE aircon_status = 'off'
              AND aircon_condition = 'G'
              AND elmnt_ctrl_type = 'io1'
              AND ref_site_id = @site_id
            ORDER BY cumulative_minutes ASC, ref_aircon_id ASC;

            -- Find bad AC to turn OFF
           

            -- Execute control changes
            IF @UpdatedAirconID IS NOT NULL
            BEGIN
                DECLARE @Param4 INT = @UpdatedAirconID;  
                DECLARE @Param5 INT = @UpdatedAirconID + 24;  

                EXEC [ems_shared].[mas].[usp_update_element_control] 
                    @site_id,@Param4,1,2,@Param5,1,'io1';
            END

           
        END
		print @site_id;
        FETCH NEXT FROM site_cursor INTO @site_id, @max_temp, @min_temp;
    END

    CLOSE site_cursor;
    DEALLOCATE site_cursor;
END;


