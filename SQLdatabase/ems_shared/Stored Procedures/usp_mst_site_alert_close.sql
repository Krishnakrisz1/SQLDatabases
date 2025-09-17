
-- EXEC [mas].[usp_mst_site_alert_close] 78,10,626,'Closed By Executeing SP'

CREATE PROCEDURE [mas].[usp_mst_site_alert_close]
(
	@user_id int = 0,
    @site_id int = 0,
	@alarm_id int = 0,
	@cabin_type varchar(10) = '',
	@reason varchar(60) = ''
)
AS
Begin
    DECLARE @MsgId INT, @Msg VARCHAR(350)
    
    BEGIN TRY
        BEGIN TRAN

        DECLARE @site_code varchar(255), @utcoffset VARCHAR(10) = '+08:00', @utcdatetime DATETIME, @received_on_utc datetime = GETUTCDATE(), @received_on_date datetime = GETDATE();
		
		select @site_code = site_short_name from [ems_shared].[mas].[site_info] where site_id = @site_id

        SELECT @utcoffset = utcoffset
        FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

        IF ISNULL(@utcoffset, '') = ''
            SET @utcoffset = '+08:00';

        SELECT @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on_utc, @utcoffset);

if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
		where site_id = @site_id and alarm_status = 1 and alarm_id = @alarm_id and @cabin_type = cabin_type and  reason_to_close is null and closed_by_userID is null)

		begin
            UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
            SET 
                 alarm_status = 0,
                 is_resolved = 1,
                 resolved_on = FORMAT(CAST(@received_on_date AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
                 updated_on = GETDATE(),
                 received_on_utc = @utcdatetime,
                 received_time_resolved = @received_on_date,
				 reason_to_close = @reason, 
				 closed_by_userID = @user_id
            WHERE 
                site_id = @site_id and alarm_status = 1 and alarm_id = @alarm_id and @cabin_type = cabin_type and reason_to_close is null and closed_by_userID is null

            SET @MsgId = 1
            SET @Msg = 'Successfully closed the Alarm';
        END
		else 
		begin
		SET @MsgId = 1
            SET @Msg = 'Cannot find the Alarm';
			end

 COMMIT TRAN
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN
        SET @MsgId = ERROR_LINE()
        SET @Msg = ERROR_MESSAGE()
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
end
