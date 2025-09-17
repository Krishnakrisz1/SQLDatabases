--  exec [trans].[site_remote_control_relay_status] 12
CREATE PROCEDURE [trans].[site_remote_control_relay_status]
(
@site_id int
)
AS
BEGIN 
		SELECT * FROM  [trans].[site_remote_control] WITH (NOLOCK)  where site_id = @site_id;
END