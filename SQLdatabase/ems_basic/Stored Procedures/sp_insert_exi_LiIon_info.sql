-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
/* EXEC [exi_trans].[sp_insert_exi_LiIon_info] 'IN-1019558','CTR-000002',N'{
	"InstalledModule": "2",
	"ActiveModule": "0",
	"ModuleCapacity": "75",
	"BattBankCapacity": "0",
	"BattBankRemainAH": "0",
	"BattBankBusVolt": "0.0",
	"ModuleChrgCurrLimit": "0.0",
	"ModuleMaxCurr": "0.0",
	"BattBankAmbientTemp": "0.0",
	"BattBankFloatVolt": "",
	"BattBankChrgVolt": "54.0",
	"ManufacturerName": "",
	"ManufacturerSerialNo": "",
	"LiIonEntry": [{
			"ModuleIndex": "1",
			"ModuleStatus": "0",
			"ModuleVolt": "0.0",
			"ModuleCurrent": "0.0",
			"ModuleTemp": "0.0",
			"ModuleStateOfCharge": "0.0",
			"ModuleStateOfHealth": "0.0"
		},
		{
			"ModuleIndex": "2",
			"ModuleStatus": "0",
			"ModuleVolt": "0.0",
			"ModuleCurrent": "0.0",
			"ModuleTemp": "0.0",
			"ModuleStateOfCharge": "0.0",
			"ModuleStateOfHealth": "0.0"
		}
	],
	"ManufacturerPartNo": "",
	"DisChrgCurrLimit": "",
	"ChrgCurrSmps": "",
	"FloatToCharge": "",
	"ChargeToFloat": ""
}','2022-06-15 19:36:24.000' */
CREATE PROCEDURE [exi_trans].[sp_insert_exi_LiIon_info] 
(
@site_code varchar(10),
@controller_code varchar(15),
@liIon_Json NVARCHAR(MAX),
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
	  
	    DECLARE @maxVal INT;
		SELECT @maxVal = ISNULL(max([s_no]),1) from [exi_trans].[exi_li_ion_info] WITH(NOLOCK);
				  
		DBCC CHECKIDENT('[exi_trans].[exi_li_ion_info]', RESEED, @maxVal)

	    INSERT INTO [exi_trans].[exi_li_ion_info]
		(
		[ref_gateway_code],[controller_code],[ref_gateway],[received_on_utc],[ref_controller_id],[site_id],[site_code],
		[installed_module],[active_module],[module_capacity],[batt_bank_capacity],[batt_bank_remain_ah],
		[batt_bank_bus_volt],[module_chg_curr_limit],[module_max_curr],[batt_bank_ambient_temp],[batt_bank_float_volt],[batt_bank_chg_volt],
		[manufac_name],[manufac_serial_no],[manufac_part_no],[dischg_curr_limit],[chg_curr_smps],[float_to_chg],[chg_to_float],[received_on]
		)
		SELECT @gateway_code, @controller_code, @gateway_id,@utcdatetime,@controller_id,@site_id,@site_code,
		[InstalledModule],[ActiveModule],[ModuleCapacity],[BattBankCapacity],[BattBankRemainAH],
		       [BattBankBusVolt],[ModuleChrgCurrLimit],[ModuleMaxCurr],[BattBankAmbientTemp],[BattBankFloatVolt],[BattBankChrgVolt],
			   [ManufacturerName],[ManufacturerSerialNo],[ManufacturerPartNo],[DisChrgCurrLimit],[ChrgCurrSmps],[FloatToCharge],[ChargeToFloat],@received_on
		FROM OPENJSON(@liIon_Json)
			 WITH ([InstalledModule] varchar(20),[ActiveModule] varchar(20),[ModuleCapacity] varchar(20),
			       [BattBankCapacity] varchar(20),[BattBankRemainAH] varchar(20), [BattBankBusVolt] varchar(20),
			       [ModuleChrgCurrLimit] varchar(20),[ModuleMaxCurr] varchar(20),
				   [BattBankAmbientTemp] varchar(20),[BattBankFloatVolt] varchar(20),[BattBankChrgVolt] varchar(20),
				   [ManufacturerName] varchar(20),[ManufacturerSerialNo] varchar(20),
				   [ManufacturerPartNo] varchar(20),[DisChrgCurrLimit] varchar(20),
				   [ChrgCurrSmps] varchar(20),[FloatToCharge] varchar(20),[ChargeToFloat] varchar(20))
		

		DECLARE @liId INT = SCOPE_IDENTITY();

		INSERT INTO [exi_trans].[exi_li_ion_entry_info]
		(
		[ref_li_ion],[li_index],[li_status],[li_volt],[li_curr],[li_temp],[li_module_soc],[li_module_soh],[received_on],[received_on_utc],[controller_id],[site_id],[site_code],[controller_code]
		)
		SELECT @liId,[ModuleIndex],[ModuleStatus],[ModuleVolt],[ModuleCurrent],[ModuleTemp],
		       [ModuleStateOfCharge],[ModuleStateOfHealth],@received_on,@utcdatetime,@controller_id,@site_id,@site_code,@controller_code
		FROM OPENJSON(@liIon_Json,'$.LiIonEntry')
		WITH (
			[ModuleIndex] VARCHAR(10),
			[ModuleStatus] VARCHAR(10),
			[ModuleVolt] VARCHAR(20),
			[ModuleCurrent] VARCHAR(20),
			[ModuleTemp] VARCHAR(20),
			[ModuleStateOfCharge] VARCHAR(20),
			[ModuleStateOfHealth] VARCHAR(20)
		);
		
		 ----UPDATE GATEWAY REF ID  
		 -- update [exi_trans].[exi_li_ion_info] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		 -- site_id = @site_id, received_on_utc = @utcdatetime
		 -- where [ref_gateway] is null and [ref_gateway_code]= @gateway_code

		 -- --UPDATE CONTROLLER ID  
		 -- Update [exi_trans].[exi_li_ion_info]  set [ref_controller_id] = @controller_id  
		 -- where [ref_controller_id] is null and [controller_code]= @controller_code  
  
  	--SELECT @logged_on = MAX(logged_on) FROM [ems_basic].[exi_trans].[exi_li_ion_info] WITH(NOLOCK) WHERE site_code = @site_code;
	  
		 -- --  Update Device Information site_device_id = 3 is Rectifier
		 -- Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,@controller_code,3,@logged_on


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
