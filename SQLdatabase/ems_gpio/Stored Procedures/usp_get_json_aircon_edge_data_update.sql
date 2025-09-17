
-- Exec [ems_gpio].[mas].[usp_get_json_aircon_edge_data_update] 'in24', 'EdgeAircondetailsPrimary', N'{"first_aircon_cumulative_hours":192,"second_aircon_cumulative_hours":2781,"third_aircon_cumulative_hours":2985,"fourth_aircon_cumulative_hours":152}'
CREATE PROCEDURE [mas].[usp_get_json_aircon_edge_data_update]
    @site_code VARCHAR(10) ,
	@data_belongs varchar(30) ,
    @data_Json NVARCHAR(MAX),
    @received_on VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @MsgId INT, @Msg VARCHAR(350);
    BEGIN TRANSACTION;
    BEGIN TRY
	declare @site_id int;
	select top 1   @site_id = site_id
	from [ems_shared].[mas].[site_info] WITH(NOLOCK)
	where site_short_name = @site_code;
	 If (@data_belongs = 'EdgeAircondetailsPrimary')
		BEGIN
		WITH ParsedData AS (
    SELECT 
        v.ref_aircon_id,
        TRY_CAST(JSON_VALUE(@data_Json, v.cumulative_minutes_path) AS INT) AS cumulative_minutes
		 FROM (VALUES
        (1, '$.first_aircon_cumulative_hours'),
        (2, '$.second_aircon_cumulative_hours'),
        (3, '$.third_aircon_cumulative_hours'),
        (4, '$.fourth_aircon_cumulative_hours')
			) v(ref_aircon_id, cumulative_minutes_path)
		)

				UPDATE t
				SET  
					t.cumulative_minutes = pd.cumulative_minutes,
					t.updated_date = GETDATE()
				FROM [mas].[site_aircon_info] t
				INNER JOIN ParsedData pd ON t.ref_aircon_id = pd.ref_aircon_id
				WHERE t.ref_site_id = @site_id
				  AND t.elmnt_ctrl_type = 'io1'
				  AND pd.cumulative_minutes >= t.cumulative_minutes;

				IF @@ROWCOUNT = 0 
				BEGIN
				 update [ems_gpio].[mas].[site_cabin_info]
				  set is_updated = 1
				  where site_id = @site_id and cabin_id = 1
				END

			SET @MsgId = 1;
            SET @Msg = 'EdgeAircondetailsSecondary Updated Successfully';
		END

	ELSE If (@data_belongs = 'EdgeAircondetailsSecondary')
		BEGIN
		 WITH ParsedData AS (
			SELECT 
				v.ref_aircon_id,
				TRY_CAST(JSON_VALUE(@data_Json, v.cumulative_minutes_path) AS INT) AS cumulative_minutes
			FROM (VALUES
				(1, '$.first_aircon_cumulative_hours'),
				(2, '$.second_aircon_cumulative_hours'),
				(3, '$.third_aircon_cumulative_hours'),
				(4, '$.fourth_aircon_cumulative_hours')
			) v(ref_aircon_id, cumulative_minutes_path)
		)
		 UPDATE t
			SET  
				t.cumulative_minutes = pd.cumulative_minutes,
				t.updated_date = GETDATE()
			FROM [mas].[site_aircon_info] t
			INNER JOIN ParsedData pd WITH(NOLOCK) ON t.ref_aircon_id = pd.ref_aircon_id
			WHERE t.ref_site_id = @site_id
			  AND t.elmnt_ctrl_type = 'io2'
			   AND pd.cumulative_minutes >= t.cumulative_minutes;

			 IF @@ROWCOUNT = 0 
				BEGIN
				 update [ems_gpio].[mas].[site_cabin_info]
				  set is_updated = 1
				  where site_id = @site_id and cabin_id = 2
				END
			SET @MsgId = 1;
            SET @Msg = 'EdgeAircondetailsSecondary Updated Successfully';
		END

   COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        SET @MsgId = ERROR_LINE();
        SET @Msg = ERROR_MESSAGE();
    END CATCH;
    SELECT @MsgId AS [MsgId], @Msg AS [Msg];
END;
