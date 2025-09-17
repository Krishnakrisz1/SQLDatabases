-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [trans].[sp_insert_periodic_eb_data]
(
@site_code varchar(10),
@data_Json NVARCHAR(MAX),
@received_on varchar(25)
)
AS
BEGIN
SET NOCOUNT ON;
DECLARE @MsgId INT,@Msg VARCHAR(350)
BEGIN TRY
     BEGIN TRAN

	  Declare @site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime, @logged_on datetime;
	  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset);
	        
			INSERT INTO [trans].[meter_data_piu]
			([ref_columns],[ref_gateway_code],[moule_id],[module_status],
			 [m_rv],[m_yv],[m_bv],[m_avg_ph_v],
			 [m_ry_v],[m_yb_v],[m_br_v],[m_avg_li_v],
			 [m_ri],[m_yi],[m_bi],[m_avg_ph_i],
			 [m_rkva],[m_ykva],[m_bkva],[m_tot_kva],
			 [m_rkw],[m_ykw],[m_bkw],[m_tot_kw],
			 [m_rkvar],[m_ykvar],[m_bkvar],[m_tot_kvar],
			 [m_rpf],[m_ypf],[m_bpf],[m_tot_pf],[m_freq],
			 [m_eb_kwh],[m_eb_kvah],[m_eb_lag_kvarh],[m_eb_lead_kvarh],
			 [m_dg_kwh],[m_dg_kvah],[m_dg_lag_kvarh],[m_dg_lead_kvarh],
			 [m_eb_run_hr],[m_eb_down_hr],[m_dg_run_hr],[m_fail_int],[m_rpm],
			 [m_rv_thd],[m_yv_thd],[m_bv_thd],[m_ri_thd],[m_yi_thd],[m_bi_thd],
			 [m_pt_seq],[m_r_ct_rev],[m_y_ct_rev],[m_b_ct_rev],
			 [m_tower_curr],[m_peri_curr],[m_batt_v1],[m_batt_v2],
			 [m_io_ip1],[m_io_ip2],[m_io_ip3],
			 [m_fuel_temp],[m_fuel_msb],[m_fuel_lsb],[m_batt_v1_ad],[m_batt_v2_ad],
			 [received_on])
			 SELECT CAST(@gateway_id AS NVARCHAR)+ReceivedOn,@gateway_code,3,1,
			        Rv,Yv,Bv,AvgPhv,RYv,YBv,BRv,AvgLv,Ri,Yi,Bi,Avgi,
					RkVa,YkVa,BkVa,TotkVa,RkW,YkW,BkW,TotkW,
					RkVar,YkVar,BkVar,TotkVar,Rpf,Ypf,Bpf,Totpf,Freq,
					EBkWh,EBkVah,EBLagkVarh,EBLeadkVarh,
					DGkWh,DGkVah,DGLagkVarh,DGLeadkVarh,
					EBRhr,EBDhr,DGRhr,Fails,Rpm,
					RvThd,YvThd,BvThd,RiThd,YiThd,BiThd,
					PTSeq,RCTRev,YCTRev,BCTRev,
					TowerCur,PeriCur,Volt1,Volt2,
					I1,I2,I3,FuelTemp,FuelMsb,FuelLsb,
					Volt1Ad,Volt2Ad,FileReceivedDate
			 FROM OPENJSON(@data_Json)
			 WITH(
			 ReceivedOn varchar(25),
			 Rv decimal(18,1),Yv decimal(18,1),Bv decimal(18,1),AvgPhv decimal(18,1),
			 RYv decimal(18,1),YBv decimal(18,1),BRv decimal(18,1),AvgLv decimal(18,1),
			 Ri decimal(18,1),Yi decimal(18,1),Bi decimal(18,1),Avgi decimal(18,1),
			 RkVa decimal(18,1),YkVa decimal(18,1),BkVa decimal(18,1),TotkVa decimal(18,1),
			 RkW decimal(18,1),YkW decimal(18,1),BkW decimal(18,1),TotkW decimal(18,1),
			 RkVar decimal(18,1),YkVar decimal(18,1),BkVar decimal(18,1),TotkVar decimal(18,1),
			 Rpf decimal(18,2),Ypf decimal(18,2),Bpf decimal(18,2),Totpf decimal(18,2),Freq decimal(18,2),
			 EBkWh decimal(18,1),EBkVah decimal(18,1),EBLagkVarh decimal(18,1),EBLeadkVarh decimal(18,1),
			 DGkWh decimal(18,1),DGkVah decimal(18,1),DGLagkVarh decimal(18,1),DGLeadkVarh decimal(18,1),
			 EBRhr int,EBDhr int,DGRhr int,Fails int,Rpm int,
			 RvThd decimal(18,1),YvThd decimal(18,1),BvThd decimal(18,1),
			 RiThd decimal(18,1),YiThd decimal(18,1),BiThd decimal(18,1),
			 PTSeq int,RCTRev int,YCTRev int,BCTRev int,
			 TowerCur decimal(18,1),PeriCur decimal(18,1),Volt1 decimal(18,1),Volt2 decimal(18,1),
			 I1 int,I2 int,I3 int,FuelTemp decimal(18,1),FuelMsb decimal(18,1),FuelLsb decimal(18,1),
			 Volt1Ad decimal(18,1),Volt2Ad decimal(18,1),FileReceivedDate datetime
			 )

			   --UPDATE GATEWAY REF ID  
		  update [trans].[meter_data_piu] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		  site_id = @site_id, received_on_utc = @utcdatetime
		  where [ref_gateway] is null and [ref_gateway_code]= @gateway_code
	
		SELECT top 1 @logged_on = logged_on FROM [ems_advance].[trans].[meter_data_piu] WHERE site_code = @site_code  order by received_on desc


		  --  Update Device Information site_device_id = 1 is Grid
		  Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,NULL,1,@logged_on


	        SET @MsgId = 1
			SET @Msg = 'Successfully Inserted'
			COMMIT TRAN
			END TRY
			BEGIN CATCH
						ROLLBACK TRAN
						SET @MsgId = ERROR_LINE()
						SET @Msg = ERROR_MESSAGE()
			END CATCH
			SELECT @MsgId as [MsgId],@Msg as [Msg]


	 SELECT @MsgId [MsgId],@Msg [Msg]
END
