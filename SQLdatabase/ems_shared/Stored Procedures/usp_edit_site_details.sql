CREATE PROCEDURE [dbo].[usp_edit_site_details]
(
    @site_id INT,
    @site_name VARCHAR(100),
    @address VARCHAR(200),
    @latitude NUMERIC(18,9),
    @longitude NUMERIC(18,9),
    @region_id INT,
    @zone_id INT,
    @cluster_id INT,
    @time_zone_id INT,
    @status BIT
)
AS
BEGIN
    -- Check if the user has permission to edit site details
    IF NOT EXISTS (SELECT 1 FROM user_roles WHERE @site_id = @site_id AND role_id IN (1, 2))
    BEGIN
        RAISERROR('You do not have permission to edit site details', 16, 1);
        RETURN;
    END

    -- Update site details
    UPDATE sites SET
        site_name = @site_name,
        address = @address,
        latitude = @latitude,
        longitude = @longitude,
        region_id = @region_id,
        zone_id = @zone_id,
        cluster_id = @cluster_id,
        time_zone_id = @time_zone_id,
        status = @status,
        modified_by = @site_id,
        modified_at = GETDATE()
    WHERE site_id = @site_id;

    -- Check if any rows were affected by the update operation
    IF @@ROWCOUNT = 0
    BEGIN
        RAISERROR('Site with the specified ID does not exist', 16, 1);
        RETURN;
    END

    -- Send notification email to accepted mail IDs
    DECLARE @recipients VARCHAR(1000);
    SELECT @recipients = COALESCE(@recipients + ';', '') + email
    FROM users
    WHERE site_id IN (SELECT site_id FROM s_no WHERE roll_no = 1)

    DECLARE @subject VARCHAR(100) = 'Site details updated';
    DECLARE @message VARCHAR(MAX) = 'Site details have been updated for site ID ' + CAST(@site_id AS VARCHAR(10));

    EXEC msdb.dbo.sp_send_dbmail
        @profile_name = 'Mail Profile',
        @recipients = @recipients,
        @subject = @subject,
        @body = @message;

END
