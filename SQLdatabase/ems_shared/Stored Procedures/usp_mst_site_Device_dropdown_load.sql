
-- exec  [mas].[usp_mst_site_Device_dropdown_load] 116,2
CREATE Procedure [mas].[usp_mst_site_Device_dropdown_load]
( 
--declare
  @site_id int =0,
  @mode_id int = 0
)    
    
As
Begin 

IF @mode_id = 1
BEGIN
	select sdm.site_id,sdm.site_device_id 
	from [mas].[site_device_mapping] sdm where sdm.is_available=1 and sdm.site_id=@site_id
END

IF @mode_id = 2
BEGIN
	select sdm.site_id,sdm.site_controller_id 
	from [mas].[site_controller_mapping] sdm where sdm.is_available=1 and sdm.site_id=@site_id
END


IF @mode_id = 3
BEGIN
	select sdm.site_id,sdm.site_cabin_id 
	from [mas].[site_cabin_mapping] sdm where sdm.is_available=1 and sdm.site_id=@site_id
END

		--IF(@site_id!=0)
		--Begin

		--   [mas].[site_info] si
		--   INNER join [mas].[site_device_mapping] sdm on sdm.site_id = si.site_id 
		--   INNER join [mas].[site_device_type] dty on sdm.site_device_id = dty.site_device_id 
		--END
		--IF(@site_id = 0)
		--Begin
		-- select @site_id as site_id ,site_device_id,site_device_name from [mas].[site_device_type] as sdt with(nolock)  
		--END
  END
  ---select * from [mas].[site_device_mapping] 
