  
-- =============================================  
-- Author:  <Author,,Name>  
-- Create date: <Create Date,,>  
-- Description: <Description,,>  
-- =============================================  
/* EXEC [exi_trans].[sp_insert_exi_battery_info] 'IN-1019558','CTR-000002',N'{  
 "BattCount": "4",  
 "TotBattCurrent": "2.0",  
 "BattTemp": "48.5",  
 "IsTempCompEnable": "0",  
 "TempCompFactor": "3",  
 "VRLABattCapacity": "150",  
 "VRLABCLFactorStd": "20",  
 "VRLABCLFactorAlt": "20",  
 "BattTempHighHys": "-5.0",  
 "BattTempHighThd": "55.0",  
 "TempCompUThd": "55.8",  
 "TempCompLThd": "52.0",  
 "IsConfigChargeTempAbortEnable": "0",  
 "ChargeMaxTempAbortThd": "50.0",  
 "ChargeMaxTempAbortHys": "-10.0",  
 "IsConfigChargeDurationAbortEnable": "0",  
 "ChargeDurationAbortThd": "600",  
 "ChargeAbortResetTime": "60",  
 "IsConfigEqualizeModeEnable": "1",  
 "EqualizeVolt": "56.0",  
 "EqualizeModeStartHr": "12",  
 "EqualizeModeDuration": "40",  
 "EqualizeModeDayInterval": "45",  
 "EqualizeModeMaxTempThd": "60.0",  
 "ExtendedChrgVolt": "64.5",  
 "BattTempLowThd": "5.0",  
 "BattTempLowHys": "5.0",  
 "BatteryEntry": [{  
  "BattIndex": "1",  
  "BattVoltage": "54.6",  
  "BattCurrent": "2.0",  
  "BattStateOfChrg": "100.0",  
  "IsBattTestEnable": "0",  
  "BattTestStartHr": "0",  
  "BattTestStartMin": "0",  
  "BattTestStartDate": "1",  
  "BattTestPeriod": "3",  
  "BattTestStatus": "0",  
  "BattLastTestVoltRes": "0.00",  
  "BattEndOfDisChrgTime": "2",  
  "BattEndOfDisChrgVolt": "47.0"  
 }],  
 "VRLAFloatVolt": "54.0",  
 "VRLAChrgVolt": "54.0",  
 "BattStatus": "6",  
 "BattType": "0",  
 "CommandExtChrgMode": "0",  
 "EnableBatteryIsolation": "0",  
 "FloatToCharge": "0",  
 "ChargeToFloat": "0",  
 "ManualChargeStatus": "0",  
 "StartManualCharge": "0",  
 "ManualChargeVoltage": "0",  
 "SetNominalTemp": "0"  
}','2023-05-25 18:18:24.000' */  

CREATE PROCEDURE [exi_trans].[sp_insert_exi_battery_info]   
(  
@site_code varchar(10),  
@controller_code varchar(15),  
@battery_Json NVARCHAR(MAX),  
@received_on varchar(30)  
)  
AS  
BEGIN  
 -- SET NOCOUNT ON added to prevent extra result sets from  
 -- interfering with SELECT statements.  
 SET NOCOUNT ON;  
  
 DECLARE @MsgId INT, @Msg VARCHAR(250)  
 BEGIN TRANSACTION  
    BEGIN TRY  
  
  Declare @site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime, @logged_on datetime;
  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

  if(Isnull(@utcoffset,'') = '')
    set @utcoffset = '+08:00';

	Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)

  Declare @controller_id int;
  SELECT @controller_id = controller_id from [ems_shared].[mas].[fn_Get_Controller_ID](@site_code,@controller_code);

  Select @utcoffset = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,'+08:00')

  DECLARE @maxVal INT;
  SELECT @maxVal = ISNULL(max([s_no]),1) from [exi_trans].[exi_battery_info]   WITH(NOLOCK);
        
  DBCC CHECKIDENT('[exi_trans].[exi_battery_info]', RESEED, @maxVal)  
  
     INSERT INTO [exi_trans].[exi_battery_info]  
  (  
  [ref_gateway_code],[controller_code],[ref_gateway],[received_on_utc],[ref_controller_id],[site_code],
  [batt_count],[total_batt_current],[batt_temp],[temp_comp_enable],[temp_comp_factor],  
  [vrla_batt_capacity],[vrla_batt_factor_std],[vrla_batt_factor_alt],[batt_temp_high_hys],[batt_temp_high_thd],  
  [temp_comp_high_thd],[temp_comp_low_thd],[chg_temp_abort_enable],[chg_max_temp_abort_thd],[chg_max_temp_abort_hys],  
  [chg_duration_abort_enable],[chg_duration_abort_thd],[chg_abort_reset_time],[equalize_mode_enable],[equalize_volt],  
  [equalize_mode_start_hr],[equalize_mode_duration],[eq_mode_day_interval],[eq_mode_max_temp_thd],[extended_chg_volt],  
  [batt_temp_low_thd],[batt_temp_low_hys],[vrla_float_volt],[vrla_chg_volt],[batt_status],[batt_type],[command_chg_mode],  
  [enable_batt_isolation],[float_to_chg],[chg_to_float],[manual_chg_status],[start_manual_chg],[manual_chg_volt],  
  [set_nominal_temp],[site_id],[received_on])  
  SELECT @gateway_code,@controller_code,@gateway_id,@utcdatetime,@controller_id,@site_code,
  [BattCount],[TotBattCurrent],[BattTemp],[IsTempCompEnable],[TempCompFactor],[VRLABattCapacity],  
         [VRLABCLFactorStd],[VRLABCLFactorAlt],[BattTempHighHys],[BattTempHighThd],[TempCompUThd],[TempCompLThd],  
      [IsConfigChargeTempAbortEnable],[ChargeMaxTempAbortThd],[ChargeMaxTempAbortHys],[IsConfigChargeDurationAbortEnable],  
      [ChargeDurationAbortThd],[ChargeAbortResetTime],[IsConfigEqualizeModeEnable],[EqualizeVolt],[EqualizeModeStartHr],  
      [EqualizeModeDuration],[EqualizeModeDayInterval],[EqualizeModeMaxTempThd],[ExtendedChrgVolt],[BattTempLowThd],  
      [BattTempLowHys],[VRLAFloatVolt],[VRLAChrgVolt],[BattStatus],[BattType],[CommandExtChrgMode],[EnableBatteryIsolation],  
      [FloatToCharge],[ChargeToFloat],[ManualChargeStatus],[StartManualCharge],[ManualChargeVoltage],[SetNominalTemp],@site_id,@received_on  
  FROM OPENJSON(@battery_Json)  
    WITH ([BattCount] varchar(10),[TotBattCurrent] varchar(20),[BattTemp] varchar(20),  
          [IsTempCompEnable] varchar(20),[TempCompFactor] varchar(20), [VRLABattCapacity] varchar(20),  
          [VRLABCLFactorStd] varchar(20),[VRLABCLFactorAlt] varchar(20),  
       [BattTempHighHys] varchar(20),[BattTempHighThd] varchar(20),[TempCompUThd] varchar(20),  
       [TempCompLThd] varchar(20),[IsConfigChargeTempAbortEnable] varchar(20),  
       [ChargeMaxTempAbortThd] varchar(20),[ChargeMaxTempAbortHys] varchar(20),  
       [IsConfigChargeDurationAbortEnable] varchar(20),[ChargeDurationAbortThd] varchar(20),  
       [ChargeAbortResetTime] varchar(20),[IsConfigEqualizeModeEnable] varchar(20),[EqualizeVolt] varchar(20),  
       [EqualizeModeStartHr] varchar(20),[EqualizeModeDuration] varchar(20),[EqualizeModeDayInterval] varchar(20),[EqualizeModeMaxTempThd] varchar(20),  
       [ExtendedChrgVolt] varchar(20),[BattTempLowThd] varchar(20),[BattTempLowHys] varchar(20),[VRLAFloatVolt] varchar(20),[VRLAChrgVolt] varchar(20),  
       [BattStatus] varchar(20),[BattType] varchar(20),[CommandExtChrgMode] varchar(20),[EnableBatteryIsolation] varchar(20),  
       [FloatToCharge] varchar(20),[ChargeToFloat] varchar(20),[ManualChargeStatus] varchar(20),  
       [StartManualCharge] varchar(20),[ManualChargeVoltage] varchar(20),[SetNominalTemp] varchar(20))  
    
  
  DECLARE @battId INT = SCOPE_IDENTITY();  
  
  INSERT INTO [exi_trans].[exi_battery_entry_info]  
  (  
  [ref_batt_sno],[batt_index],[batt_volt],[batt_curr],[batt_soc],[batt_test_enable],  
  [batt_test_start_hr],[batt_test_start_min],[batt_test_start_date],[batt_test_period],[batt_test_status],  
  [batt_test_volt_res],[batt_end_dischg_time],[batt_end_dischg_volt],[site_id],[site_code],[received_on_utc]
  )  
  SELECT @battId,[BattIndex],[BattVoltage],[BattCurrent],[BattStateOfChrg],[IsBattTestEnable],  
         [BattTestStartHr],[BattTestStartMin],[BattTestStartDate],[BattTestPeriod],[BattTestStatus],  
      [BattLastTestVoltRes],[BattEndOfDisChrgTime],[BattEndOfDisChrgVolt],@site_id,@site_code,@utcdatetime
  FROM OPENJSON(@battery_Json,'$.BatteryEntry')  
  WITH (  
   [BattIndex] VARCHAR(10),  
   [BattVoltage] VARCHAR(20),  
   [BattCurrent] VARCHAR(20),  
   [BattStateOfChrg] VARCHAR(20),  
   [IsBattTestEnable] VARCHAR(20),  
   [BattTestStartHr] VARCHAR(10),  
   [BattTestStartMin] VARCHAR(10),  
   [BattTestStartDate] VARCHAR(10),  
   [BattTestPeriod] VARCHAR(10),  
   [BattTestStatus] VARCHAR(10),  
   [BattLastTestVoltRes] VARCHAR(10),  
   [BattEndOfDisChrgTime] VARCHAR(20),  
   [BattEndOfDisChrgVolt] VARCHAR(20)  
  );  
    
  ----UPDATE GATEWAY REF ID  
  --update [exi_trans].[exi_battery_info] set [ref_gateway]= @gateway_id,site_code = @site_code, 
  --site_id = @site_id, received_on_utc = @utcdatetime
  --where [ref_gateway] is null and [ref_gateway_code]= @gateway_code

  ----UPDATE CONTROLLER ID  
  --Update [exi_trans].[exi_battery_info]  set [ref_controller_id] = @controller_id  
  --where [ref_controller_id] is null and [controller_code]= @controller_code  
  
  --SELECT @logged_on = MAX(logged_on) FROM [ems_basic].[exi_trans].[exi_battery_info] WITH(NOLOCK) WHERE site_code = @site_code;

  ----  Update Device Information site_device_id = 3 is Rectifier
  --Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,@controller_code,3,@logged_on


  SET @MsgId = 1  
  SET @Msg = 'Successfully Inserted'  
      COMMIT TRANSACTION  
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
