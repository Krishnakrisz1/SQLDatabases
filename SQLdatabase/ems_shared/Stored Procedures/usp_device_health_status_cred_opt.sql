

CREATE procedure [mas].[usp_device_health_status_cred_opt]
(
@ref_user_id int = 0,
@active_status int = 0,  -- 0 = All, 1 - Active, 2 - InActive
@mode int = 0,
@type_table [mas].[typ_device_health_status] READONLY
)
As
Begin
	SET NOCOUNT ON;
DECLARE @MsgId INT, @Msg VARCHAR(250);

	BEGIN TRANSACTION
    BEGIN TRY
IF (@mode = 1)
BEGIN
		UPDATE sdhs
		SET sdhs.site_health_status = tt.Site_Health_Status,
		sdhs.site_down_minuts_min = tt.Site_Down_Minuts_Min,
		sdhs.site_down_minuts_max = tt.Site_Down_Minuts_Max
		FROM [mas].[site_device_health_status] as sdhs
		inner join @type_table as tt ON tt.UniqueID = sdhs.site_health_status_id

		SET @MsgId = 1
		SET @Msg = 'Device Health Status Updated Successfully.'				

END
COMMIT TRANSACTION
	END TRY
     BEGIN CATCH
        IF (XACT_STATE() <> 0)
            BEGIN
                ROLLBACK TRANSACTION
            END

        SET @MsgId= -1 --ERROR_NUMBER()
		SET @Msg=ERROR_MESSAGE()
		
     END CATCH
	 SELECT 
        @MsgId AS MsgId,
        @Msg AS Msg,
        CASE 
            WHEN @MsgId > 0 THEN CAST(1 AS BIT) 
            ELSE CAST(0 AS BIT) 
        END AS status,
        CASE 
            WHEN @MsgId > 0 THEN 'Success' 
            ELSE 'Failure' 
        END AS message;
END
