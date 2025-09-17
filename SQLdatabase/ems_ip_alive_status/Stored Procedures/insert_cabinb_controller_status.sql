
--- EXEC [trans].[Insert_CabinB_Controller_Status] 1,'TEST','IN-1010001','192.168.0.0',1,32,2,255
CREATE PROCEDURE [trans].[insert_cabinb_controller_status]
(    
    @Site_ID int = 0,
	@Site_Name varchar(4) = '',
	@Site_Code varchar(10) = '',
	@IP varchar(15) = '',
	@Status bit = 0,
	@Bytes int = 0,
	@RTT int = 0,
	@TTL int = 0
)
AS
BEGIN
BEGIN TRANSACTION
    BEGIN TRY
	 DECLARE @MsgId INT, @Msg VARCHAR(250)

	 INSERT INTO [trans].[Sites_CabinB_Controller_Status]
			(Site_ID,Site_Name,Site_Code,CabinB_Controller_IP,CabinB_Controller_Status,Bytes_Sent,RTT_ms,TTL)
		VALUES(@Site_ID, @Site_Name, @Site_Code, @IP, @Status, @Bytes, @RTT, @TTL);

		 SET @MsgId= 1; SET @Msg= 'Sucessfully Inserted into [Sites_CabinB_Controller_Status] table';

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

   SELECT @MsgId [MsgId],@Msg [Msg]
END;
