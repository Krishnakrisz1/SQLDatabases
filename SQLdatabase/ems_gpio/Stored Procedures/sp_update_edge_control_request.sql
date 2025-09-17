
--  EXEC [mas].[sp_update_edge_control_request] 'IN-1019569',  N'{"acknowledge": true,"GpioData":[{"Gpio":"io1","MinimumTemperature":23,"MaximumTemperature":27,"AutoControl":true,"CyclicControl":true,"Aircon":[{"AirconID":1,"RunningDurationInMinutes":30,"Condition":"Good"},{"AirconID":2,"RunningDurationInMinutes":60,"Condition":"Good"},{"AirconID":3,"RunningDurationInMinutes":90,"Condition":"Good"},{"AirconID":4,"RunningDurationInMinutes":null,"Condition":"Bad"}]},{"Gpio":"io2","MinimumTemperature":21,"MaximumTemperature":28,"AutoControl":true,"CyclicControl":true,"Aircon":[{"AirconID":1,"RunningDurationInMinutes":30,"Condition":"Good"},{"AirconID":2,"RunningDurationInMinutes":60,"Condition":"Good"},{"AirconID":3,"RunningDurationInMinutes":90,"Condition":"Good"},{"AirconID":4,"RunningDurationInMinutes":120,"Condition":"Good"}]}]}', '2025-04-03T14:23:10.783'
CREATE PROCEDURE [mas].[sp_update_edge_control_request]
(
    @site_code VARCHAR(10),
    @data_json NVARCHAR(MAX),
    @received_on VARCHAR(30)
)

AS
BEGIN
	DECLARE @MsgId INT, @Msg VARCHAR(350);
    BEGIN TRANSACTION;
    BEGIN TRY
        DECLARE @maxVal INT, @STS BIT, @GpioData NVARCHAR(MAX);
        SELECT @maxVal = ISNULL(MAX([s_no]), 1) FROM [mas].[edge_control_request_data_log];
        DBCC CHECKIDENT ('mas.edge_control_request_data_log', RESEED, @maxVal);

		SELECT  
			@STS = COALESCE(CASE WHEN acknowledge = 'true' THEN 1 ELSE 0 END, 0)
		FROM OPENJSON(@data_json)
		WITH (
			acknowledge NVARCHAR(10), 
			GpioData NVARCHAR(MAX)
		);

		UPDATE [mas].[edge_control_request_data] 
		SET 
			is_deleted = @STS,
			updated_on = GETDATE(),
			published_on = GETDATE()
		WHERE site_code = @site_code AND is_deleted = 0;

		IF @@ROWCOUNT = 1
		BEGIN
			INSERT INTO [mas].[edge_control_request_data_log] (site_id, site_code, data_json, created_date, created_by, is_deleted)
			
			SELECT site_id, @site_code,@data_json, GETDATE(), 0, is_deleted FROM [mas].edge_control_request_data  WITH(NOLOCK)
			WHERE site_code = @site_code and is_deleted = 1;

			 SET @MsgId = 1;
            SET @Msg = 'Edge Control Log Successfully Inserted';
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