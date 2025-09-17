	-- Exec [trans].[cron_job_gpio_primary_connection] 
	CREATE PROCEDURE [trans].[cron_job_gpio_primary_connection] 
     
	AS
	BEGIN
		DECLARE @MsgId INT, @Msg VARCHAR(350)
		DECLARE @cabin_type VARCHAR(100) = 'Cabin A';

	BEGIN TRY
		BEGIN TRAN
		SET NOCOUNT ON;

		DECLARE @AlertID INT = 60;

		-- Get all active sites with valid gateway types
		SELECT 
		     si.site_id,
			si.site_short_name AS site_code,
			si.ref_gateway_type AS gateway_type
		INTO #ActiveSites
		FROM [ems_shared].[mas].[site_info] si WITH(NOLOCK)
		WHERE si.is_deleted = 0 
		  AND si.ref_gateway_type IN (1, 2, 4);

		-- Get latest data per site
		SELECT 
			site_code,
			received_on,
			received_on_utc
		INTO #LatestData
		FROM (
			SELECT 
				site_code,
				received_on,
				received_on_utc,
				ROW_NUMBER() OVER (PARTITION BY site_code ORDER BY received_on DESC) AS rn
			FROM [trans].[gpio_data_primary] WITH(NOLOCK)
		) t
		WHERE rn = 1;

		-- Recent data within last 10 minutes
		SELECT site_code
		INTO #RecentData
		FROM #LatestData
		WHERE received_on >= DATEADD(MINUTE, -10, GETDATE());

		-- Update live status: recent data
		IF EXISTS (SELECT 1 FROM #RecentData)
		BEGIN
			UPDATE [mas].[site_cabin_info]
			SET gpio_live_status = 1,
				aircon_updated = GETDATE()
			WHERE site_code IN (SELECT site_code FROM #RecentData)
			  AND cabin_id = 1;

			UPDATE esti
			SET 
				esti.is_resolved = 1,
				esti.alarm_status = 0,
				esti.updated_on = GETDATE(),
				esti.received_time_resolved = GETDATE(),
				esti.received_on_utc = GETUTCDATE()
			FROM ems_basic.exi_trans.exi_sys_traps_info esti
			JOIN #RecentData tmpsh ON esti.site_code  = tmpsh.site_code 
			WHERE esti.alarm_id = @AlertID 
			  AND esti.is_resolved = 0 
			  AND esti.cabin_type = @cabin_type;
		END

		-- Stale or no data ever
		;WITH SitesWithNoRecent AS (
			SELECT 
			    s.site_id,
				s.site_code,
				ld.received_on,
				ld.received_on_utc
			FROM #ActiveSites s
			LEFT JOIN #LatestData ld ON s.site_code = ld.site_code 
		)
		SELECT * INTO #StaleOrNoData FROM SitesWithNoRecent WHERE received_on IS NULL OR received_on < DATEADD(MINUTE, -10, GETDATE());

		-- Separate stale from never-sent
		SELECT * INTO #NeverSent FROM #StaleOrNoData WHERE received_on IS NULL;
		SELECT * INTO #Stale FROM #StaleOrNoData WHERE received_on IS NOT NULL;

		-- select * from #Stale

		
SELECT 
    s.*
	Into #manualcumulative
FROM 
    #Stale s
	
LEFT JOIN 
    ems_gpio.mas.site_cabin_info c WITH(NOLOCK) ON s.site_id = c.site_id
WHERE 
    c.autocontrol = 0 and c.cabin_id = 1;


	
	select ai.* 
	Into #aircon_cumulative
	from ems_gpio.mas.site_aircon_info ai WITH(NOLOCK)
	left join #manualcumulative mc on mc.site_id = ai.ref_site_id 
	where ai.elmnt_ctrl_type = 'io1' and mc.site_id = ai.ref_site_id and start_on is not null

	

	UPDATE ai
	SET 
		cumulative_minutes = CASE 
			WHEN ai.cumulative_minutes > 0 
			THEN DATEDIFF(MINUTE, ai.start_on, GETDATE()) + ai.cumulative_minutes
			ELSE DATEDIFF(MINUTE, ai.start_on, GETDATE())
		END,
		start_on = NULL
	FROM ems_gpio.mas.site_aircon_info ai WITH(NOLOCK)
	INNER JOIN #manualcumulative mc ON mc.site_id = ai.ref_site_id
	WHERE  ai.start_on IS NOT NULL and ai.elmnt_ctrl_type = 'io1' ;
		 

		
	

		-- Update stale sites
		   IF EXISTS (SELECT 1 FROM #Stale)
        BEGIN
           -- Perform the UPDATE
		UPDATE [mas].[site_cabin_info]
		SET gpio_live_status = 0,
			aircon_updated = GETDATE()
		WHERE site_code IN (SELECT site_code FROM #Stale)
		  AND cabin_id = 1;

		DECLARE @site_code VARCHAR(10);

		SELECT @site_code = site_code FROM #Stale;

		-- Print the number of rows updated
		PRINT 'Number of rows updated: ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' ' + CAST(@site_code AS VARCHAR(20));

            INSERT INTO ems_basic.exi_trans.exi_sys_traps_info 
            (
                ref_gateway, ref_gateway_code, site_id_name, alarm_id, alarm_desc, 
                alarm_status, alarm_severity, alarm_datetime, is_resolved, 
                received_on, logged_on, site_id, site_code, received_on_utc, cabin_type, alert_type
            )
            SELECT 
                si.ref_gateway, 
                si.site_short_name ,
                si.site_name, 
                ai.alert_id , 
                ai.alert_desc , 
                1, 
                ai.ref_alert_severity, 
                FORMAT(GETDATE(), 'dd/MM/yyyy-HH:mm:ss'), 
                0, 
                DATEADD(MINUTE, 10, tmpsh.received_on), 
                GETDATE(), 
                si.site_id,
                tmpsh.site_code , 
                DATEADD(MINUTE, 10, tmpsh.received_on_utc),
                @cabin_type,
                'Reactive'
            FROM #Stale tmpsh
            INNER JOIN [ems_shared].[mas].[site_info] si WITH (NOLOCK)
                ON tmpsh.site_code  = si.site_short_name 
            INNER JOIN [ems_shared].[mas].[alert_info] ai WITH (NOLOCK)
                ON ai.alert_id = @AlertID 
                AND ai.is_active = 0
            WHERE NOT EXISTS (
                    SELECT 1 
                    FROM ems_basic.exi_trans.exi_sys_traps_info exi WITH(NOLOCK)
                    WHERE exi.site_code = tmpsh.site_code 
                      AND exi.alarm_id = @AlertID
                      AND exi.is_resolved = 0
                      AND exi.cabin_type = @cabin_type
                )
              AND EXISTS (
                    SELECT 1 
                    FROM STRING_SPLIT(ai.gateway_type_list, ',') s  
                    WHERE TRY_CAST(s.value AS INT) = si.ref_gateway_type
                );
        END

		-- Update never-sent sites
		IF EXISTS (SELECT 1 FROM #NeverSent)
		BEGIN
			UPDATE [mas].[site_cabin_info]
			SET gpio_live_status = 0,
				aircon_updated = GETDATE()
			WHERE site_code IN (SELECT site_code FROM #NeverSent)
			  AND cabin_id = 1;
		END

		-- Cleanup
		DROP TABLE IF EXISTS #ActiveSites;
		DROP TABLE IF EXISTS #LatestData;
		DROP TABLE IF EXISTS #RecentData;
		DROP TABLE IF EXISTS #StaleOrNoData;
		DROP TABLE IF EXISTS #Stale;
		DROP TABLE IF EXISTS #NeverSent;

		COMMIT TRAN
	END TRY
	BEGIN CATCH
		ROLLBACK TRAN
		SET @MsgId = ERROR_LINE();
		SET @Msg = ERROR_MESSAGE();
	END CATCH

		SELECT @MsgId AS [MsgId], @Msg AS [Msg];
	END
