-- Exec [mas].[usp_site_device_mapping_cred_opt] 'IN-1019528','CTR-000001',2,'2023-06-05 12:07:14.620'
CREATE Procedure [mas].[usp_site_device_mapping_cred_opt]
(
  @site_code varchar(10),
  @controller_code varchar(15),
  @site_device_id int,
  @received_on datetime
)
As
Begin

-- Standard Site_Device_Id for Site Last Time Update 
Declare @std_site_device_id int = 6, @utcoffset varchar(18);

  BEGIN TRY
    BEGIN TRANSACTION;

Select top 1 @utcoffset = Isnull(country_utc_offset,'+08:00') from [mas].[site_info] with(nolock) where site_short_name = @site_code;

if(ISNULL(@utcoffset,'') = '')
  set @utcoffset = '+08:00';
    
	DECLARE @MsgId INT, @Msg VARCHAR(250)
	
	If Not Exists(Select * from [mas].[site_device_mapping] with(nolock)  where LOWER(site_code) = LOWER(@site_code))
	Begin 
		Insert Into [mas].[site_device_mapping](site_device_id,site_code,is_available,is_deleted)		
		Select site_device_id,@site_code, 1,0  from [mas].[site_device_type] 
		
	End

	---============= Site Code based Site_Id Update Start ========================

		Update msdm Set msdm.site_id = msi.site_id
		from [mas].[site_device_mapping] as msdm with(nolock)
		Join [mas].[site_info] as msi with(nolock)  on msdm.site_code = msi.site_short_name

	---============= Site Code based Site_Id Update End ========================

    	
	---============= Site Device Id Based Update Data Received Time ========================

	Update msdm Set msdm.received_on = @received_on, 
	--msdm.received_on_utc =  DATEADD(second, DATEDIFF(second, @received_on, GETUTCDATE()), @received_on),
	msdm.received_on_utc = [mas].[fn_StdToUtcDatetime](@received_on,@utcoffset),
	msdm.controller_code = trim(@controller_code)
		from [mas].[site_device_mapping] as msdm with(nolock)		
		Where msdm.site_device_id = @site_device_id
		and msdm.site_code = @site_code		
		--and (Isnull(@controller_code,'') = '' Or msdm.controller_code = @controller_code)  -- if pass value but not found in table not update here.

	---============= Site Device Id Based Update Data Received Time ========================

	---============= Update Controller Code based Controller Id Update Start ========================

		Update msdm Set msdm.controller_id = msci.controller_id
		from [mas].[site_device_mapping] as msdm with(nolock)
		Join [exi_mas].[site_controller_info] as msci with(nolock)  on msdm.controller_code = msci.controller_code

	---============= Update Controller Code based Controller Id Update End ========================

	---============= Update Last Data Received Time From Site ========================

	Update msdm Set msdm.received_on = @received_on, msdm.site_power_device_id = @site_device_id,
	--msdm.received_on_utc =  DATEADD(second, DATEDIFF(second, @received_on, GETUTCDATE()), @received_on)
	msdm.received_on_utc = [mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)
		from [mas].[site_device_mapping] as msdm with(nolock)		
		Where msdm.site_device_id = @std_site_device_id
		and msdm.site_code = @site_code		

	---============= Update Last Data Received Time From Site ========================


		SET @MsgId = 1
		SET @Msg = 'Successfully Inserted'	

    COMMIT TRANSACTION;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0
      ROLLBACK TRANSACTION;

    SET @MsgId = ERROR_NUMBER();
    SET @Msg = ERROR_MESSAGE();

    SELECT @MsgId AS [MsgId], @Msg AS [Msg];
    RETURN;
  END CATCH;

  SELECT @MsgId AS [MsgId], @Msg AS [Msg];
END
