

-- Exec [trans].[usp_select_heat_exchanger_data] 53,2
CREATE PROCEDURE [trans].[usp_select_heat_exchanger_data]
(
--declare
  @site_id  int = 0,
  @hex_count int = 0
)
As
BEGIN
				Declare @ref_gateway int = 0, @SlaveId1 INT, @SlaveId2 INT;
				Select  @ref_gateway=ref_gateway from [ems_shared].[mas].[site_info] where site_id=@site_id;

				IF @hex_count = 1  
				BEGIN  
					SET @SlaveId1 = 52;  
					SET @SlaveId2 = 53;  
				END				
				ELSE IF @hex_count = 2 
				BEGIN  
					SET @SlaveId1 = 54;  
					SET @SlaveId2 = 55;  
				END; 

				Declare @tbl1 varchar(255), @tbl2 varchar(255);

				DROP TABLE IF EXISTS #tbl1;
				DROP TABLE IF EXISTS #tbl2;

				SELECT top 1  m_int_fan1_spd, m_ext_fan1_spd, m_rtn_air_temp, m_dc_pow_volt, m_dc_pow_curr, m_pow_watts, runtime, slave_id, max_temp_sett, int_max_spd, int_min_spd, ext_max_spd, ext_min_spd,received_on into #tbl1 FROM ems_advance.trans.meter_data_heat_ex 
				WHERE ref_gateway = @ref_gateway and slave_id = @SlaveId1 ORDER BY received_on DESC

				SELECT top 1  m_int_fan1_spd, m_ext_fan1_spd, m_rtn_air_temp, m_dc_pow_volt, m_dc_pow_curr, m_pow_watts, runtime, slave_id, max_temp_sett, int_max_spd, int_min_spd, ext_max_spd, ext_min_spd,received_on into #tbl2 FROM ems_advance.trans.meter_data_heat_ex 
				WHERE ref_gateway = @ref_gateway and slave_id = @SlaveId2 ORDER BY received_on DESC


				SELECT 
					t1.m_int_fan1_spd AS Internal_Fan_Speed_value_1,
					t2.m_int_fan1_spd AS Internal_Fan_Speed_value_2,
					t1.m_ext_fan1_spd AS External_Fan_Speed_value_1,
					t2.m_ext_fan1_spd AS External_Fan_Speed_value_2,
					t1.m_rtn_air_temp AS Return_Air_Temperature_value_1,
					t2.m_rtn_air_temp AS Return_Air_Temperature_value_2,
					t1.m_dc_pow_volt AS DC_power_voltage,
					--t2.m_dc_pow_volt AS DC_power_voltage_2,
					t1.m_dc_pow_curr AS DC_power_Current,
					--t2.m_dc_pow_curr AS DC_power_Current_2,
					t1.m_pow_watts AS Power,
				   -- t2.m_pow_watts AS Power_2,
					t1.runtime AS Run_Time,
				   -- t2.runtime AS Run_Time_2,
					t1.slave_id AS Slave_id_1,
					t2.slave_id AS Slave_id_2,
					t1.max_temp_sett AS Max_Temperature_Setting_1,
					t2.max_temp_sett AS Max_Temperature_Setting_2,
					t1.int_max_spd AS Internal_Fan_Max_Speed_1,
					t2.int_max_spd AS Internal_Fan_Max_Speed_2,
					t1.int_min_spd AS Internal_Fan_Min_Speed_1,
					t2.int_min_spd AS Internal_Fan_Min_Speed_2,
					t1.ext_max_spd AS External_Fan_Max_Speed_1,
					t2.ext_max_spd AS External_Fan_Max_Speed_2,
					t1.ext_min_spd AS External_Fan_Min_Speed_1,
					t2.ext_min_spd AS External_Fan_Min_Speed_2,
					CASE 
						WHEN t1.received_on >= t2.received_on THEN t1.received_on 
						ELSE t2.received_on 
					END AS Received_on
				FROM #tbl1 t1
				CROSS JOIN #tbl2 t2;

END