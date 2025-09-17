
-- Exec [mas].[usp_get_cron_job_aircon_update]
CREATE PROCEDURE [mas].[usp_get_cron_job_aircon_update]

AS
--BEGIN
--    SET NOCOUNT ON;

--	Declare @currtmp Int,@max_tmp Int,@min_tmp Int,@tblTmpTransdata  VARCHAR(50) ;
--	DECLARE @tmpmasteraircontbl TABLE (
--    aircon_name VARCHAR(200),
--    aircon_id INT,
--    cyclic_time INT,
--    aircon_status varchar(10),
--	running_minutes Int,
--	cumulative_minutes Int,
--	start_on datetime,
--	stop_on datetime
--);
    
--	SELECT TOP 1 @currtmp = temperature
--	FROM [Aircon].[dbo].[temperature_config]
--	WHERE site_id = 12 and is_deleted = 0;
--	IF @currtmp IS NOT NULL
--	BEGIN
--	  update TOP (1) [Aircon].[dbo].[temperature_config]
--	 set is_deleted = 1
--	WHERE site_id = 12 and  is_deleted = 0;
--	UPDATE [Aircon].[mas].[aircon_config]
--	set aircon_status = 'off'
--	where condition = 'Bad'and aircon_status = 'on'

--	SELECT @max_tmp = max_temp,
--		   @min_tmp = min_temp
--	FROM [Aircon].[mas].[Cabin_config]
--	WHERE site_id = 12 AND cabin_id = 1;
--	     DECLARE @OncurrairconCount INT;
--			SELECT @OncurrairconCount = COUNT(*)
--			FROM [Aircon].[mas].[aircon_config]
--			WHERE [aircon_status] = 'on' AND [condition] = 'Good';

--		IF (@currtmp < @max_tmp AND @currtmp >= @min_tmp And @OncurrairconCount > 0)
--		BEGIN		
--			update mas.aircon_config 
--			set start_on = getdate()
--			where aircon_status = 'on' and start_on is null and condition = 'Good'

--			 update mas.aircon_config 
--			 set running_minutes =  DATEDIFF(MINUTE,start_on, getdate()) 
--			 where condition ='Good' and aircon_status = 'on'

--		   SELECT TOP 1 *FROM [Aircon].[mas].[aircon_config]
--		    WHERE running_minutes >= cyclic_time and aircon_status = 'on';

--		   Declare @off_aircon_id int,@ref_aircon_id int;
--		   SELECT @ref_aircon_id = aircon_id 
--			FROM [Aircon].[mas].[aircon_config]
--			WHERE [cyclic_time] >= [running_minutes] and aircon_status = 'on'

--		   SELECT TOP 1 @off_aircon_id = aircon_id
--			FROM [Aircon].[mas].[aircon_config]
--			WHERE site_id = 12 and aircon_status = 'off' and condition = 'Good';
--			print @off_aircon_id;
--				DECLARE @curr_OffairconCount INT;


--				SELECT @curr_OffairconCount = COUNT(*)
--				FROM [Aircon].[mas].[aircon_config]
--				WHERE [aircon_status] = 'off' AND [condition] = 'Good';

--				IF (@curr_OffairconCount = 0)
--				BEGIN		
--					WITH TargetAircon AS (
--						SELECT TOP 1 aircon_id
--						FROM [Aircon].[mas].[aircon_config]
--						WHERE 
--							[aircon_status] = 'on' AND
--							[running_minutes] >= [cyclic_time]
--						ORDER BY 
--						[running_minutes] DESC ,
--						[cumulative_minutes] DESC,
--						aircon_id ASC  
--						)
--					UPDATE ac
--					SET 
--						[aircon_status] = 'off',
--						[running_minutes] = 0,
--						[cumulative_minutes] = 
--							CASE 
--								WHEN [running_minutes] = 0 
--								THEN [cumulative_minutes] 
--								ELSE [cumulative_minutes] +  running_minutes 
--							END,
--						[start_on] = NULL,
--						[stop_on] = GETDATE()
--					FROM [Aircon].[mas].[aircon_config] ac
--					INNER JOIN TargetAircon ta ON ac.aircon_id = ta.aircon_id;
--					DECLARE @RowCount INT;
--					SET @RowCount = @@ROWCOUNT;
--					 DECLARE @2OffairconCount INT;

--					SELECT @2OffairconCount = COUNT(*)
--					FROM [Aircon].[mas].[aircon_config]
--					WHERE [aircon_status] = 'off' AND [condition] = 'Good';


--					IF (@RowCount > 0 and @2OffairconCount > 1)
--					IF @RowCount > 0
--					BEGIN
--					WITH CTE AS (
--						SELECT TOP 1 [aircon_id]
--						FROM [Aircon].[mas].[aircon_config]
--						WHERE [aircon_status] = 'off' AND [condition] = 'Good'
--						ORDER BY 
--							[cumulative_minutes] ASC,  -- Primary order by cumulative_minutes
--							[aircon_id] ASC            -- Secondary order by aircon_id if cumulative_minutes are the same

--					)
--					UPDATE [Aircon].[mas].[aircon_config]
--					SET [aircon_status] = 'on',
--						[start_on] = GETDATE(),
--						[stop_on] = NULL
--					WHERE [aircon_id] IN (SELECT [aircon_id] FROM CTE);
--						PRINT 'Success: Aircon status updated successfully.';
--					END
--				END

--				ELSE
--				BEGIN
--				WITH CTE AS (
--				SELECT TOP 1 [aircon_id]
--				FROM [Aircon].[mas].[aircon_config]
--				WHERE [running_minutes] >= [cyclic_time] AND [aircon_status] = 'on'
--				ORDER BY 
--					[running_minutes] DESC,
--					[cumulative_minutes] DESC,
--					[aircon_id] ASC
--					 )
--				UPDATE [Aircon].[mas].[aircon_config]
--				SET [aircon_status] = 'off',
--					[running_minutes] = 0,
--					[cumulative_minutes] =
--						CASE
--							WHEN [running_minutes] = 0 THEN [cumulative_minutes]
--							ELSE [cumulative_minutes] + running_minutes
--						END,
--					[start_on] = NULL,
--					[stop_on] = GETDATE()
--				WHERE [aircon_id] IN (SELECT [aircon_id] FROM CTE);

--				DECLARE @RowCount1 INT;
--				SET @RowCount1 = @@ROWCOUNT;

--				 DECLARE @1OffairconCount INT
--				SELECT @1OffairconCount = COUNT(*)
--				FROM [Aircon].[mas].[aircon_config]
--				WHERE [aircon_status] = 'off' AND [condition] = 'Good';

--					IF (@RowCount1 > 0 and @1OffairconCount > 1)
--					BEGIN
--					WITH CTE AS (
--						SELECT TOP 1 [aircon_id]
--						FROM [Aircon].[mas].[aircon_config]
--						WHERE [aircon_status] = 'off' AND [condition] = 'Good'
--						ORDER BY 
--							[cumulative_minutes] ASC,  -- Primary order by cumulative_minutes
--							[aircon_id] ASC            -- Secondary order by aircon_id if cumulative_minutes are the same

--					)
--					UPDATE [Aircon].[mas].[aircon_config]
--					SET [aircon_status] = 'on',
--						[start_on] = GETDATE(),
--						[stop_on] = NULL
--					WHERE [aircon_id] IN (SELECT [aircon_id] FROM CTE);
--						PRINT 'Success: Aircon status updated successfully.';
--					END

--				END

--			  DECLARE @OffairconCount INT,@onairconCount INT ;

--			SELECT @OffairconCount = COUNT(*)
--			FROM [Aircon].[mas].[aircon_config]
--			WHERE [aircon_status] = 'off' AND [condition] = 'Good';

--			SELECT @onairconCount = COUNT(*)
--			FROM [Aircon].[mas].[aircon_config]
--			WHERE [aircon_status] = 'on' AND [condition] = 'Good';
			

--			--IF (@OffairconCount > 1 )
--			--BEGIN
			
				
--			--END
--		END;
--		--IF (@currtmp < @max_tmp AND @currtmp >= @min_tmp And @OncurrairconCount = 0)
--		--BEGIN
--		-- WITH CTE AS (
--		--		SELECT TOP 1 [aircon_id]
--		--		FROM [Aircon].[dbo].[aircon_config]
--		--		WHERE [aircon_status] = 'off' AND [condition] = 'Good'
--		--		ORDER BY 
--		--			[cumulative_minutes] ASC,  -- Primary order by cumulative_minutes
--		--			[aircon_id] ASC            -- Secondary order by aircon_id if cumulative_minutes are the same

--		--	)
--		--	UPDATE [Aircon].[dbo].[aircon_config]
--		--	SET [aircon_status] = 'on',
--		--		[start_on] = GETDATE(),
--		--		[stop_on] = NULL
--		--	WHERE [aircon_id] IN (SELECT [aircon_id] FROM CTE);
--		--END
--		ELSE IF (@currtmp < @min_tmp)
--		BEGIN 
--		UPDATE mas.aircon_config
--		SET running_minutes = DATEDIFF(MINUTE, start_on, GETDATE())
--		WHERE condition = 'Good' AND aircon_status = 'on';

--		 UPDATE [Aircon].[mas].[aircon_config]
--		 SET[aircon_status] = 'off',[running_minutes] = 0,
--		 [cumulative_minutes] = 
--		CASE 
--			WHEN [running_minutes] > 0 
--			THEN [cumulative_minutes] + [running_minutes]
--			ELSE [cumulative_minutes] 
--		END,
--		[start_on] = NULL,
--		[stop_on] = GETDATE()
--		where condition = 'Good'and aircon_status = 'on'
--		END

--		ELSE IF (@currtmp >= @max_tmp)
--			BEGIN
				
--				UPDATE mas.aircon_config
--				SET running_minutes = DATEDIFF(MINUTE, start_on, GETDATE())
--				WHERE condition = 'Good' AND aircon_status = 'on';

				
--				WITH CTE AS (
--					SELECT TOP 1 [aircon_id]
--					FROM [Aircon].[mas].[aircon_config]
--					WHERE [aircon_status] = 'off' AND [condition] = 'Good'
--					ORDER BY 
--						[cumulative_minutes] ASC,  -- Primary order by cumulative_minutes
--						[aircon_id] ASC            -- Secondary order by aircon_id if cumulative_minutes are the same

--				)

			
--				UPDATE [Aircon].[mas].[aircon_config]
--				SET [aircon_status] = 'on',
--					[start_on] = GETDATE(),
--					[stop_on] = NULL
--				WHERE [aircon_id] IN (SELECT [aircon_id] FROM CTE);
--			END

--		INSERT INTO @tmpmasteraircontbl (
		       
--				aircon_name,
--				aircon_id,
--				cyclic_time,
--				aircon_status,
--				running_minutes,
--				cumulative_minutes,
--				start_on,
--				stop_on
--			)
--			SELECT 
--				aircon_name,
--				aircon_id,
--				cyclic_time,
--				aircon_status,
--				running_minutes,
--				cumulative_minutes,
--				start_on,
--				stop_on
--			FROM mas.aircon_config 
--			WHERE condition = 'Good';
--		select * from @tmpmasteraircontbl

--		INSERT INTO [Aircon].[mas].[aircon_history]
--		(
--			[time],
--			[temperature],
--			[aircon_1],
--			[aircon_1_cyclic_time],
--			[aircon_1_running_minutes],
--			[aircon_1_cumulative_time],
--			[aircon_2],
--			[aircon_2_cyclic_time],
--			[aircon_2_running_minutes],
--			[aircon_2_cumulative_time],
--			[aircon_3],
--			[aircon_3_cyclic_time],
--			[aircon_3_running_minutes],
--			[aircon_3_cumulative_time],
--			[aircon_4],
--			[aircon_4_cyclic_time],
--			[aircon_4_running_minutes],
--			[aircon_4_cumulative_time],
--			[received_on]
--		)
--		SELECT TOP 1
--		    CONVERT(INT, DATEADD(MINUTE, 2, GETDATE())) AS [time],  
--			@currtmp,
--			MAX(CASE WHEN [aircon_id] = 1 THEN [aircon_status] ELSE NULL END) AS [aircon_1],
--			MAX(CASE WHEN [aircon_id] = 1 THEN CONVERT(INT, [cyclic_time]) ELSE NULL END) AS [aircon_1_cyclic_time],
--			MAX(CASE WHEN [aircon_id] = 1 THEN CONVERT(INT, [running_minutes]) ELSE NULL END) AS [aircon_1_running_minutes],
--			MAX(CASE WHEN [aircon_id] = 1 THEN CONVERT(INT, [cumulative_minutes]) ELSE NULL END) AS [aircon_1_cumulative_time],

--			MAX(CASE WHEN [aircon_id] = 2 THEN [aircon_status] ELSE NULL END) AS [aircon_2],
--			MAX(CASE WHEN [aircon_id] = 2 THEN CONVERT(INT, [cyclic_time]) ELSE NULL END) AS [aircon_2_cyclic_time],
--			MAX(CASE WHEN [aircon_id] = 2 THEN CONVERT(INT, [running_minutes]) ELSE NULL END) AS [aircon_2_running_minutes],
--			MAX(CASE WHEN [aircon_id] = 2 THEN CONVERT(INT, [cumulative_minutes]) ELSE NULL END) AS [aircon_2_cumulative_time],

--			MAX(CASE WHEN [aircon_id] = 3 THEN [aircon_status] ELSE NULL END) AS [aircon_3],
--			MAX(CASE WHEN [aircon_id] = 3 THEN CONVERT(INT, [cyclic_time]) ELSE NULL END) AS [aircon_3_cyclic_time],
--			MAX(CASE WHEN [aircon_id] = 3 THEN CONVERT(INT, [running_minutes]) ELSE NULL END) AS [aircon_3_running_minutes],
--			MAX(CASE WHEN [aircon_id] = 3 THEN CONVERT(INT, [cumulative_minutes]) ELSE NULL END) AS [aircon_3_cumulative_time],

--			MAX(CASE WHEN [aircon_id] = 4 THEN [aircon_status] ELSE NULL END) AS [aircon_4],
--			MAX(CASE WHEN [aircon_id] = 4 THEN CONVERT(INT, [cyclic_time]) ELSE NULL END) AS [aircon_4_cyclic_time],
--			MAX(CASE WHEN [aircon_id] = 4 THEN CONVERT(INT, [running_minutes]) ELSE NULL END) AS [aircon_4_running_minutes],
--			MAX(CASE WHEN [aircon_id] = 4 THEN CONVERT(INT, [cumulative_minutes]) ELSE NULL END) AS [aircon_4_cumulative_time],

--			GETDATE() AS [received_on]
--		FROM 
--			[Aircon].[mas].[aircon_config]
--		WHERE 
--			[is_deleted] = 0
--		GROUP BY 
--			[site_id]
--		ORDER BY 
--			[site_id] DESC  
--	END
	

	   
--END;
