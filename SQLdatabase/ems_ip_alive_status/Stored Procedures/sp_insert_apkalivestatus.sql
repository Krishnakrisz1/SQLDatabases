 -- Exec [trans].[sp_insert_ApkAliveStatus] 'IN-1019564', N'{"device_id": "50411C853D0A","hash_key" : "6824451c-50411C853D0A-DXG13EAP"}', '2025-05-19 17:02:03.919'
CREATE PROCEDURE [trans].[sp_insert_apkalivestatus]
    @site_code VARCHAR(30),
    @data_json NVARCHAR(MAX),
    @received_on DATETIME
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @MsgId INT, @Msg VARCHAR(250);
	BEGIN TRY
	BEGIN TRANSACTION

		DECLARE @Site_ID INT,@Site_Name VARCHAR(30), @Device_ID NVARCHAR(50), @Hash_Key VARCHAR(50), @Alive_Status BIT;

		-- Get Site_ID and Site_Name from the master table
		SELECT 
			@Site_ID = sd.Site_ID,
			@Site_Name = sd.Site_Name
		FROM [ems_IP_alive_status].[mas].[Site_Devices_IP] sd WITH(NOLOCK)
		WHERE sd.Site_Code = @site_code;



		SELECT @Device_ID = device_id, @hash_key = hash_key
		FROM OPENJSON(@data_json)
		WITH(
			device_id NVARCHAR(20),
			hash_key NVARCHAR(35)
		);
		
		-- Set Alive_Status Default Value
		SET @Alive_Status = 1;

		-- Insert into the table
		INSERT INTO [trans].[sites_aggregator_alive_signal] (
			Site_ID,
			Site_Name,
			Site_Code,
			Device_ID,
			Hash_Key,
			Alive_Status,
			Received_On,
			Logged_On
		)
		VALUES (
			@Site_ID,
			@Site_Name,
			@site_code,
			@Device_ID,
			@Hash_Key,
			@Alive_Status,
			@received_on,
			GETDATE()
		);

		SET @MsgId = 1;
		SET @Msg = 'Inserted';

		 COMMIT TRANSACTION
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
