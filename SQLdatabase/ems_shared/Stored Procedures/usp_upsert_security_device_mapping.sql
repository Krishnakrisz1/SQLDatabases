/*
EXEC [mas].[usp_upsert_security_device_mapping]
    @Device_ID = '50411C856BB4',
    @Final_Hash_Key = '68999225-50411C856BB4-ZS8Q9GH6',
    @site_code = 'EMSK010064',
    @aggregator_ip = '172.16.19.39',
    @cabina_controller_ip = '172.16.19.28',
    @cabinb_controller_ip = '',
    @router_ip = '172.16.19.1',
    @poc3_ip = '172.16.10.30',
    @firmware_version = 'Mini_v1.0.0',
    @Data_frequency = 2;

*/
CREATE PROCEDURE [mas].[usp_upsert_security_device_mapping]
(
    @Device_ID NVARCHAR(50),
    @Final_Hash_Key NVARCHAR(50),
    @site_code NVARCHAR(50),
    @aggregator_ip VARCHAR(15) = NULL,
    @cabina_controller_ip VARCHAR(15) = NULL,
    @cabinb_controller_ip VARCHAR(15) = NULL,
    @router_ip VARCHAR(15) = NULL,
    @poc3_ip VARCHAR(15) = NULL,
    @firmware_version VARCHAR(20) = NULL,
    @Data_frequency INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @site_id INT;

    -- -----------------------------
    -- Step 1: Clean and normalize inputs
    -- -----------------------------
    SET @site_code = LTRIM(RTRIM(@site_code));
    SET @cabinb_controller_ip = NULLIF(@cabinb_controller_ip, ''); -- Convert empty string to NULL

    -- Use @cabina_controller_ip as default fallback for missing IPs
    SET @aggregator_ip = ISNULL(NULLIF(@aggregator_ip, ''), @cabina_controller_ip);
    SET @router_ip = ISNULL(NULLIF(@router_ip, ''), @cabina_controller_ip);
    SET @poc3_ip = ISNULL(NULLIF(@poc3_ip, ''), @cabina_controller_ip);

    -- -----------------------------
    -- Step 2: Get site_id from site_info
    -- -----------------------------
    SELECT @site_id = site_id 
    FROM [ems_shared].[mas].[site_info] 
    WHERE site_short_name = @site_code;

    IF @site_id IS NULL
    BEGIN
        RAISERROR('Error: No site found for site_code = %s', 16, 1, @site_code);
        RETURN -1;
    END

    -- -----------------------------
    -- Step 3: Check if record exists
    -- -----------------------------
    IF NOT EXISTS (SELECT 1 FROM [mas].[security_device_mapping] WHERE site_code = @site_code)
    BEGIN
        -- INSERT new record
        INSERT INTO [mas].[security_device_mapping] (
            [android_device_id],
            [hash_key],
            [site_id],
            [site_code],
            [aggregator_ip],
            [cabina_controller_ip],
            [cabinb_controller_ip],
            [router_ip],
            [poc3_ip],
            [firmware_version],
            [created_date],
            [last_check_at_utc],
            [data_frequency],
            [is_deleted]
        )
        VALUES (
            @Device_ID,
            @Final_Hash_Key,
            @site_id,
            @site_code,
            @aggregator_ip,
            @cabina_controller_ip,
            @cabinb_controller_ip,
            @router_ip,
            @poc3_ip,
            @firmware_version,
            GETDATE(),
            NULL,  -- Will be set on first check-in
            @Data_frequency,
            0
        );
    END
    ELSE
    BEGIN
        -- UPDATE existing record
        UPDATE [mas].[security_device_mapping]
        SET 
            android_device_id = @Device_ID,
            hash_key = @Final_Hash_Key,
            site_id = @site_id,
            aggregator_ip = @aggregator_ip,
            cabina_controller_ip = @cabina_controller_ip,
            cabinb_controller_ip = @cabinb_controller_ip,
            router_ip = @router_ip,
            poc3_ip = @poc3_ip,
            firmware_version = ISNULL(@firmware_version, firmware_version), -- Preserve if not provided
            updated_date = GETDATE(),
            data_frequency = @Data_frequency
        WHERE site_code = @site_code;
    END

    -- -----------------------------
    -- Step 4: Return last 10 records for verification (optional)
    -- -----------------------------
    SELECT TOP 10 security_device_map_id,site_id,site_code,hash_key,android_device_id,data_frequency,last_check_at_utc,aggregator_ip,cabina_controller_ip,cabinb_controller_ip,router_ip,poc3_ip
    FROM [mas].[security_device_mapping]
    ORDER BY security_device_map_id DESC;

END
