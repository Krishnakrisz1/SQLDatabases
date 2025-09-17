
-- exec [mas].[usp_mst_site_IPcam_data] 93
CREATE PROCEDURE [mas].[usp_mst_site_IPcam_data]
(
@site_id int = 0
)
AS
BEGIN
	select * from [mas].[site_IPcameras_info] where ref_site_id = @site_id and is_deleted = 0
END
