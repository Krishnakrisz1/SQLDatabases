-- EXEC [mas].[sp_update_edge_control_publish_attempt] 1,'IN-1019565'
CREATE PROCEDURE [mas].[sp_update_edge_control_publish_attempt]
(
@msno int,
@site_code varchar(15)
)
AS
BEGIN

	DECLARE @MsgId INT,@Msg VARCHAR(350)

	BEGIN TRY
		BEGIN TRANSACTION
			UPDATE [mas].[edge_control_request_data]
				SET [attempt] = ([attempt]+1),
				updated_on = GETDATE()
				WHERE  [s_no] = @msno AND [site_code] = @site_code AND [is_deleted] = 0;
			
			UPDATE [mas].[site_cabin_info]
				SET is_updated = 0,
				updated_date = GETDATE()
				WHERE site_code = @site_code  AND gpio_live_status = 1;

			COMMIT TRANSACTION
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION
		SET @MsgId = ERROR_LINE()
		SET @Msg = ERROR_MESSAGE()
	END CATCH
	SELECT @MsgId as [MsgId],@Msg as [Msg]
END