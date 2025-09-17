
-- EXEC [mas].[usp_mst_aircon_auto_manual_update] 12,1,1

CREATE PROCEDURE [mas].[usp_mst_aircon_auto_manual_update]
(
    @site_id int = 0,
    @is_deleted bit = '',
	@mode_id int = 0
)
AS
Begin
SET NOCOUNT ON;
DECLARE @MsgId INT, @Msg VARCHAR(250)

		DECLARE	@m_r1 INT = 1,	@m_r2 INT = 1,	@m_r3 INT = 1,	@m_r4 INT = 1,	@alarm_id int,	@received_on datetime = GETDATE(),	@utcdatetime DATETIME, @utcoffset VARCHAR(10) = '+08:00';


    BEGIN TRY
        BEGIN TRAN;

		IF (@mode_id = 1)
		BEGIN
				update [ems_shared].[mas].[site_aircon_map_info]
				  set is_deleted = @is_deleted,
				  curr_running_mins = 0,
				  calculated_running_mins = 0,
				  Aircon_start_on = NULL,
				  Aircon_status = 0,
				  Aircon_Cyclic_status = 0
				  where ref_site_id = @site_id and elmnt_ctrl_type = 'io1';

				IF (@is_deleted = 0)
				BEGIN
				UPDATE [ems_aircon].[mas].[site_cabin_info] set edge_control = 1
				WHERE site_id = @site_id  AND cabin_id = 1; 
				UPDATE [ems_aircon].[mas].[site_cabin_info] SET autocontrol = 1, is_updated = 1, aircon_updated = GETDATE(), aircon_mode = 'Auto'
				WHERE site_id = @site_id  AND edge_control = 1 AND cabin_id = 1; 

				-- need to remove
				UPDATE ems_shared.mas.site_element_control_operate_mode set operate_mode_id = 1 
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 4;
   
				UPDATE ems_advance.trans.site_element_controller_info SET attempt = 0 
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 4;


				--- for aircon db
				UPDATE [ems_aircon].[mas].site_gpio_control_operate_mode set operate_mode_id = 1 
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 4;
   
				UPDATE [ems_aircon].[trans].[site_remote_control] SET attempt = 0 
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 4;
				
				
			END

			ELSE IF (@is_deleted = 1)
			BEGIN
				IF EXISTS(SELECT 'X' from ems_advance.trans.site_element_controller_info WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 1 AND is_deleted = 0)
				BEGIN
					UPDATE ems_advance.trans.site_element_controller_info SET is_deleted = 1 WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 1 AND is_deleted = 0
				END
				IF EXISTS(SELECT 'X' from ems_advance.trans.site_element_controller_info WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 2 AND is_deleted = 0)
				BEGIN
					UPDATE ems_advance.trans.site_element_controller_info SET is_deleted = 1 WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 2 AND is_deleted = 0
				END
				IF EXISTS(SELECT 'X' from ems_advance.trans.site_element_controller_info WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 3 AND is_deleted = 0)
				BEGIN
					UPDATE ems_advance.trans.site_element_controller_info SET is_deleted = 1 WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 3 AND is_deleted = 0
				END
				IF EXISTS(SELECT 'X' from ems_advance.trans.site_element_controller_info WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 4 AND is_deleted = 0)
				BEGIN
					UPDATE ems_advance.trans.site_element_controller_info SET is_deleted = 1 WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 4 AND is_deleted = 0
				END

				UPDATE [ems_aircon].[mas].[site_cabin_info] set edge_control = 0
				WHERE site_id = @site_id  AND cabin_id = 1; 

				UPDATE [ems_aircon].[mas].[site_cabin_info] SET autocontrol = 0, is_updated = 1, aircon_updated = GETDATE(), aircon_mode = 'Manual'
				WHERE site_id = @site_id AND edge_control = 0 AND cabin_id = 1; 

				-- need to remove
				UPDATE ems_shared.mas.site_element_control_operate_mode set operate_mode_id = 2
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 4;

				-- for aircon db
				UPDATE [ems_aircon].[mas].[site_gpio_control_operate_mode] set operate_mode_id = 2
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 1 AND 4;

			

				END

		END
		ELSE IF (@mode_id = 2)
		BEGIN
			update [ems_shared].[mas].[site_aircon_map_info]
			  set is_deleted = @is_deleted,
			  curr_running_mins = 0,
			  calculated_running_mins = 0,
			  Aircon_start_on = NULL,
			  Aircon_status = 0,
			  Aircon_Cyclic_status = 0
			  where ref_site_id = @site_id and elmnt_ctrl_type = 'io2';
  
		
	

			IF (@is_deleted = 0)
			BEGIN

				UPDATE [ems_aircon].[mas].[site_cabin_info] SET autocontrol = 1, is_updated = 1, aircon_updated = GETDATE(), aircon_mode = 'Auto'
				WHERE site_id = @site_id AND edge_control = 1 AND cabin_id = 2; 


				-- need to remove
				UPDATE ems_shared.mas.site_element_control_operate_mode set operate_mode_id = 1 
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 9 AND 12;
   
			   UPDATE ems_advance.trans.site_element_controller_info SET attempt = 0 
			   WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 9 AND 12
				
				-- for aircon db
				UPDATE [ems_aircon].[mas].site_gpio_control_operate_mode set operate_mode_id = 1 
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 9 AND 12;
   
				UPDATE [ems_aircon].[trans].[site_remote_control] SET attempt = 0 
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 9 AND 12;

		
			END

			ELSE IF (@is_deleted = 1)
			BEGIN
				IF EXISTS(SELECT 'X' from ems_advance.trans.site_element_controller_info WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 9 AND is_deleted = 0)
				BEGIN
					UPDATE ems_advance.trans.site_element_controller_info SET is_deleted = 1 WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 9 AND is_deleted = 0
				END
				IF EXISTS(SELECT 'X' from ems_advance.trans.site_element_controller_info WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 10 AND is_deleted = 0)
				BEGIN
					UPDATE ems_advance.trans.site_element_controller_info SET is_deleted = 1 WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 10 AND is_deleted = 0
				END
				IF EXISTS(SELECT 'X' from ems_advance.trans.site_element_controller_info WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 11 AND is_deleted = 0)
				BEGIN
					UPDATE ems_advance.trans.site_element_controller_info SET is_deleted = 1 WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 11 AND is_deleted = 0
				END
				IF EXISTS(SELECT 'X' from ems_advance.trans.site_element_controller_info WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 12 AND is_deleted = 0)
				BEGIN
					UPDATE ems_advance.trans.site_element_controller_info SET is_deleted = 1 WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id = 12 AND is_deleted = 0
				END

				--IF EXISTS(SELECT 'X' FROM ems_shared.mas.site_aircon_map_history_info where ref_site_id = @site_id AND ref_aircon_id = 1 AND end_datetime IS NULL)
				--BEGIN
				--	UPDATE ems_shared.mas.site_aircon_map_history_info SET end_datetime = GETDATE()
				--END
				  


				UPDATE [ems_aircon].[mas].[site_cabin_info] SET autocontrol = 0, is_updated = 1, aircon_updated = GETDATE(), aircon_mode = 'Manual'
				WHERE site_id = @site_id AND edge_control = 1 AND cabin_id = 2; 

				-- need to remove
				UPDATE ems_shared.mas.site_element_control_operate_mode set operate_mode_id = 2
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 9 AND 12;

				-- for aircon db
				UPDATE [ems_aircon].[mas].[site_gpio_control_operate_mode] set operate_mode_id = 2
				WHERE site_id = @site_id AND ref_site_elmt_ctrlr_type_id BETWEEN 9 AND 12;

				--if exists (select 'X' FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] 
				--where site_id = @site_id and alarm_id between 290 and 292 and alarm_status = 1)

				--			UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info] 
				--			SET 
				--				 alarm_status = 0,
				--				 is_resolved = 1,
				--				 resolved_on = FORMAT(CAST(GETDATE() AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
				--				 updated_on = GETDATE(),
				--				 received_on_utc = GETUTCDATE(),
				--				 received_time_resolved = GETDATE()
				--			WHERE 
				--				site_id = @site_id AND alarm_id between 290 and 292 and resolved_on IS NULL;

				END

		END


			SET @MsgId = 1
			SET @Msg = 'Aircon Status Updated Successfully.';

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;

        SET @MsgId = ERROR_LINE();
        SET @Msg = 'An error occurred: ' + ERROR_MESSAGE();
    END CATCH

    SELECT @MsgId AS MsgId, @Msg AS Msg;
END
