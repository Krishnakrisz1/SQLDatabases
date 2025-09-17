-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
/* EXEC [trans].[sp_insert_battry_bank_data] 'EMS000012','CTR-000001','battery_1',N'{
	"Cell1_V": 0.00,
	"Cell2_V": 0.00,
	"Cell3_V": 0.00,
	"Cell4_V": 0.00,
	"Cell5_V": 0.00,
	"Cell6_V": 0.00,
	"Cell7_V": 0.00,
	"Cell8_V": 0.00,
	"Cell9_V": 0.00,
	"Cell10_V": 0.00,
	"Cell11_V": 0.00,
	"Cell12_V": 0.00,
	"Cell13_V": 0.00,
	"Cell14_V": 0.00,
	"Cell15_V": 0.00,
	"Cell16_V": 0.00,
	"Cell_Temp1": 0.00,
	"Cell_Temp2": 0.00,
	"Cell_Temp3": 0.00,
	"Cell_Temp4": 0.00,
	"Tot_Bat_Pressure": 0.00,
	"ccurrent": 0.00,
	"Nominal_Capacity": 0.00,
	"Act_Tot_Bat_Capacity": 0.00,
	"Soc": 0.00,
	"Soh": 0.00,
	"Cell_Max_V": 0.00,
	"Cell_Min_V": 0.00,
	"Cell_Max_Temp": 0.00,
	"Cell_Min_Temp": 0.00,
	"Bat_Cycles": 0.00,
	"Ambient_Temp": 0.00,
	"Pcb_Temp": 0.00,
	"Bat_Status": 0.00,
	"Alarm_Status": 0.00,
	"Protection_Status": 0.00,
	"Fault_Status": 0.00,
	"Cell_Bal_State": 0.00,
	"Cum_Chrg_Capacity_High": 0.00,
	"Cum_Chrg_Capacity_Low": 0.00,
	"Cum_Dchrg_Capacity_High": 0.00,
	"Cum_Dchrg_Capacity_Low": 0.00,
	"Remain_Capacity": 0.00,
	"Component_Status": 0.00
}','2023-08-31 05:56:13.000' */

--select * from [trans].[meter_data_battery_bank]

--select * from [trans].[meter_data_battery_bank_bkp]
--select * from [ems_shared].[exi_mas].[site_controller_info]
--select * from [ems_shared].[mas].[site_info]

---  DELETE FROM  [trans].[meter_data_battery_bank] WHERE site_code='BT-000001' ;
CREATE PROCEDURE [trans].[sp_insert_battry_bank_data] 
(
@site_code varchar(10),
@controller_code varchar(10),
@key varchar(10),
@data_json NVARCHAR(MAX),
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
	if ISJSON(@data_json) = 1
				begin
		Declare @ref_columns varchar(30),@site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00',
		@utcdatetime datetime,@logged_on datetime, @maxVal INT;
	  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);
	  SELECT @ref_columns=CAST(@gateway_id AS NVARCHAR)+REPLACE(REPLACE(REPLACE(REPLACE(@received_on, '-', ''),' ',''),':',''),'.','');
	  print @site_id;
	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)

	  --Declare @controller_id int
	  --SELECT @controller_id = controller_id from [ems_shared].[mas].[fn_Get_Controller_ID](@site_code,@controller_code);
	  
		if exists (select 'X' from [trans].[meter_data_battery_bank] where site_id = @site_id)

		  Begin

				--update [trans].[meter_data_battery_bank] set
				--[ref_columns]=@ref_columns,
				--[ref_gateway_code]=@gateway_code, 
				--[site_code]=@site_code,
				--[controller_code]=@controller_code 
				--where @site_code=[site_code]

				update [trans].[meter_data_battery_bank] set
				[ref_columns]=@ref_columns, 
				[received_on_utc] = @utcdatetime				
				where [site_code] = @site_code
		    
			  IF(@key='battery_1')
			 BEGIN

				INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_1, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_1 IS NOT NULL ;

				update [trans].[meter_data_battery_bank] set battery_1 = (@data_json),[received_on]=@received_on where [site_code] = @site_code
			 END
			  IF @key='battery_2'  
			   BEGIN
			   INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_2, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_2 IS NOT NULL ;

				update [trans].[meter_data_battery_bank] set battery_2= (@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_3'
			   BEGIN
			   INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_3, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_3 IS NOT NULL ;

				update [trans].[meter_data_battery_bank] set battery_3=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_4'  
			   BEGIN
			   INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_4, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_4 IS NOT NULL ;

				update [trans].[meter_data_battery_bank] set battery_4=(@data_json),[received_on]=@received_on where[site_code] = @site_code
				End
			  IF @key='battery_5' 
			   BEGIN
			   INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_5, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_5 IS NOT NULL ;

				update [trans].[meter_data_battery_bank] set battery_5=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_6'
			   BEGIN
			   INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_6, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_6 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_6=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_7'  
			   BEGIN
			   INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_7, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_7 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_7=(@data_json),[received_on]=@received_on  where [site_code] = @site_code
				End
			  IF @key='battery_8' 
			   BEGIN
			   INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_8, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_8 IS NOT NULL ;
			    update [trans].[meter_data_battery_bank] set battery_8=(@data_json),[received_on]=@received_on where[site_code] = @site_code
				End
			  IF @key='battery_9' 
			  BEGIN
			  INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_9, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_9 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_9=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_10'  
			  BEGIN
			  INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_10, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_10 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_10=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_11'
			  BEGIN
			  INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_11, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_11 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_11=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_12' 
			  BEGIN
			  INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_12, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_12 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_12=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_13'
			 BEGIN
			 INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_13, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_13 IS NOT NULL ;

				update [trans].[meter_data_battery_bank] set battery_13=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_14'  
			 BEGIN
			 INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_14, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_14 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_14=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_15' 
			 BEGIN
			 INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_15, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_15 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_15=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_16'  
			 BEGIN
			 INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_16, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_16 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_16=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_17' 
			 BEGIN
			 INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_17, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_17 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_17=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_18' 
			 BEGIN
			 INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_18, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_18 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_18=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_19'  
			 BEGIN
			 INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_19, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_19 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_19=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_20'  
			 BEGIN
			 INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_20, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_20 IS NOT NULL ;

				update [trans].[meter_data_battery_bank] set battery_20=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_21'
			 BEGIN

			 INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_21, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_21 IS NOT NULL ;

				update [trans].[meter_data_battery_bank] set battery_21=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_22'  
			 BEGIN

			    INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_22, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_22 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_22=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_23' 
			  BEGIN

			  INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_23, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_23 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_23=(@data_json),[received_on]=@received_on where [site_code] = @site_code

				End
			  IF @key='battery_24' 
			   BEGIN

			   INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_24, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_24 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_24=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_25' 
			   BEGIN

			   INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_25, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_25 IS NOT NULL ;
				update [trans].[meter_data_battery_bank] set battery_25=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_26' 
			   BEGIN
			   INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_26, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_26 IS NOT NULL ;

				update [trans].[meter_data_battery_bank] set battery_26=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_27' 
			   BEGIN
			   INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_27, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_27 IS NOT NULL ;

				update [trans].[meter_data_battery_bank] set battery_27=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_28' 
			   BEGIN
			   INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_28, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_28 IS NOT NULL ;

				update [trans].[meter_data_battery_bank] set battery_28=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_29'
			   BEGIN
			   INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_29, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_29 IS NOT NULL ;

				update [trans].[meter_data_battery_bank] set battery_29=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_30'
			   BEGIN
			   INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_30, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_30 IS NOT NULL ;

			    update [trans].[meter_data_battery_bank] set battery_30=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_31'  
			  BEGIN
			     INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_31, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_31 IS NOT NULL ;

				update [trans].[meter_data_battery_bank] set battery_31=(@data_json),[received_on]=@received_on where [site_code] = @site_code
				End
			  IF @key='battery_32' 
			  BEGIN
			  INSERT INTO [trans].[meter_data_battery_bank_bkp] (site_id,site_code,[key_name],value_data,received_on)			
				SELECT site_id,site_code,@key,battery_32, received_on FROM [trans].[meter_data_battery_bank]
				WHERE site_id=@site_id and battery_32 IS NOT NULL ;

				update [trans].[meter_data_battery_bank] set battery_32=(@data_json),[received_on]=@received_on where [site_code] = @site_code
             
			  End
	   End
		Else


			Begin
			SELECT @maxVal = ISNULL(max([s_no]),1) from [trans].[meter_data_battery_bank]
			DBCC CHECKIDENT('[trans].[meter_data_battery_bank]', RESEED, @maxVal);    
		    INSERT INTO [trans].[meter_data_battery_bank]
		(
			[ref_columns],[ref_gateway_code], [site_code], [controller_code],
			[received_on],[ref_gateway],[site_id],[received_on_utc])
		SELECT @ref_columns,@gateway_code,@site_code,@controller_code,@received_on,@gateway_id,@site_id,@utcdatetime;
			 IF @key='battery_1'
			   BEGIN
				update [trans].[meter_data_battery_bank] set battery_1 = (@data_json)  where [site_code] = @site_code
			  End
			  IF @key='battery_3'
			   BEGIN
				update [trans].[meter_data_battery_bank] set battery_3=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_4'  
			   BEGIN
				update [trans].[meter_data_battery_bank] set battery_4=(@data_json) where[site_code] = @site_code
				End
			  IF @key='battery_5' 
			   BEGIN
				update [trans].[meter_data_battery_bank] set battery_5=(@data_json)where [site_code] = @site_code
				End
			  IF @key='battery_6'
			   BEGIN
				update [trans].[meter_data_battery_bank] set battery_6=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_7'  
			   BEGIN
				update [trans].[meter_data_battery_bank] set battery_7=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_8' 
			   BEGIN
			    update [trans].[meter_data_battery_bank] set battery_8=(@data_json) where[site_code] = @site_code
				End
			  IF @key='battery_9' 
			  BEGIN
				update [trans].[meter_data_battery_bank] set battery_9=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_10'  
			  BEGIN
				update [trans].[meter_data_battery_bank] set battery_10=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_11'
			  BEGIN
				update [trans].[meter_data_battery_bank] set battery_11=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_12' 
			  BEGIN
				update [trans].[meter_data_battery_bank] set battery_12=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_13'
			 BEGIN
				update [trans].[meter_data_battery_bank] set battery_13=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_14'  
			 BEGIN
				update [trans].[meter_data_battery_bank] set battery_14=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_15' 
			 BEGIN
				update [trans].[meter_data_battery_bank] set battery_15=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_16'  
			 BEGIN
				update [trans].[meter_data_battery_bank] set battery_16=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_17' 
			 BEGIN
				update [trans].[meter_data_battery_bank] set battery_17=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_18' 
			 BEGIN
				update [trans].[meter_data_battery_bank] set battery_18=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_19'  
			 BEGIN
				update [trans].[meter_data_battery_bank] set battery_19=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_20'  
			 BEGIN
				update [trans].[meter_data_battery_bank] set battery_20=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_21'
			 BEGIN
				update [trans].[meter_data_battery_bank] set battery_21=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_22'  
			 BEGIN
				update [trans].[meter_data_battery_bank] set battery_22=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_23' 
			  BEGIN
				update [trans].[meter_data_battery_bank] set battery_23=(@data_json) where [site_code] = @site_code

				End
			  IF @key='battery_24' 
			   BEGIN
				update [trans].[meter_data_battery_bank] set battery_24=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_25' 
			   BEGIN
				update [trans].[meter_data_battery_bank] set battery_25=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_26' 
			   BEGIN
				update [trans].[meter_data_battery_bank] set battery_26=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_27' 
			   BEGIN
				update [trans].[meter_data_battery_bank] set battery_27=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_28' 
			   BEGIN
				update [trans].[meter_data_battery_bank] set battery_28=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_29'
			   BEGIN
				update [trans].[meter_data_battery_bank] set battery_29=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_30'
			   BEGIN
			    update [trans].[meter_data_battery_bank] set battery_30=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_31'  
			  BEGIN
				update [trans].[meter_data_battery_bank] set battery_31=(@data_json) where [site_code] = @site_code
				End
			  IF @key='battery_32' 
			  BEGIN
				update [trans].[meter_data_battery_bank] set battery_32=(@data_json) where [site_code] = @site_code
             
			  End

			End        
         
		
		----UPDATE GATEWAY REF ID  
		--  update [trans].[meter_data_battery_bank] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		--  site_id = @site_id, received_on_utc = @utcdatetime
		--  where ref_columns = @ref_columns and [ref_gateway_code]= @gateway_code

		--  --UPDATE CONTROLLER ID  
		--  --Update [trans].[meter_data_battery_bank]  set [ref_controller_id] = @controller_id  
		--  --where [ref_controller_id] is null and [controller_code]= @controller_code  

		--  	SELECT @logged_on = MAX(logged_on) FROM [ems_advance].[trans].[meter_data_battery_bank_bkp] WITH(NOLOCK) WHERE site_code = @site_code;

  
		--  --  Update Device Information site_device_id = 10 is bb
		--  Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,@controller_code,10,@logged_on



		SET @MsgId = 1
		SET @Msg = 'Successfully Inserted'
		end
		else 
		begin
		SET @MsgId = 2
		SET @Msg = 'Invalid JSON Received'
		end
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
