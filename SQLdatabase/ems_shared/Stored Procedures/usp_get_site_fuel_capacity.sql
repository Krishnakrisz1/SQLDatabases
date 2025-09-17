
-- Exec [mas].[usp_get_site_fuel_capacity] 12,1
CREATE Procedure [mas].[usp_get_site_fuel_capacity]      
(  
    @site_id int = 0,
	@user_id int = 0
)
As      
Begin 
    Declare @ref_gateway int =0, @SlaveId1 nvarchar(max), @SlaveId int, @slave_id int = 20, @last_dg_on datetime,
	@kwh_dgoff float, @last_kwh float, @fuel_dgon int, @last_fuel int;

	DECLARE @FuelResult TABLE (row_no INT, col_name VARCHAR(100), col_display_name VARCHAR(100), col_value VARCHAR(100), col_uom VARCHAR(50), trans_col_name VARCHAR(100), status bit, message varchar(max));

	SELECT top 1 @last_dg_on = logged_on FROM ems_gpio.trans.gpio_data_primary AS gdp WHERE gdp.site_id = @site_id AND gdp.m_r8 = 1 order by logged_on desc;

	Select  @ref_gateway=ref_gateway from [ems_shared].[mas].[site_info] where site_id=@site_id;
		
	SET @SlaveId1 = 
    CASE 
	    when @slave_id = 20 THEN '20,42,21,43'
	END

	SELECT top 1 * INTO #@tblTmpTransdata FROM ems_advance.trans.meter_data_piu WITH (NOLOCK) 
	WHERE ref_gateway = @ref_gateway
  AND (slave_ID IN (SELECT value FROM STRING_SPLIT(@SlaveId1, ','))
        OR modbus_timer IN (SELECT value FROM STRING_SPLIT(@SlaveId1, ',')))
  AND ((@slave_id = 20 AND Eb_Dg_running_status = 2) OR (@slave_id <> 20))
	  ORDER BY logged_on DESC;

	SELECT TOP 1 * INTO #@tblTmpTransdata1 FROM ems_advance.trans.meter_data_piu WITH (NOLOCK)
	WHERE ref_gateway = @ref_gateway
  AND (slave_ID IN (SELECT value FROM STRING_SPLIT(@SlaveId1, ','))
        OR modbus_timer IN (SELECT value FROM STRING_SPLIT(@SlaveId1, ',')))
  AND ((@slave_id = 20 AND Eb_Dg_running_status = 2) OR (@slave_id <> 20))
	ORDER BY ABS(DATEDIFF(SECOND, logged_on, @last_dg_on));

	INSERT INTO @FuelResult Exec [ems_advance].[trans].[usp_select_fuel_sensor_parameterdata] 12,9;

	Select top 1 @fuel_dgon = [m_fuel] from [ems_advance].trans.meter_data_fuel with(nolock) Where site_id = @site_id ORDER BY ABS(DATEDIFF(SECOND, logged_on, @last_dg_on));

	SELECT @last_kwh = m_eb_kwh FROM #@tblTmpTransdata; SELECT @kwh_dgoff = m_eb_kwh FROM #@tblTmpTransdata1; SELECT TOP 1 @last_fuel = TRY_CAST(col_value AS FLOAT) FROM @FuelResult WHERE col_name = 'm_fuel';

	select top 1 ISNULL(msi.fuel_tank_capacity,0) as fuel_tank_capacity, sftm.height as max_height, ISNULL(mdio.m_ip8, '1') as water_contamination, Isnull(@last_kwh,0) as last_kwh, Isnull(@kwh_dgoff,0) as kwh_dgoff, Isnull(@last_fuel,0) as last_fuel, Isnull(@fuel_dgon,0) as fuel_dgon from [mas].[site_info] as msi with(nolock)
	left outer join [mas].[site_fuel_tank_measurement_info] as sftm  with(nolock) on sftm.[ref_site_id] = msi.site_id
	left join  ems_gpio.trans.gpio_data_secondary as mdio with(nolock) on mdio.[site_id] = msi.site_id
	where msi.site_id = @site_id
	order by mdio.received_on desc;

End