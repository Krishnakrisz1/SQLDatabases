--Exec [mas].[usp_get_device_health_status] 0
CREATE procedure [mas].[usp_get_device_health_status]
(
@active_status int = 0  -- 0 = All, 1 - Active, 2 - InActive
)
As
Begin
SET NOCOUNT ON;
select site_device_health_id,site_health_status_id,site_health_status,site_down_minuts_min,site_down_minuts_max 
from [mas].[site_device_health_status] with (nolock)
WHERE (ISNULL(is_deleted,0) = 0 OR is_deleted = CASE WHEN @active_status = 1 then 0 WHEN @active_status = 2 then 1 END)
END