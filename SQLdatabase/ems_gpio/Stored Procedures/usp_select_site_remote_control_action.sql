
-- Exec [ems_gpio].[trans].[usp_select_site_remote_control_action] 16
CREATE PROCEDURE [trans].[usp_select_site_remote_control_action]
(
@site_id int = 0
)
AS
BEGIN

Declare @ref_gateway_type Int;
 select @ref_gateway_type = ref_gateway_type from  [ems_shared].[mas].[site_info] where site_id = @site_id
 If (@ref_gateway_type = 4) -- Full Fledge site events
 BEGIN
     IF EXISTS (
        SELECT 1
        FROM [ems_gpio].[trans].[site_remote_control_log]
        WHERE site_id = @site_id
          AND created_date >= DATEADD(DAY, -7, GETDATE())
         
    )
    BEGIN
        -- Show records from last 7 days
       SELECT      
    CASE s.ref_site_elmt_ctrlr_type_id
        WHEN 1 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin A - Aircon 1 - Auto' WHEN 2 THEN 'Cabin A - Aircon 1 - Manual' END
        WHEN 2 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin A - Aircon 2 - Auto' WHEN 2 THEN 'Cabin A - Aircon 2 - Manual' END
        WHEN 3 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin A - Aircon 3 - Auto' WHEN 2 THEN 'Cabin A - Aircon 3 - Manual' END
        WHEN 4 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin A - Aircon 4 - Auto' WHEN 2 THEN 'Cabin A - Aircon 4 - Manual' END
        WHEN 5 THEN 'Cabin A - ARS Recti - Manual'
        WHEN 6 THEN 'Cabin A - ARS 2 - Manual'
        WHEN 7 THEN 'Cabin A - Spare - Manual'
        WHEN 8 THEN 'Cabin A - Genset - Manual'
        WHEN 9 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin B - Aircon 1 - Auto' WHEN 2 THEN 'Cabin B - Aircon 1 - Manual' END
        WHEN 10 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin B - Aircon 2 - Auto' WHEN 2 THEN 'Cabin B - Aircon 2 - Manual' END
        WHEN 11 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin B - Aircon 3 - Auto' WHEN 2 THEN 'Cabin B - Aircon 3 - Manual' END
        WHEN 12 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin B - Aircon 4 - Auto' WHEN 2 THEN 'Cabin B - Aircon 4 - Manual' END
        WHEN 13 THEN 'Cabin B - ARS Recti - Manual'
        WHEN 14 THEN 'Cabin B - ARS 2 - Manual'
        WHEN 15 THEN 'Cabin B - Spare - Manual'
        WHEN 16 THEN 'Cabin B - Spare - Manual'
        ELSE 'Unknown'
    END AS event_name,
    CASE s.is_status WHEN 1 THEN 'ON' WHEN 0 THEN 'OFF' ELSE 'Unknown' END AS status,
    s.ref_site_elmt_ctrlr_type_id,
    s.created_date AS raised_on,
    ISNULL(u.user_first_name + ' ' + u.user_last_name, 'NA') AS raised_by
	
FROM [ems_gpio].[trans].[site_remote_control_log] s
LEFT JOIN [ems_shared].[mas].[user_info] u 
    ON s.created_by = u.s_no
WHERE 
    s.site_id = @site_id  and s.is_deleted = 0
    AND s.created_date >= DATEADD(DAY, -7, GETDATE())
ORDER BY s.created_date DESC;
    END

    ELSE -- Basic,Mini site events
    BEGIN
        
       SELECT  top 50    
    CASE s.ref_site_elmt_ctrlr_type_id
        WHEN 1 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin A - Aircon 1 - Auto' WHEN 2 THEN 'Cabin A - Aircon 1 - Manual' END
        WHEN 2 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin A - Aircon 2 - Auto' WHEN 2 THEN 'Cabin A - Aircon 2 - Manual' END
        WHEN 3 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin A - Aircon 3 - Auto' WHEN 2 THEN 'Cabin A - Aircon 3 - Manual' END
        WHEN 4 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin A - Aircon 4 - Auto' WHEN 2 THEN 'Cabin A - Aircon 4 - Manual' END
        WHEN 5 THEN 'Cabin A - ARS Recti - Manual'
        WHEN 6 THEN 'Cabin A - ARS 2 - Manual'
        WHEN 7 THEN 'Cabin A - Spare - Manual'
        WHEN 8 THEN 'Cabin A - Genset - Manual'
        WHEN 9 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin B - Aircon 1 - Auto' WHEN 2 THEN 'Cabin B - Aircon 1 - Manual' END
        WHEN 10 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin B - Aircon 2 - Auto' WHEN 2 THEN 'Cabin B - Aircon 2 - Manual' END
        WHEN 11 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin B - Aircon 3 - Auto' WHEN 2 THEN 'Cabin B - Aircon 3 - Manual' END
        WHEN 12 THEN CASE s.is_mode_of_operate WHEN 1 THEN 'Cabin B - Aircon 4 - Auto' WHEN 2 THEN 'Cabin B - Aircon 4 - Manual' END
        WHEN 13 THEN 'Cabin B - ARS Recti - Manual'
        WHEN 14 THEN 'Cabin B - ARS 2 - Manual'
        WHEN 15 THEN 'Cabin B - Spare - Manual'
        WHEN 16 THEN 'Cabin B - Spare - Manual'
        ELSE 'Unknown'
    END AS event_name,
    CASE s.is_status WHEN 1 THEN 'ON' WHEN 0 THEN 'OFF' ELSE 'Unknown' END AS status,
    s.ref_site_elmt_ctrlr_type_id,
    s.created_date AS raised_on,
    ISNULL(u.user_first_name + ' ' + u.user_last_name, 'NA') AS raised_by
	
FROM [ems_gpio].[trans].[site_remote_control_log] s
LEFT JOIN [ems_shared].[mas].[user_info] u 
    ON s.created_by = u.s_no
WHERE 
    s.site_id = @site_id and s.is_deleted = 0
   
ORDER BY s.created_date DESC;
    END
 END

-- ELSE
 --BEGIN

 --   IF EXISTS (
 --       SELECT 1
 --       FROM [ems_gpio].[trans].[site_remote_control_log]
 --       WHERE site_id = @site_id
 --         -- AND is_deleted = 0 -- Uncomment if needed
 --         AND created_date >= DATEADD(DAY, -3, GETDATE())
 --         AND ref_site_elmt_ctrlr_type_id IN (5,6,7,8,13,14,15,16)
 --   )
 --   BEGIN
 --       -- Show records from last 7 days
 --       SELECT      
 --           CASE s.ref_site_elmt_ctrlr_type_id
 --               WHEN 5 THEN 'ARS Recti - Manual'
 --               WHEN 6 THEN 'ARS 2 - Manual'
              
 --               WHEN 8 THEN 'Genset - Manual'
 --               WHEN 13 THEN 'ARS Recti - Manual'
 --               WHEN 14 THEN 'ARS 2 - Manual'
               
 --               ELSE 'Unknown'
 --           END AS event_name,
 --           CASE s.is_status WHEN 1 THEN 'ON' WHEN 0 THEN 'OFF' ELSE 'Unknown' END AS status,
 --           s.ref_site_elmt_ctrlr_type_id,
 --           s.created_date AS raised_on,
 --           ISNULL(u.user_first_name + ' ' + u.user_last_name, 'NA') AS raised_by
 --       FROM [ems_gpio].[trans].[site_remote_control_log] s
 --       LEFT JOIN [ems_shared].[mas].[user_info] u 
 --           ON s.created_by = u.s_no
 --       WHERE 
 --           s.site_id = @site_id  and s.is_deleted = 0
          
 --           AND s.created_date >= DATEADD(DAY, -7, GETDATE())
 --           AND s.ref_site_elmt_ctrlr_type_id IN (5,6,7,8,13,14,15,16)
 --       ORDER BY s.created_date DESC;
 --   END
 --   ELSE
 --   BEGIN
        
 --       SELECT  top 50     
 --           CASE s.ref_site_elmt_ctrlr_type_id
 --               WHEN 5 THEN 'ARS Recti - Manual'
 --               WHEN 6 THEN 'ARS 2 - Manual'
 --               WHEN 7 THEN 'Spare - Manual'
 --               WHEN 8 THEN 'Genset - Manual'
 --               WHEN 13 THEN 'ARS Recti - Manual'
 --               WHEN 14 THEN 'ARS 2 - Manual'
 --               WHEN 15 THEN 'Spare - Manual'
 --               WHEN 16 THEN 'Spare - Manual'
 --               ELSE 'Unknown'
 --           END AS event_name,
 --           CASE s.is_status WHEN 1 THEN 'ON' WHEN 0 THEN 'OFF' ELSE 'Unknown' END AS status,
 --           s.ref_site_elmt_ctrlr_type_id,
 --           s.created_date AS raised_on,
 --           ISNULL(u.user_first_name + ' ' + u.user_last_name, 'NA') AS raised_by
 --       FROM [ems_gpio].[trans].[site_remote_control_log] s
 --       LEFT JOIN [ems_shared].[mas].[user_info] u 
 --           ON s.created_by = u.s_no
 --       WHERE 
 --           s.site_id = @site_id  and s.is_deleted = 0
            
 --           AND s.ref_site_elmt_ctrlr_type_id IN (5,6,7,8,13,14,15,16)
 --       ORDER BY s.created_date DESC;
 --   END
 --END
 

END