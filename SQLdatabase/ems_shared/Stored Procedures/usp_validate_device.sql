CREATE Procedure [mas].[usp_validate_device]
(
    @hash_key varchar(512) = '',
    @device_id varchar(1024) = '',
    @site_details_json nvarchar(max) = ''
)
As
Begin

    SET NOCOUNT ON;

    Declare 
        @DeviceExists bit = 0,
        @Device_ip varchar(40) = '',
        @Controller_ip varchar(40) = '',
        @physical_device_id varchar(1024) = '',
        @UTCOff varchar(10) = '+08:00',
        @Data_frequency int = 0, 
        @site_code varchar(15), 
        @site_name varchar(20), 
        @site_id int, 
        @aggregator_ip varchar(15),
        @cabina_controller_ip varchar(15),
        @cabinb_controller_ip varchar(15),
        @router_ip varchar(15),
        @poc3_ip varchar(15),
        @ref_gateway_type int,
        @is_first_time bit,
        @device_type varchar(20);

    -- Trim and normalize inputs
    SET @hash_key = LTRIM(RTRIM(@hash_key));
    SET @device_id = LTRIM(RTRIM(@device_id));

    If Exists(
        Select * 
        from [mas].[security_device_mapping] WITH(NOLOCK) 
        Where is_deleted = 0 
          and lower(hash_key) = lower(@hash_key) 
          and lower(android_device_id) = lower(@device_id)
    )
    Begin 

        -- Check if this is first time check-in
        Select @is_first_time = Case When last_check_at_utc Is Null Then 1 Else 0 End
        From [mas].[security_device_mapping] WITH(NOLOCK)
        Where is_deleted = 0 
          and lower(hash_key) = lower(@hash_key) 
          and lower(android_device_id) = lower(@device_id);

        -- Update last check-in and JSON
        Update [mas].[security_device_mapping] 
        set 
            last_check_at_utc = mas.fn_StdToUtcDatetime(getdate(), @UTCOff),
            site_details_json = @site_details_json
        Where is_deleted = 0 
          and lower(hash_key) = lower(@hash_key) 
          and lower(android_device_id) = lower(@device_id);

        -- Set installed_date only if it's null
        update [mas].[security_device_mapping] 
        set installed_date = getdate()
        Where is_deleted = 0 
          and lower(hash_key) = lower(@hash_key) 
          and lower(android_device_id) = lower(@device_id) 
          and installed_date is null;

        Set @DeviceExists = 1;

        -- Get IP values from security_device_mapping
        select 
            @Controller_ip = cabina_controller_ip,
            @physical_device_id = aggregator_ip,
            @Data_frequency = data_frequency,
            @site_code = site_code,
            @aggregator_ip = aggregator_ip, 
            @cabina_controller_ip = cabina_controller_ip, 
            @cabinb_controller_ip = cabinb_controller_ip,
            @router_ip = router_ip, 
            @poc3_ip = poc3_ip
        from [mas].[security_device_mapping] WITH(NOLOCK)
        Where is_deleted = 0 
          and lower(hash_key) = lower(@hash_key) 
          and lower(android_device_id) = lower(@device_id);

        -- Get site info
        SELECT 
            @site_id = [site_id],
            @site_name = [site_name],
            @ref_gateway_type = ref_gateway_type
        FROM [ems_shared].[mas].[site_info] WITH(NOLOCK)
        WHERE [site_short_name] = @site_code;

        -- Get device_type
        SELECT @device_type = gateway_type 
        FROM [mas].[gateway_type] 
        WHERE gateway_type_id = @ref_gateway_type 
          and is_deleted = 0; 

        -- Only proceed if site_code and device_type are valid
        IF @site_code IS NOT NULL AND ISNULL(@device_type, '') != ''
        BEGIN
            DECLARE 
                @current_aggregator_ip varchar(15),
                @current_cabina_controller_ip varchar(15),
                @current_cabinb_controller_ip varchar(15),
                @current_router_ip varchar(15),
                @current_poc3_ip varchar(15),
                @record_exists bit = 0;

            -- Fetch current values from site_devices_ip
            SELECT 
                @current_aggregator_ip = [aggregator_ip],
                @current_cabina_controller_ip = [cabina_controller_ip],
                @current_cabinb_controller_ip = [cabinb_controller_ip],
                @current_router_ip = [router_ip],
                @current_poc3_ip = [poc3_ip],
                @record_exists = 1
            FROM [ems_ip_alive_status].[mas].[site_devices_ip]
            WHERE [site_code] = @site_code 
              AND [device_type] = @device_type
              AND [is_deleted] = 0;

            -- First time check-in: INSERT
            IF @is_first_time = 1 AND @record_exists = 0
            BEGIN
                INSERT INTO [ems_ip_alive_status].[mas].[site_devices_ip]
                (
                    [site_id], [site_name], [site_code], [device_type],
                    [aggregator_ip], [cabina_controller_ip], [cabinb_controller_ip],
                    [router_ip], [poc3_ip],
                    [created_by], [created_date], [is_deleted]
                )
                VALUES (
                    @site_id, @site_name, @site_code, @device_type,
                    @aggregator_ip, @cabina_controller_ip, @cabinb_controller_ip,
                    @router_ip, @poc3_ip,
                    1, GETDATE(), 0
                );
            END
            ELSE IF @record_exists = 1
            BEGIN
                -- Check if any IP field has changed
                IF NOT (
                    ISNULL(@current_aggregator_ip, '') = ISNULL(@aggregator_ip, '') AND
                    ISNULL(@current_cabina_controller_ip, '') = ISNULL(@cabina_controller_ip, '') AND
                    ISNULL(@current_cabinb_controller_ip, '') = ISNULL(@cabinb_controller_ip, '') AND
                    ISNULL(@current_router_ip, '') = ISNULL(@router_ip, '') AND
                    ISNULL(@current_poc3_ip, '') = ISNULL(@poc3_ip, '')
                )
                BEGIN
                    -- Perform UPDATE only if values differ
                    UPDATE [ems_ip_alive_status].[mas].[site_devices_ip]
                    SET 
                        [aggregator_ip] = @aggregator_ip,
                        [cabina_controller_ip] = @cabina_controller_ip,
                        [cabinb_controller_ip] = @cabinb_controller_ip,
                        [router_ip] = @router_ip,
                        [poc3_ip] = @poc3_ip,
                        [updated_date] = GETDATE(),
                        [updated_by] = 1
                    WHERE [site_code] = @site_code 
                      AND [device_type] = @device_type
                      AND [is_deleted] = 0;

                    -- Optional: Log change if needed
                END
            END
            ELSE IF @is_first_time = 0 AND @record_exists = 0
            BEGIN
                -- Edge case: Not first time but record missing? Insert as fallback
                INSERT INTO [ems_ip_alive_status].[mas].[site_devices_ip]
                (
                    [site_id], [site_name], [site_code], [device_type],
                    [aggregator_ip], [cabina_controller_ip], [cabinb_controller_ip],
                    [router_ip], [poc3_ip],
                    [created_by], [created_date], [is_deleted]
                )
                VALUES (
                    @site_id, @site_name, @site_code, @device_type,
                    @aggregator_ip, @cabina_controller_ip, @cabinb_controller_ip,
                    @router_ip, @poc3_ip,
                    1, GETDATE(), 0
                );
            END
        END
    End
    Else
    Begin 
        If(Isnull(@hash_key,'') != '' and ISNULL(@device_id,'') != '')
        Begin
            If Not Exists(
                Select * 
                from [mas].[security_device_log] WITH(NOLOCK) 
                Where lower(hash_key) = lower(@hash_key) 
                  and lower(android_device_id) = lower(@device_id)
            )
            Begin
                Insert Into [mas].[security_device_log] 
                (hash_key, android_device_id, received_on, received_on_utc, site_details_json)
                Values (
                    @hash_key, 
                    @device_id, 
                    GETDATE(), 
                    mas.fn_StdToUtcDatetime(getdate(), @UTCOff), 
                    @site_details_json
                );
            End
        End

        Set @DeviceExists = 0;
    End

    -- Return result
    Select 
        @DeviceExists As is_device_exists,
        @Device_ip As device_ip,
        @Controller_ip As controller_ip, 
        @physical_device_id As physical_device_id, 
        @Data_frequency As data_frequency;

End