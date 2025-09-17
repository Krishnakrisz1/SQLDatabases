-- Exec [exi_trans].[usp_get_runningon_status] 23,12
CREATE Procedure [exi_trans].[usp_get_runningon_status]
(
    @site_id int = 0,
    @user_id int = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
     
        BEGIN TRANSACTION;

        Declare @gateway int = 0;

        SELECT @gateway = ref_gateway 
        FROM ems_shared.mas.site_info 
        WHERE site_id = @site_id;

       
        SELECT TOP 1
            msys.system_status,
            tdcps.received_on
        FROM exi_trans.exi_dc_power_system AS tdcps WITH(NOLOCK)
        INNER JOIN exi_mas.system_status AS msys WITH(NOLOCK)
            ON tdcps.sys_status = msys.system_status_id
        WHERE tdcps.ref_gateway = @gateway 
          AND tdcps.sys_status <> 'no'
        ORDER BY tdcps.received_on DESC;

       
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
      
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;


