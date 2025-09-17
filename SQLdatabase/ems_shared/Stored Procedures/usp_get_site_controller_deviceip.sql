-- Exec [mas].[usp_get_site_controller_deviceip] 1
CREATE procedure [mas].[usp_get_site_controller_deviceip]
(
@site_id int = 0
)
AS
BEGIN
select sdm.cabina_controller_ip as controller_ip 
from mas.security_device_mapping as sdm with(nolock)
where sdm.site_id = @site_id and sdm.is_deleted = 0
END