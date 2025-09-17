
-- exec [trans].[usp_get_server_control_request_list]
CREATE PROCEDURE [trans].[usp_get_server_control_request_list]
  AS
BEGIN
    SET NOCOUNT ON;

		WITH groups AS (
		SELECT *,ROW_NUMBER() OVER (
							 PARTITION BY [site_code] 
							 ORDER BY [attempt], [site_code]
         			   ) AS [ROW NUMBER]
		  FROM [trans].[site_remote_control]  WITH(NOLOCK)
		  where [is_mode_of_operate]=2 AND [is_deleted]=0 AND [attempt]>=0
		  )
		SELECT groups.[site_code],'' as controller_code,groups.[s_no],groups.[relay_hexa_val],groups.[is_deleted],groups.[is_mode_of_operate],groups.[attempt],groups.[elemnt_ctrl_type] FROM groups
		WHERE groups.[ROW NUMBER] = 1

END;