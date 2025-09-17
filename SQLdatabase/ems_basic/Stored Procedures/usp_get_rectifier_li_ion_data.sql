 
-- Exec [exi_trans].[usp_get_rectifier_li_ion_data] 31
CREATE Procedure [exi_trans].[usp_get_rectifier_li_ion_data]
(
	@controller_id int = ''
)
As
Begin
    DECLARE @s_no INT,
			@total_li_capacity FLOAT,
			@actual_li_capacity FLOAT,
            @received_on DATETIME;
 
   SELECT TOP 1  @s_no = s_no , @received_on = received_on,
			@total_li_capacity = batt_bank_capacity,
			@actual_li_capacity =batt_bank_remain_ah
    FROM [exi_trans].[exi_li_ion_info] AS lii WITH (NOLOCK)
    WHERE lii.ref_controller_id = @controller_id
    ORDER BY lii.received_on DESC;
 
    DECLARE @avg_li_module_soc FLOAT,
            @avg_li_module_soh FLOAT;
    SELECT @avg_li_module_soc = ROUND(AVG(CAST(liei.li_module_soc AS FLOAT)),1),
           @avg_li_module_soh = ROUND(AVG(CAST(liei.li_module_soh AS FLOAT)),1)
    FROM [exi_trans].[exi_li_ion_entry_info] AS liei WITH (NOLOCK)
    WHERE liei.ref_li_ion = @s_no;
 
    DECLARE @total_li_volt FLOAT,
            @total_li_curr FLOAT;
    SELECT @total_li_volt = ROUND(AVG(CAST(liei.li_volt AS FLOAT)),1),
           @total_li_curr = ROUND(AVG(CAST(liei.li_curr AS FLOAT)),1)
    FROM [exi_trans].[exi_li_ion_entry_info] AS liei WITH (NOLOCK)
    WHERE liei.ref_li_ion = @s_no;
 
    SELECT @s_no AS s_no,
           @avg_li_module_soc AS avg_li_module_soc,
           @avg_li_module_soh AS avg_li_module_soh,
           @total_li_volt AS avg_li_volt,
           @total_li_curr AS avg_li_curr,
		   @total_li_capacity AS tot_li_capacity,
		   @actual_li_capacity As act_li_capacity,
           @received_on AS received_on;
End