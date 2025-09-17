--  exec [trans].[site_relay_status] 10
CREATE PROCEDURE [trans].[site_relay_status]
(
@site_id int
)
AS
BEGIN 
		SELECT * FROM ems_advance.trans.site_element_controller_info  WITH (NOLOCK)  where site_id = @site_id
END