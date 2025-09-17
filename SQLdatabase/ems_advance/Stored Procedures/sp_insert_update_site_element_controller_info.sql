-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
-- EXEC [trans].[sp_insert_update_site_element_controller_info] 'IN-1019561',N'{"id":"1","hexstring":"010600120001E80F","status":"True"}','28-06-2023 05:33:57'
CREATE PROCEDURE [trans].[sp_insert_update_site_element_controller_info]
(
    @site_code VARCHAR(10),
    @data_Json NVARCHAR(MAX),
    @received_on VARCHAR(30)
)
AS
BEGIN
    DECLARE @MsgId INT, @Msg VARCHAR(350);
    BEGIN TRANSACTION;
    BEGIN TRY
        DECLARE @maxVal INT;
        SELECT @maxVal = ISNULL(MAX([s_no]), 1) FROM [trans].[site_element_controller_log];
        DBCC CHECKIDENT ('trans.site_element_controller_log', RESEED, @maxVal);

        -- Declare variables to hold JSON values
        DECLARE @ID INT, @HX NVARCHAR(MAX), @STS BIT;

        -- Extract values from JSON
        SELECT @ID = id, @HX = hexstring, 
               @STS = CASE WHEN status = 'true' THEN 1 ELSE 0 END
        FROM OPENJSON(@data_Json)
        WITH (
            id INT, 
            hexstring NVARCHAR(MAX), 
            status NVARCHAR(10)
        );

        -- Update site_element_controller_info table
        UPDATE [trans].[site_element_controller_info]
        SET [is_deleted] = @STS, 
            [updated_by] = 0, 
            [updated_date] = GETDATE(), 
            [last_update_dt_utc] = GETUTCDATE()
        WHERE [s_no] = @ID 
          AND [site_code] = @site_code 
          AND [relay_hexa_val] = @HX 
          AND [is_deleted] = 0;

		  
	
        -- If update was successful, insert into log
        IF @@ROWCOUNT = 1
        BEGIN
            INSERT INTO [trans].[site_element_controller_log]
                ([ref_site_elmt_ctrlr_type_id], [site_id], [site_code], 
                 [is_status], [is_mode_of_operate], [relay_hexa_cmd], 
                 [is_deleted], [created_by], [created_date], [last_update_dt_utc], 
                 [mod_column_id], [elemnt_ctrl_type])
            SELECT [ref_site_elmt_ctrlr_type_id], [site_id], [site_code], 
                   [is_status], [is_mode_of_operate], [relay_hexa_val], 
                   [is_deleted], 0, GETDATE(), GETUTCDATE(), mod_column_id, elemnt_ctrl_type
            FROM [trans].[site_element_controller_info]
            WHERE [s_no] = @ID 
              AND [site_code] = @site_code 
              AND [relay_hexa_val] = @HX 
              AND [is_deleted] = 1;
            
		

            SET @MsgId = 1;
            SET @Msg = 'Log Successfully Inserted';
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

