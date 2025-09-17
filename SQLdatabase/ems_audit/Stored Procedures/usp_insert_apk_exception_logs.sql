CREATE PROCEDURE [trans].[usp_insert_apk_exception_logs]
    @site_code NVARCHAR(50),
    @data_json NVARCHAR(MAX),
    @received_on DATETIME
AS
BEGIN
     SET NOCOUNT ON;
	 DECLARE @MsgId INT, @Msg VARCHAR(250);

    BEGIN TRY
        -- Parse the JSON array and insert into the table
        INSERT INTO [trans].[ems_apk_exception_logs] (site_code, message, received_on, logged_on)
        SELECT
            @site_code AS site_code,
            JSON_VALUE(log.value, '$.log_message') AS message,
			TRY_CAST(JSON_VALUE(log.value, '$.log_time') AS DATETIME) AS logged_on,
            @received_on AS received_on            
        FROM OPENJSON(@data_json) AS log;

		SET @MsgId = 1;
		SET @Msg = 'Inserted';
    END TRY
      BEGIN CATCH
        IF (XACT_STATE() <> 0)
            BEGIN
                ROLLBACK TRANSACTION
            END

        SET @MsgId=ERROR_NUMBER()
		SET @Msg=ERROR_MESSAGE()

     END CATCH

	 SELECT @MsgId [MsgId],@Msg [Msg]
END
