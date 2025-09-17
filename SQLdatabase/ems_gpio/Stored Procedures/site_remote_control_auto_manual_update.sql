
-- EXEC [mas].[site_remote_control_auto_manual_update] 12,0,1

CREATE PROCEDURE [mas].[site_remote_control_auto_manual_update]
(
    @site_id int = 0,
    @is_deleted bit = '',  -- 0 for Auto  / 1 for Manual
	@mode_id int = 0    -- 1 for Cabin A / 2 Cabin B
)
AS
Begin
SET NOCOUNT ON;
DECLARE @MsgId INT, @Msg VARCHAR(250)
    BEGIN TRY
        BEGIN TRAN;

		IF (@mode_id = 1)
		BEGIN

			IF (@is_deleted = 0)
			BEGIN

				

				UPDATE [mas].[site_gpio_control_operate_mode] set operate_mode_id = 1 
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 4;
   
				UPDATE [trans].[site_remote_control] SET attempt = 0 
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 4;
				
				UPDATE [ems_gpio].[mas].[site_aircon_info]  
				SET  cumulative_minutes = CASE 
						WHEN cumulative_minutes > 0 
						THEN DATEDIFF(MINUTE, start_on, GETDATE()) + cumulative_minutes
						ELSE DATEDIFF(MINUTE, start_on, GETDATE())
					END,
					start_on = NUll,
					stop_on = null
				WHERE 
					ref_site_id = @site_id 
					AND ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 4 
					AND start_on IS NOT NULL

				update [mas].[site_aircon_history]
				set off_time = getdate(),
				running_minutes = DATEDIFF(MINUTE, on_time, GETDATE())
				where ref_site_id = @site_id and elmnt_ctrl_type = 'io1';

				UPDATE [mas].[site_cabin_info] SET autocontrol = 1, is_updated = 1, updated_date = GETDATE(), aircon_mode = 'Auto'
				WHERE site_id = @site_id  AND cabin_id = 1; 

				SET @MsgId = 1
				SET @Msg = 'Cabin A Status Auto Updated Successfully.';
				
			END

			ELSE IF (@is_deleted = 1)
			BEGIN 

				UPDATE [mas].[site_cabin_info] SET autocontrol = 0, is_updated = 1, updated_date = GETDATE(), aircon_mode = 'Manual'
				WHERE site_id = @site_id AND cabin_id = 1; 

				update [mas].[site_aircon_history]
				set off_time = getdate(),
				running_minutes = DATEDIFF(MINUTE, on_time, GETDATE())
				where ref_site_id = @site_id and elmnt_ctrl_type = 'io1';

				UPDATE [mas].[site_gpio_control_operate_mode] set operate_mode_id = 2
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 4;

				SET @MsgId = 1
				SET @Msg = 'Cabin A Status Manual Updated Successfully.';

			END

		END
		ELSE IF (@mode_id = 2)
		BEGIN

			IF (@is_deleted = 0)
			BEGIN
			     
				UPDATE [ems_gpio].[mas].[site_aircon_info]  
				SET  cumulative_minutes = CASE 
						WHEN cumulative_minutes > 0 
						THEN DATEDIFF(MINUTE, start_on, GETDATE()) + cumulative_minutes
						ELSE DATEDIFF(MINUTE, start_on, GETDATE())
					END,
					start_on = NUll,
					stop_on = null
				WHERE 
					ref_site_id = @site_id 
					AND ref_site_elmt_ctrlr_type_id BETWEEN 9 AND 12 
					AND start_on IS NOT NULL 

				update [mas].[site_aircon_history]
				set off_time = getdate(),
				running_minutes = DATEDIFF(MINUTE, on_time, GETDATE())
				where ref_site_id = @site_id and elmnt_ctrl_type = 'io2';

				UPDATE [mas].[site_cabin_info] SET autocontrol = 1, is_updated = 1, updated_date = GETDATE(), aircon_mode = 'Auto'
				WHERE site_id = @site_id AND cabin_id = 2; 

				UPDATE [mas].site_gpio_control_operate_mode set operate_mode_id = 1 
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 9 AND 12;
   
				UPDATE [trans].[site_remote_control] SET attempt = 0 
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 9 AND 12;

				SET @MsgId = 1
				SET @Msg = 'Cabin B Status Auto Updated Successfully.';
		
			END

			ELSE IF (@is_deleted = 1)
			BEGIN
				
				UPDATE [mas].[site_cabin_info] SET autocontrol = 0, is_updated = 1, updated_date = GETDATE(), aircon_mode = 'Manual'
				WHERE site_id = @site_id  AND cabin_id = 2; 

				
				update [mas].[site_aircon_history]
				set off_time = getdate(),
				running_minutes = DATEDIFF(MINUTE, on_time, GETDATE())
				where ref_site_id = @site_id and elmnt_ctrl_type = 'io2';
			
				UPDATE [mas].[site_gpio_control_operate_mode] set operate_mode_id = 2
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 9 AND 12;

				SET @MsgId = 1
				SET @Msg = 'Cabin B Status Manual Updated Successfully.';
				
			END

		END			

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;

        SET @MsgId = ERROR_LINE();
        SET @Msg = 'An error occurred: ' + ERROR_MESSAGE();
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
