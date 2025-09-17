

--select * from [mas].[site_device_type]
-- Exec  [mas].[usp_select_Sitealertsdetails] 0,0,0
CREATE  PROCEDURE  [mas].[usp_select_Sitealertsdetails]
(
--declare
-- @site_id  int = 0,
 @filter_id int = 0,
 @severity_id int = 0,
 @component_id int =0
)

AS
BEGIN
   SET NOCOUNT ON;
--declare  @ref_gateway int = 0;
--	Select  @ref_gateway=ref_gateway from [mas].[site_info] where site_id=@site_id;
select

isnull(ai.s_no,0) as sno,
isnull(ai.alert_id,0) as alert_id,
isnull(asi.alert_severity_id,0) as alertseverity_id,
isnull(asi.alert_severity,0) as alertseverity,
isnull(ai.alert_code,0) as alarmcode,
isnull(ai.created_date,0) as createddate,
isnull(ai.alert_desc,0) as alertdesc ,
isnull(ai.from_device,0) as recivedfrom,--1 is device, 0 manul,
isnull(ai.is_active,0) as statusid,
ai.alert_set_val as alert_set_val,
ai.alert_clear_val as alert_clear_val,
isnull(ai.ref_device,0)as device_id,
isnull(ai.battery_type_id,0)as batterytype_id,
isnull(ai.gateway_type_list,'')as gateway_type_list,
--(ai.ref_device),
CASE WHEN isnull(ai.from_device,0)  = 1 THEN 'device'
ELSE 'Manual'
END as alertraisedby,
CASE WHEN ai.is_active  = 1 THEN 'Active'
ELSE 'Inactive'
END as activestate,
 sdt.site_device_name as devicename
	


from [mas].[alert_info] as ai with(nolock)
INNER JOIN [mas].[alert_severity] asi with(nolock)ON asi.alert_severity_id=ai.ref_alert_severity 
LEFT JOIN [mas].[site_device_type]  sdt with(nolock) on sdt.site_device_id = ai.ref_device and sdt.is_deleted = 0
where  ai.is_deleted=0 and (ISNULL(@severity_id,0) = 0 Or ai.ref_alert_severity = @severity_id) 
and (ISNULL(@component_id,0) = 0 Or ai.ref_device = @component_id)and (Isnull(@filter_id,0) = 0 Or            
  ai.is_active = Case when @filter_id = 1 then 1 else 0 end) 
Order by ai.created_date desc

end;

--select * from ems_shared.[mas].[alert_info] alert_id


--select * from [mas].[alert_info] as ai
--INNER JOIN [mas].[alert_severity] asi with(nolock)
--ON asi.alert_severity_id=ai.ref_alert_severity where  ai.is_deleted=0 and (ISNULL(@severity_id,0) = 0 Or ai.ref_alert_severity = @severity_id) 
--and (ISNULL(@component_id,0) = 0 Or ai.ref_device = @component_id)and (Isnull(@filter_id,0) = 0 Or            
--  ai.is_active = Case when @filter_id = 1 then 1 else 0 end) 
--Order by ai.alert_id 

--select * from mas.site_info


 
