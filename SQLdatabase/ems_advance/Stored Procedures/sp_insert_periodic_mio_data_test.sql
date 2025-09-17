create PROCEDURE [trans].[sp_insert_periodic_mio_data_test] 
(
    @site_code VARCHAR(10),
    @data_Json NVARCHAR(MAX),
    @received_on VARCHAR(25)
)
AS
BEGIN
    DECLARE @MsgId INT, @Msg VARCHAR(350);

    -- Prevent overlapping executions
    IF EXISTS (
        SELECT 1 
        FROM sys.dm_tran_locks
        WHERE request_status = 'WAIT' 
          AND resource_associated_entity_id = OBJECT_ID('[trans].[meter_data_mio]')
    )
    BEGIN
        SET @MsgId = -1;
        SET @Msg = 'Pending transaction in progress. Retry later.';
        SELECT @MsgId AS [MsgId], @Msg AS [Msg];
        RETURN;
    END

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @ref_columns VARCHAR(30),
                @site_id INT, 
                @gateway_id INT, 
                @gateway_code VARCHAR(64) = '',
                @utcoffset VARCHAR(10) = '+08:00', 
                @utcdatetime DATETIME, 
                @logged_on DATETIME;

        -- Get gateway details
        SELECT @site_id = site_id, 
               @gateway_id = gateway_id, 
               @gateway_code = gateway_code, 
               @utcoffset = utcoffset
        FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

        SELECT @ref_columns = REPLACE(REPLACE(REPLACE(REPLACE(@received_on, '-', ''), ' ', ''), ':', ''), '.', '');
        IF ISNULL(@utcoffset, '') = '' SET @utcoffset = '+08:00';
        SELECT @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

        -- Insert data
        INSERT INTO [trans].[meter_data_mio]
        (
            [ref_columns], [ref_gateway_code], [moule_id], [module_status],
            [m_rtd1], [m_rtd2], [m_rtd3], [m_rtd4], [m_batt_volt1], [m_batt_volt2],
            [m_rtd1_status], [m_rtd2_status], [m_rtd3_status], [m_rtd4_status],
            [m_rtd1_range], [m_rtd2_range], [m_rtd3_range], [m_rtd4_range],
            [m_ip1], [m_ip2], [m_ip3], [m_ip4], [m_ip5], [m_ip6], [m_ip7], [m_ip8],
            [m_r1], [m_r2], [m_r3], [m_r4], [m_r5], [m_r6], [m_r7], [m_r8],
            [received_on]
        )
        SELECT @ref_columns, @gateway_code, 6, 1,
               Rtd1, Rtd2, Rtd3, Rtd4, Volt1, Volt2,
               S_Rtd1, S_Rtd2, S_Rtd3, S_Rtd4,
               RS_Rtd1, RS_Rtd2, RS_Rtd3, RS_Rtd4,
               I1, I2, I3, I4, I5, I6, I7, I8,
               R1, R2, R3, R4, R5, R6, R7, R8,
               @received_on
        FROM OPENJSON(@data_Json)
        WITH (
            Rtd1 DECIMAL(18,1), Rtd2 DECIMAL(18,1), Rtd3 DECIMAL(18,1), Rtd4 DECIMAL(18,1),
            Volt1 DECIMAL(18,1), Volt2 DECIMAL(18,1),
            S_Rtd1 DECIMAL(18,1), S_Rtd2 DECIMAL(18,1), S_Rtd3 DECIMAL(18,1), S_Rtd4 DECIMAL(18,1),
            RS_Rtd1 DECIMAL(18,1), RS_Rtd2 DECIMAL(18,1), RS_Rtd3 DECIMAL(18,1), RS_Rtd4 DECIMAL(18,1),
            I1 DECIMAL(18,1), I2 DECIMAL(18,1), I3 DECIMAL(18,1), I4 DECIMAL(18,1),
            I5 DECIMAL(18,1), I6 DECIMAL(18,1), I7 DECIMAL(18,1), I8 DECIMAL(18,1),
            R1 DECIMAL(18,1), R2 DECIMAL(18,1), R3 DECIMAL(18,1), R4 DECIMAL(18,1),
            R5 DECIMAL(18,1), R6 DECIMAL(18,1), R7 DECIMAL(18,1), R8 DECIMAL(18,1)
        );

        -- Update additional details
        UPDATE [trans].[meter_data_mio]
        SET [ref_gateway] = @gateway_id, 
            site_code = @site_code, 
            site_id = @site_id, 
            received_on_utc = @utcdatetime
        WHERE [ref_gateway] IS NULL AND [ref_gateway_code] = @gateway_code;

        SELECT TOP 1 @logged_on = logged_on 
        FROM [ems_advance].[trans].[meter_data_mio] 
        WHERE site_code = @site_code 
        ORDER BY received_on DESC;

        EXEC [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code, NULL, 2, @logged_on;

        SET @MsgId = 1;
        SET @Msg = 'Successfully Inserted';
        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN;
        SET @MsgId = ERROR_LINE();
        SET @Msg = ERROR_MESSAGE();
    END CATCH;

    SELECT @MsgId AS [MsgId], @Msg AS [Msg];
END;
