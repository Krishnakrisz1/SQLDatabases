-- Exec [exi_trans].[usp_get_rectifier_liion_info] 405,1
CREATE Procedure [exi_trans].[usp_get_rectifier_liion_info]
(
	@controller_id int = 0,
	@user_id int = 0
)
As
Begin

	Declare @s_no int =0;

	Select top 1 @s_no = s_no from [exi_trans].[exi_li_ion_info] as tsli with(nolock)
	Where tsli.ref_controller_id = @controller_id
	Order by tsli.received_on desc;

	Select top 1 
	tsli.installed_module,
    tsli.active_module,
    tsli.module_capacity,
    tsli.batt_bank_capacity,
    tsli.batt_bank_remain_ah,
    tsli.batt_bank_bus_volt,
    tsli.chg_curr_smps,
    tsli.module_chg_curr_limit,
    tsli.module_max_curr,
    tsli.batt_bank_ambient_temp,
    tsli.batt_bank_float_volt,
    tsli.batt_bank_chg_volt,
    tsli.dischg_curr_limit,
ISNULL(
    CASE 
        WHEN ROUND(
                (NULLIF(CAST(tsli.batt_bank_remain_ah AS DECIMAL(18,2)), 0) /
                 NULLIF(CAST(tsli.batt_bank_capacity AS DECIMAL(18,2)), 0)
                ) * 100, 
                2
             ) > 100 
            THEN CAST(100.00 AS DECIMAL(5,2))
        ELSE 
            CAST(
                ROUND(
                    (NULLIF(CAST(tsli.batt_bank_remain_ah AS DECIMAL(18,2)), 0) /
                     NULLIF(CAST(tsli.batt_bank_capacity AS DECIMAL(18,2)), 0)
                    ) * 100, 
                    2
                ) AS DECIMAL(5,2)
            )
    END, 
    CAST(0.00 AS DECIMAL(5,2))
) AS battery_discharge_capacity,

    tsli.received_on	
	from [exi_trans].[exi_li_ion_info] as tsli with(nolock)
	Where tsli.ref_controller_id = @controller_id
	Order by tsli.received_on desc 
	
	Select 
	tsliey.li_index, mbts.battery_status, tsliey.li_volt, tsliey.li_curr, tsliey.li_temp, tsliey.li_module_soc, tsliey.li_module_soh
	from [exi_trans].[exi_li_ion_entry_info] as tsliey with(nolock)
	join [exi_mas].[battery_status] as mbts with(nolock) on tsliey.li_status = mbts.battery_status_id
	Where tsliey.ref_li_ion = @s_no

End
