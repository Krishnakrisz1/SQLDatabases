
/*	Declare @type_table [mas].[typ_cam_gridOrder_info]
	
	Insert  @type_table Values (1,2);
	Insert  @type_table Values (2,1);
	Insert  @type_table Values (3,3);

	exec [mas].[usp_mst_site_set_IPcam_gridOrder] 96,1,@type_table		*/

CREATE PROCEDURE [mas].[usp_mst_site_set_IPcam_gridOrder]
(
    @site_id int = 0,
    @user_id int = 0,
    @type_table [mas].[typ_cam_gridOrder_info] READONLY
)
AS
BEGIN
    DECLARE @MsgId INT, @Msg VARCHAR(250);
    
    BEGIN TRANSACTION;

    BEGIN TRY
        IF EXISTS (SELECT 'X' FROM [mas].[site_IPcameras_gridOrder] WHERE ref_site = @site_id AND ref_user = @user_id)
        BEGIN
            DELETE FROM [mas].[site_IPcameras_gridOrder]
            WHERE ref_site = @site_id AND ref_user = @user_id;

            INSERT INTO [mas].[site_IPcameras_gridOrder] ([ref_user], [ref_site], [created_by], [updated_by], [updated_date], [ref_camera], [camera_order])
            SELECT @user_id, @site_id, @user_id, @user_id, GETDATE(), [camera_id], [camera_order]
            FROM @type_table;

            SET @MsgId = 2;
            SET @Msg = 'Grid view order updated successfully.';
        END
        ELSE
        BEGIN
            INSERT INTO [mas].[site_IPcameras_gridOrder] ([ref_user], [ref_site], [created_by], [ref_camera], [camera_order])
            SELECT @user_id, @site_id, @user_id, [camera_id], [camera_order]
            FROM @type_table;

            SET @MsgId = 1;
            SET @Msg = 'Grid view order created successfully.';
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;

        SET @MsgId = ERROR_NUMBER();
        SET @Msg = ERROR_MESSAGE();
    END CATCH;

    SELECT @MsgId AS [MsgId], @Msg AS [Msg];
END
