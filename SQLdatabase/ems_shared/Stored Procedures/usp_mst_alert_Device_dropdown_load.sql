
--  exec  [mas].[usp_mst_alert_Device_dropdown_load] 638
CREATE Procedure [mas].[usp_mst_alert_Device_dropdown_load]
( 
--declare
  @alert_id int =0
)    
    
As
Begin 

 select ai.alert_id,ai.ref_device as alert_device_id,ai.cabin_type,
 CASE WHEN ai.cabin_type = 'Cabin A' THEN 1
	  WHEN ai.cabin_type = 'Cabin B' THEN 2
	  ELSE ''
END as cabin_type_id
 from [mas].[alert_info]  ai where ai.alert_id=@alert_id

		
END
