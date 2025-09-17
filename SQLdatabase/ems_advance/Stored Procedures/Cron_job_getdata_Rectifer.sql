
-- EXEC [ems_advance].[trans].[Cron_job_getdata_Rectifer]

-- select * from [ems_basic].[exi_trans].[exi_rectifier_info] ORDER BY received_on DESC

-- select *  from [ems_basic].[exi_trans].[exi_rectifier_entry_info]

 -- select *  from [ems_basic].[exi_trans].[exi_rectifier_info]





CREATE PROCEDURE [trans].[Cron_job_getdata_Rectifer]
AS
BEGIN
    
	SET NOCOUNT ON;
    WITH RankedData AS (
        SELECT
            ri.rec_output_power,
            rei.rec_output_volt,
            ri.total_rectifier_current,
            rei.[rec_l1_input_volt],
            rei.[rec_l2_input_volt],
            rei.[rec_l3_input_volt],
            ri.site_code,
			ri.controller_code,
            CASE
                WHEN rei.[rec_l1_input_volt]   < '222' OR
                     rei.[rec_l2_input_volt]   < '222' OR
                     rei.[rec_l3_input_volt]   < '222' THEN 1
                WHEN rei.[rec_l1_input_volt]   > '245' OR
                      rei.[rec_l2_input_volt]  > '245' OR
                      rei.[rec_l3_input_volt]  > '245' THEN 2
                WHEN  rei.[rec_l1_input_volt]  >= '222' AND
                      rei.[rec_l1_input_volt]  <= '245' OR
                      rei.[rec_l2_input_volt]  >= '222' AND
                      rei.[rec_l2_input_volt]  <= '245' OR
                      rei.[rec_l3_input_volt]  >= '222' AND
                      rei.[rec_l3_input_volt]  <= '245' THEN 0
            END AS rec_l_status,
            CASE
                WHEN  rei.[rec_l1_input_volt] != '0' OR
                      rei.[rec_l2_input_volt] != '0' OR
                      rei.[rec_l3_input_volt] != '0' THEN 0
                WHEN  rei.[rec_l1_input_volt]  = '0' OR
                      rei.[rec_l2_input_volt]  = '0' OR
                      rei.[rec_l3_input_volt]  = '0' THEN 1
            END AS Acfail_rec_l_status,
            CASE
                WHEN  rei.[rec_l1_input_volt]  != '0' OR
                      rei.[rec_l2_input_volt]  != '0' OR
                      rei.[rec_l3_input_volt]  != '0' THEN 0
                WHEN  rei.[rec_l1_input_volt]  = '0' OR
                      rei.[rec_l2_input_volt]  = '0' OR
                      rei.[rec_l3_input_volt]  = '0' THEN 1
            END AS Mainfail_rec_l_status,
            CASE
                WHEN ri.rec_output_power < '100' THEN 0
                WHEN ri.rec_output_power > '100' THEN 1
            END AS rec_output_power_status,
            CASE
                WHEN rei.rec_output_volt >= '50' THEN 0
                WHEN rei.rec_output_volt > '58' THEN 1
				WHEN rei.rec_output_volt < '45' THEN 2
            END AS rec_output_status,
            CASE
                WHEN ri.total_rectifier_current < '15' THEN 0
                WHEN ri.total_rectifier_current > '15' THEN 1
            END AS total_rectifier_current_status,
            ROW_NUMBER() OVER (PARTITION BY ri.site_code ORDER BY ri.received_on DESC) AS RowNum
        FROM
            [ems_basic].[exi_trans].[exi_rectifier_info] ri
        INNER JOIN
            [ems_basic].[exi_trans].[exi_rectifier_entry_info] rei ON ri.s_no = rei.s_no
        WHERE  
            ri.received_on >= DATEADD(MINUTE, -10, GETDATE())
    )
    SELECT
        [rec_output_power],
        [total_rectifier_current],
        [rec_output_volt],
        [rec_l1_input_volt],
        [rec_l2_input_volt],
        [rec_l3_input_volt],


        total_rectifier_current_status,
        rec_output_power_status,
        rec_l_status,
        Acfail_rec_l_status,
        Mainfail_rec_l_status,
        rec_output_status,
		controller_code,
        site_code
		
    FROM
        RankedData
    WHERE
        RowNum = 1;
END
