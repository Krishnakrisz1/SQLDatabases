--- Exec [exi_trans].[usp_get_report_summary_statistics_info] 'All','5','2020-05-07','2023-06-30',1
CREATE Procedure [exi_trans].[usp_get_report_summary_statistics_info]
(
	@controller_id varchar(10),
	@site_id varchar(10),
	@fdate  date = '',
     @tdate  date = '',
	 @reportid int = 0 -- 1-load,2-energy 
)
As
Begin

	If (@reportid = 1 and @site_id ='All' and @controller_id = 'All' ) 
		Begin
			Select 
			tsti.ref_gateway,ref_gateway_code,ref_controller_id,tsti.controller_code,
			op1_cum_power,op1_current,op2_current,op3_current,op4_current,
			op2_cum_power,op3_cum_power,op4_cum_power,
			si.site_id,site_code,
			received_on,
			(op1_current + op2_current + op3_current + op4_current) as tot_op_current,
			si.site_name,si.site_short_name,sci.controller_name
			from exi_trans.vw_report_summary_statistics_info as tsti with(nolock)
			Inner join ems_shared_dev.mas.site_info  as si  on si.site_id =  tsti.site_id 
			 Inner join ems_shared_dev.exi_mas.site_controller_info as sci on sci.controller_id = tsti.ref_controller_id 
			--Where tsti.ref_controller_id = @controller_id
			and tsti.received_on between CAST(@fdate as DATE) AND CAST(@tdate as DATE)
			Order by site_code ASC, controller_code ASC, received_on asc
	    End
	
	Else If (@reportid = 1  and @controller_id = 'All'   ) 
		Begin
			 Select 
			tsti.ref_gateway,ref_gateway_code,ref_controller_id,tsti.controller_code,
			op1_cum_power,op1_current,op2_current,op3_current,op4_current,
			op2_cum_power,op3_cum_power,op4_cum_power,
			si.site_id,site_code,
			received_on,
			(op1_current + op2_current + op3_current + op4_current) as tot_op_current,
			si.site_name,si.site_short_name,sci.controller_name
			from exi_trans.vw_report_summary_statistics_info as tsti with(nolock)
			Inner join ems_shared_dev.mas.site_info  as si  on si.site_id =  tsti.site_id 
			 Inner join ems_shared_dev.exi_mas.site_controller_info as sci on sci.controller_id = tsti.ref_controller_id 
			--Where tsti.ref_controller_id = @controller_id
			 where  tsti.site_id = @site_id
			and tsti.received_on between CAST(@fdate as DATE) AND CAST(@tdate as DATE)
			Order by site_code ASC, controller_code ASC, received_on asc
		End

	Else If (@reportid = 1)
	    Begin 
			Select 
			tsti.ref_gateway,ref_gateway_code,ref_controller_id,tsti.controller_code,
			op1_cum_power,op1_current,op2_current,op3_current,op4_current,
			op2_cum_power,op3_cum_power,op4_cum_power,
			si.site_id,site_code,
			received_on,
			(op1_current + op2_current + op3_current + op4_current) as tot_op_current,
			si.site_name,si.site_short_name,sci.controller_name
			from exi_trans.vw_report_summary_statistics_info as tsti with(nolock)
			Inner join ems_shared_dev.mas.site_info  as si  on si.site_id =  tsti.site_id 
			 Inner join ems_shared_dev.exi_mas.site_controller_info as sci on sci.controller_id = tsti.ref_controller_id 
			--Where tsti.ref_controller_id = @controller_id
			--and tsti.received_on between CAST(@fdate as DATE) AND CAST(@tdate as DATE)
			--Order by site_code ASC, controller_code ASC, received_on asc
		End

	Else If (@reportid = 2 and @site_id ='All' and @controller_id = 'All')
	  Begin
			Select 
			tsti.ref_gateway,ref_gateway_code,ref_controller_id,tsti.controller_code,
			batt_chg_counter,batt_cum_chg_ah,batt_cum_dischg_ah,batt_dischg_counter,
			batt_cum_chg_power,batt_cum_chg_time,batt_cum_dischg_power,batt_cum_dischg_time,
			op1_cum_power,op1_current,op2_current,op3_current,op4_current,
			op2_cum_power,op3_cum_power,op4_cum_power,
			eb_cum_kwh,eb_cum_rhrs,dg_cum_kwh,dg_cum_rhrs,si.site_id,site_code,
			received_on,si.site_name,si.site_short_name,sci.controller_name
			from exi_trans.exi_statistics_info as tsti with(nolock)
				Inner join ems_shared_dev.mas.site_info  as si  on si.site_id =  tsti.site_id 
				Inner join ems_shared_dev.exi_mas.site_controller_info as sci on sci.controller_id = tsti.ref_controller_id 
			--Where tsti.ref_controller_id = @controller_id
			and tsti.received_on between CAST(@fdate as DATE) AND CAST(@tdate as DATE)
			Order by site_code ASC, controller_code ASC, received_on asc
		End
	
	Else If (@reportid = 2  and @controller_id = 'All')
	   Begin
			Select 
			tsti.ref_gateway,ref_gateway_code,ref_controller_id,tsti.controller_code,
			batt_chg_counter,batt_cum_chg_ah,batt_cum_dischg_ah,batt_dischg_counter,
			batt_cum_chg_power,batt_cum_chg_time,batt_cum_dischg_power,batt_cum_dischg_time,
			op1_cum_power,op1_current,op2_current,op3_current,op4_current,
			op2_cum_power,op3_cum_power,op4_cum_power,
			eb_cum_kwh,eb_cum_rhrs,dg_cum_kwh,dg_cum_rhrs,si.site_id,site_code,
			received_on,si.site_name,si.site_short_name,sci.controller_name
			from exi_trans.exi_statistics_info as tsti with(nolock)
				Inner join ems_shared_dev.mas.site_info  as si  on si.site_id =  tsti.site_id 
				Inner join ems_shared_dev.exi_mas.site_controller_info as sci on sci.controller_id = tsti.ref_controller_id 
			--Where tsti.ref_controller_id = @controller_id
			 where  tsti.site_id = @site_id
			and tsti.received_on between CAST(@fdate as DATE) AND CAST(@tdate as DATE)
			Order by site_code ASC, controller_code ASC, received_on asc
       End

		Else If (@reportid = 2  )
		Begin
			Select 
			tsti.ref_gateway,ref_gateway_code,ref_controller_id,tsti.controller_code,
			batt_chg_counter,batt_cum_chg_ah,batt_cum_dischg_ah,batt_dischg_counter,
			batt_cum_chg_power,batt_cum_chg_time,batt_cum_dischg_power,batt_cum_dischg_time,
			op1_cum_power,op1_current,op2_current,op3_current,op4_current,
			op2_cum_power,op3_cum_power,op4_cum_power,
			eb_cum_kwh,eb_cum_rhrs,dg_cum_kwh,dg_cum_rhrs,si.site_id,site_code,
			received_on,si.site_name,si.site_short_name,sci.controller_name
			from exi_trans.exi_statistics_info as tsti with(nolock)
				Inner join ems_shared_dev.mas.site_info  as si  on si.site_id =  tsti.site_id 
				Inner join ems_shared_dev.exi_mas.site_controller_info as sci on sci.controller_id = tsti.ref_controller_id 
			Where tsti.ref_controller_id = @controller_id
			and tsti.received_on between CAST(@fdate as DATE) AND CAST(@tdate as DATE)
			Order by site_code ASC, controller_code ASC, received_on asc
		End
End
