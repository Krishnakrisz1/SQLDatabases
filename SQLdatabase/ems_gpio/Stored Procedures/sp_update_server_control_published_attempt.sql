-- EXEC [trans].[sp_update_server_control_published_attempt] 3,'',''
CREATE PROCEDURE [trans].[sp_update_server_control_published_attempt]
(
@msno int,
@site_code varchar(10),
@hex_str varchar(MAX)
)
AS
BEGIN

	DECLARE @MsgId INT,@Msg VARCHAR(350)

	BEGIN TRY
		BEGIN TRANSACTION
			UPDATE [trans].[site_remote_control]
				SET [attempt]=([attempt]+1)
				WHERE  [s_no]=@msno AND [site_code]=@site_code AND [relay_hexa_val]=@hex_str AND [is_deleted]=0

			COMMIT TRANSACTION
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION
		SET @MsgId = ERROR_LINE()
		SET @Msg = ERROR_MESSAGE()
	END CATCH
	SELECT @MsgId as [MsgId],@Msg as [Msg]
END
