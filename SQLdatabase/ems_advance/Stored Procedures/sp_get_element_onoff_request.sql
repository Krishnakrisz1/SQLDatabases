
--select * from [trans].[site_element_controller_info]
-- exec [trans].[sp_get_element_onoff_request]
CREATE procedure [trans].[sp_get_element_onoff_request]
  AS
BEGIN
    SET NOCOUNT ON;

		WITH groups AS (
		SELECT *,ROW_NUMBER() OVER (
							 PARTITION BY [site_code] 
							 ORDER BY [attempt], [site_code]
         			   ) AS [ROW NUMBER]
		  FROM [trans].[site_element_controller_info]
		  where [is_mode_of_operate]=2 AND [is_deleted]=0 AND [attempt]>=0
		  )
		SELECT groups.[site_code],'' as controller_code,groups.[s_no],groups.[relay_hexa_val],groups.[is_deleted],groups.[is_mode_of_operate],groups.[attempt],groups.[elemnt_ctrl_type] FROM groups
		WHERE groups.[ROW NUMBER] = 1


   -- SELECT [site_code],'' as controller_code,[s_no],[relay_hexa_val],[is_deleted] 
			--FROM [ems_advance].[trans].[site_element_controller_info] 
			--WHERE [is_mode_of_operate]=2 AND [is_deleted]=0 and [site_code]='IN-1019561' 
			---- and [s_no]=9


	--WITH groups as (select [site_code],'' as controller_code,[s_no],[relay_hexa_val],[is_deleted],[is_mode_of_operate],ROW_NUMBER() over
	--(PARTITION BY [site_code] 
	--	order by [site_code]) as [ROW NUMBER] 
	--	from [trans].[site_element_controller_info]
	--	where [is_mode_of_operate]=2 AND [is_deleted]=0) 
	--select * from groups 
	--where groups.[ROW NUMBER] =1 


END;