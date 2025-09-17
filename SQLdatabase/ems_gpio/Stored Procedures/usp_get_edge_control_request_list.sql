
-- Exec [mas].[usp_get_edge_control_request_list]
CREATE PROCEDURE [mas].[usp_get_edge_control_request_list]

AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @MsgId INT, @Msg VARCHAR(350), @tmptbl varchar(255);
	BEGIN TRANSACTION;
    BEGIN TRY
		

		WITH SiteJson AS (
		SELECT 
			c.site_id,
			c.site_code,
			(
				SELECT 
					CAST(0 AS BIT) AS acknowledge, 
					(
						SELECT 
							CASE 
								WHEN cc.cabin_id = 1 THEN 'io1' 
								WHEN cc.cabin_id = 2 THEN 'io2' 
							END AS Gpio,
							cc.min_temp AS MinimumTemperature,
							cc.max_temp AS MaximumTemperature,
							CAST(cc.autocontrol AS BIT) AS AutoControl,
							CAST(cc.cyclic_optional AS BIT) AS CyclicControl,
							(
								SELECT 
									a.ref_aircon_id AS AirconID,
									CASE 
										WHEN a.aircon_duration IS NULL THEN 0 
										ELSE a.aircon_duration 
									END AS RunningDurationInMinutes,
									CASE 
										WHEN a.aircon_condition = 'G' THEN 'Good' 
										WHEN a.aircon_condition = 'B' THEN 'Bad' 
									END AS Condition,
									CASE
										WHEN a.cumulative_minutes IS NULL THEN 0
										ELSE a.cumulative_minutes
									END AS CumulativeMinutes
								FROM [mas].[site_aircon_info] a
								WHERE a.ref_site_id = c.site_id
								AND (
									(cc.cabin_id = 1 AND a.elmnt_ctrl_type = 'io1') OR 
									(cc.cabin_id = 2 AND a.elmnt_ctrl_type = 'io2')
								)
								ORDER BY a.ref_aircon_id
								FOR JSON PATH
							) AS Aircon
						FROM [mas].[site_cabin_info] cc
						WHERE cc.site_id = c.site_id 
						AND cc.edge_control = 1 
						AND cc.is_updated = 1
						AND cc.gpio_live_status = 1
						ORDER BY cc.cabin_id
						FOR JSON PATH
					) AS GpioData
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
			) AS Gpio_json	
		FROM [mas].[site_cabin_info] c
		WHERE c.is_updated = 1 and c.edge_control = 1 and c.gpio_live_status = 1
		GROUP BY c.site_id, c.site_code
	)

	MERGE [mas].[edge_control_request_data] AS target
	USING SiteJson AS source
		ON target.site_id = source.site_id

	WHEN MATCHED THEN
		UPDATE SET 
			target.data_json = source.Gpio_json,
			target.is_deleted = 0,
			target.attempt = 0,
			target.published_on = NULL,
			target.updated_on = GETDATE()

	WHEN NOT MATCHED BY TARGET THEN
		INSERT (
			site_id,
			site_code,
			data_json,
			created_date,
			created_by,
			is_deleted,
			attempt
		)
		VALUES (
			source.site_id,
			source.site_code,
			source.Gpio_json,
			GETDATE(),
			1,  
			0,
			0
		);


		SELECT site_code, data_json, s_no FROM [mas].[edge_control_request_data] WITH(NOLOCK)
		WHERE is_deleted = 0 AND data_json_valid = 1 AND published_on IS NULL;


		 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
       IF (XACT_STATE() <> 0)
            BEGIN
                ROLLBACK TRANSACTION
            END
        SET @MsgId = ERROR_LINE();
        SET @Msg = ERROR_MESSAGE();
    END CATCH;

END;