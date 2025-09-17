-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================

--select * from [trans].[meter_data_dg]
CREATE PROCEDURE [trans].[sp_insert_periodic_dg_data]
(
@site_code varchar(10),
@data_Json NVARCHAR(MAX),
@received_on varchar(25)
)
AS
BEGIN
SET NOCOUNT ON;
DECLARE @MsgId INT,@Msg VARCHAR(350)


	 --Declare @site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime;
	 -- SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	 -- from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

	 -- if(Isnull(@utcoffset,'') = '')
		--set @utcoffset = '+08:00';

		Declare @ref_columns varchar(30),@site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime,@logged_on datetime;
	 BEGIN TRY
       BEGIN TRANSACTION
	 SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);
	  SELECT @ref_columns=CAST(@gateway_id AS NVARCHAR)+REPLACE(REPLACE(REPLACE(REPLACE(@received_on, '-', ''),' ',''),':',''),'.','');

	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)


	        INSERT INTO [trans].[meter_data_dg]
			(
			  [ref_columns],[ref_gateway_code],[moule_id],[module_status],

			 [m_rv],[m_yv],[m_bv],[muA],[muB],[muC],[muAPh],[muBPh],[muCPh],[m_freq],[m_ry_v],[m_yb_v],[m_br_v],[guA],[guB]
			,[guC],[guAPh],[guBPh],[guCPh],[gFreq],[ph_A_curr],[ph_B_curr],[ph_c_curr],[earth_curr],[m_avg_ph1_watt],[m_avg_ph2_watt]
			,[m_avg_ph3_watt],[m_tot_watt],[m_rvar],[m_yvar],[m_bvar],[m_tot_var],[m_rva],[m_yva],[m_bva],[m_tot_va],[m_rpf],[m_ypf]
			,[m_bpf],[m_tot_pf],[m_dg_rpm],[m_batt_volt],[chrg_volt],[gsm_sig],[ts_rval],[ts_val],[ps_rval],[ps_val],[ls_rval],[ls_val]
			,[fs1_rval],[fs1_val],[fs2_rval],[fs2_val],[colt_level],[oil_temp],[colt_pressure],[fuel_pressure],[m_hwt],[inlet_temp],[outlet_temp]
			,[m_pressure],[fuel_consume],[m_fuel_ltrs],[m_oper_mode],[gen_delay],[rem_st_stat],[rem_st_delay],[sw_stat],[sw_tr_delay],[mains_stat]
			,[mains_delay],[m_dg_run_hr],[cumm_rmin],[cumm_rsec],[cumm_st_time],[m_dg_wh],[cumm_ekVarh],[m_dg_vah],[m_service_due_hr]
			,[mrMin],[mrSec],[m_remaining_fuel],[m_water_warning],[received_on]
			)
			SELECT @ref_columns,@gateway_code,5,1,

			        m_rv,m_yv,m_bv,muA,muB,muC,muAPh,muBPh,muCPh,m_freq,m_ry_v,m_yb_v,m_br_v,guA,guB,guC,guAPh,guBPh,guCPh,gFreq,
					ph_A_curr,ph_B_curr,ph_c_curr,earth_curr,m_avg_ph1_watt,m_avg_ph2_watt,m_avg_ph3_watt,m_tot_watt,m_rvar,m_yvar,
					m_bvar,m_tot_var,m_rva,m_yva,m_bva,m_tot_va,m_rpf,m_ypf,m_bpf,m_tot_pf,m_dg_rpm,m_batt_volt,chrg_volt,gsm_sig,ts_rval,
					ts_val,ps_rval,ps_val,ls_rval,ls_val,fs1_rval,fs1_val,fs2_rval,fs2_val,colt_level,oil_temp,colt_pressure,fuel_pressure,
					m_hwt,inlet_temp,outlet_temp,m_pressure,fuel_consume,m_fuel_ltrs,m_oper_mode,gen_delay,rem_st_stat,rem_st_delay,sw_stat,
					sw_tr_delay,mains_stat,mains_delay,m_dg_run_hr,cumm_rmin,cumm_rsec,cumm_st_time,m_dg_wh,cumm_ekVarh,m_dg_vah,m_service_due_hr,
					mrMin,mrSec,m_remaining_fuel,m_water_warning,@received_on
			FROM OPENJSON(@data_Json)
			WITH
			(
			
			m_rv  decimal(18,1),m_yv  decimal(18,1),m_bv  decimal(18,1),muA  decimal(18,1),muB  decimal(18,1),muC  decimal(18,1),muAPh  decimal(18,1),muBPh  decimal(18,1),muCPh  decimal(18,1),m_freq  decimal(18,1),m_ry_v  decimal(18,1),m_yb_v  decimal(18,1),m_br_v  decimal(18,1),guA  decimal(18,1),guB  decimal(18,1),guC  decimal(18,1),guAPh  decimal(18,1),guBPh  decimal(18,1),guCPh  decimal(18,1),gFreq  decimal(18,1),
			ph_A_curr  decimal(18,1),ph_B_curr  decimal(18,1),ph_c_curr  decimal(18,1),earth_curr  decimal(18,1),m_avg_ph1_watt  decimal(18,1),m_avg_ph2_watt  decimal(18,1),m_avg_ph3_watt  decimal(18,1),m_tot_watt  decimal(18,1),m_rvar  decimal(18,1),m_yvar  decimal(18,1),
			m_bvar  decimal(18,1),m_tot_var  decimal(18,1),m_rva  decimal(18,1),m_yva  decimal(18,1),m_bva  decimal(18,1),m_tot_va  decimal(18,1),m_rpf  decimal(18,1),m_ypf  decimal(18,1),m_bpf  decimal(18,1),m_tot_pf  decimal(18,1),m_dg_rpm  decimal(18,1),m_batt_volt  decimal(18,1),chrg_volt  decimal(18,1),gsm_sig  decimal(18,1),ts_rval  decimal(18,1),
			ts_val  decimal(18,1),ps_rval  decimal(18,1),ps_val  decimal(18,1),ls_rval  decimal(18,1),ls_val  decimal(18,1),fs1_rval  decimal(18,1),fs1_val  decimal(18,1),fs2_rval  decimal(18,1),fs2_val  decimal(18,1),colt_level  decimal(18,1),oil_temp  decimal(18,1),colt_pressure  decimal(18,1),fuel_pressure  decimal(18,1),
			m_hwt  decimal(18,1),inlet_temp  decimal(18,1),outlet_temp  decimal(18,1),m_pressure  decimal(18,1),fuel_consume  decimal(18,1),m_fuel_ltrs  decimal(18,1),m_oper_mode  decimal(18,1),gen_delay  decimal(18,1),rem_st_stat  decimal(18,1),rem_st_delay  decimal(18,1),sw_stat  decimal(18,1),
			sw_tr_delay  decimal(18,1),mains_stat  decimal(18,1),mains_delay  decimal(18,1),m_dg_run_hr  decimal(18,1),cumm_rmin  decimal(18,1),cumm_rsec  decimal(18,1),cumm_st_time  decimal(18,1),m_dg_wh  decimal(18,1),cumm_ekVarh  decimal(18,1),m_dg_vah  decimal(18,1),m_service_due_hr  decimal(18,1),
			mrMin  decimal(18,1),mrSec  decimal(18,1), m_remaining_fuel  decimal(18,1),m_water_warning  decimal(18,1)
			
			)

			  --UPDATE GATEWAY REF ID  
		  update [trans].[meter_data_dg] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		  site_id = @site_id, received_on_utc = @utcdatetime
		  where [ref_gateway] is null and [ref_gateway_code]= @gateway_code
	
		SELECT @logged_on = MAX(logged_on) FROM [ems_advance].[trans].[meter_data_dg] WITH(NOLOCK) WHERE site_code = @site_code;


		  --  Update Device Information site_device_id = 4 is DG
		  Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,NULL,4,@logged_on

	      
			 IF (XACT_STATE() = 1)
					BEGIN
						 COMMIT TRANSACTION
					END
			SET @MsgId = 1
			SET @Msg = 'Successfully Inserted'
			END TRY
			 BEGIN CATCH
				IF (XACT_STATE() <> 0)
					BEGIN
						ROLLBACK TRANSACTION
					END

				SET @MsgId=ERROR_NUMBER()
				SET @Msg=ERROR_MESSAGE()
				-- SELECT @MsgId [Column1],@Msg [Column2]
			 END CATCH

	 SELECT @MsgId [MsgId],@Msg [Msg]
END




/*   DECLARE @new_value INT;
SET @new_value = 234; 
UPDATE [ems_advance].[trans].[meter_data_dg]
SET ls_val = @new_value
--OUTPUT inserted.site_id
WHERE 
s_no < 100;   */