

 -- exec [mas].[usp_mst_site_get_IPcam_gridOrder] 96,1

create PROCEDURE [mas].[usp_mst_site_get_IPcam_gridOrder]
(
    @site_id int = 0,
    @user_id int = 0
)
AS
BEGIN
	
	select [ref_camera],[camera_order] from [mas].[site_IPcameras_gridOrder]
	where ref_user = @user_id and ref_site = @site_id

END
