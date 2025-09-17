
create PROCEDURE [mas].[usp_get_test]
(
    @region_id INT = 0,
    @zone_id INT = 0,
    @cluster_id INT = 0,
    @user_id INT = 0,
    @is_activestatus INT = 0,  -- 0 = All, 1 = Active, 2 = Inactive
    @searchtext VARCHAR(256) = '',
    @pagenumber INT = 1,
    @viewrecords INT = 10
)
AS
BEGIN
    SET NOCOUNT ON;

    IF (@pagenumber > 0)
        SET @pagenumber = @pagenumber - 1;

    DECLARE @role_id NVARCHAR(100);

    SELECT @role_id = role_id
    FROM mas.user_role
    WHERE role_id = (
        SELECT ref_role_id FROM mas.user_info WHERE s_no = @user_id
    );

    ;WITH FilteredSites AS (
        SELECT
            ROW_NUMBER() OVER (ORDER BY msi.created_date DESC) AS row_no,
            msi.s_no, msi.site_id, msi.site_short_name, msi.site_name,
            msi.ref_gateway_type, msi.ref_site_type, msi.ref_site_mode,
            msi.ref_region, msi.ref_zone, msi.ref_cluster, msi.site_incharge,
            msi.site_lat, msi.site_long, msi.site_address,
            ISNULL(msi.site_location, '') AS site_location,
            msi.is_deleted, msi.country_time_zone_id, msi.ref_company_id,
            msi.fuel_tank_capacity, ISNULL(msi.dsl_cons_per_hr, 0) AS diesel_consumption,
            msi.load_share, msi.heat_exchanger_count, msi.li_ion,
            msi.genset_battery_type_id,
            ri.region_code, ri.region_name,
            zi.zone_code, zi.zone_name,
            ci.cluster_code, ci.cluster_name,
            coi.company_name,
            CONCAT(ui.user_first_name, ' ', ui.user_last_name) AS user_name,
            CASE WHEN ISNULL(msi.is_deleted, 0) = 0 THEN 'Active' ELSE 'Inactive' END AS site_status,
            sftt.length, sftt.width, sftt.height, sftt.ref_fuel_tank_type,
            msi.updated_date AS modify_on,
            '' AS modify_by
        FROM mas.site_info msi WITH (NOLOCK)
        LEFT JOIN mas.region_info ri WITH (NOLOCK) ON ri.region_id = msi.ref_region
        LEFT JOIN mas.zone_info zi WITH (NOLOCK) ON zi.zone_id = msi.ref_zone
        LEFT JOIN mas.cluster_info ci WITH (NOLOCK) ON ci.cluster_id = msi.ref_cluster
        LEFT JOIN mas.company_info coi WITH (NOLOCK) ON coi.company_id = msi.ref_company_id
        LEFT JOIN mas.user_info ui WITH (NOLOCK) ON ui.s_no = msi.site_incharge
        LEFT JOIN mas.site_fuel_tank_measurement_info sftt WITH (NOLOCK) ON sftt.ref_site_id = msi.site_id
        LEFT JOIN mas.site_fuel_tank_type sf WITH (NOLOCK) ON sf.site_fuel_tank_type_id = sftt.ref_fuel_tank_type
        LEFT JOIN mas.group_site_map_info mui WITH (NOLOCK) ON mui.ref_site = msi.site_id AND mui.ref_user = @user_id

        WHERE
            (@is_activestatus = 0 OR msi.is_deleted = CASE WHEN @is_activestatus = 1 THEN 0 ELSE 1 END)
            AND (@region_id = 0 OR msi.ref_region = @region_id)
            AND (@zone_id = 0 OR msi.ref_zone = @zone_id)
            AND (@cluster_id = 0 OR msi.ref_cluster = @cluster_id)
            AND (
                @role_id = 1 OR mui.ref_user = @user_id
            )
    ),
    CountedSites AS (
        SELECT *,
            (SELECT COUNT(*) FROM FilteredSites) AS totalcount,
            (SELECT MIN(row_no) FROM FilteredSites) AS minvalue,
            (SELECT MAX(row_no) FROM FilteredSites) AS maxvalue
        FROM FilteredSites
    )
    SELECT *
    FROM CountedSites
    ORDER BY row_no
    OFFSET @pagenumber * @viewrecords ROWS
    FETCH NEXT @viewrecords ROWS ONLY;
END
