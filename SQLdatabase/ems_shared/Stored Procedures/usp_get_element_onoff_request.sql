
-- EXEC [mas].[usp_get_element_onoff_request]
CREATE procedure [mas].[usp_get_element_onoff_request]
  AS
BEGIN
    SET NOCOUNT ON;

    SELECT [site_code],'' as controller_code,[relay_hexa_val] 
			FROM [ems_shared].[mas].[site_element_controller_info] with (nolock)
			WHERE [is_mode_of_operate]=2 AND [is_deleted]=0
END;