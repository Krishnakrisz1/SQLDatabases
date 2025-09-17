
--- EXEC [mas].[Get_Site_Devices_IP] 
CREATE PROCEDURE [mas].[get_site_devices_ip]
AS
BEGIN
BEGIN TRANSACTION
    BEGIN TRY
	 DECLARE @MsgId INT, @Msg VARCHAR(250)

		SELECT * FROM [mas].[Site_Devices_IP] WITH(NOLOCK) WHERE Is_deleted = 0

	COMMIT TRANSACTION
		END TRY
     BEGIN CATCH
        IF (XACT_STATE() <> 0)
            BEGIN
                ROLLBACK TRANSACTION
            END
        SET @MsgId= ERROR_NUMBER()
		SET @Msg= ERROR_MESSAGE()
		
     END CATCH
	 if (@MsgId IS NOT NULL AND @Msg IS NOT NULL)
   SELECT @MsgId [MsgId],@Msg [Msg]
END;
