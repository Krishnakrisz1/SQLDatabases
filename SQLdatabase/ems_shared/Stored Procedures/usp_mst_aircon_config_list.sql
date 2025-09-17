-- exec [mas].[usp_mst_aircon_config_list] 12
CREATE PROCEDURE [mas].[usp_mst_aircon_config_list]
(
@site_id int = 0
)
AS
BEGIN
	select 
	ref_site_id,
	site_name,
	ref_aircon_id,
	aircon_condition,

	ISNULL(aircon_duration, 0) as aircon_duration,
	ISNULL(ref_site_elmt_ctrlr_type_id, 0) as ref_site_elmt_ctrlr_type_id,
	ISNULL(elmnt_ctrl_type, 0 ) as elmnt_ctrl_type
	from [ems_gpio].[mas].[site_aircon_info]  with(nolock) where ref_site_id = @site_id  order by ref_site_elmt_ctrlr_type_id ;

	 select 
     site_id,
	 cabin_id,
	 max_temp,
	 min_temp,
	 ISNULL(aircon_count, 0) AS aircon_count,
	  CAST(cyclic_optional AS VARCHAR(10)) AS cyclic_optional
	from [ems_gpio].[mas].[site_cabin_info] with(nolock) where site_id = @site_id  order by cabin_id ;
END