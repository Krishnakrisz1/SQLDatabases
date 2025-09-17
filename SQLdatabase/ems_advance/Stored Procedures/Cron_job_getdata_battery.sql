

-- EXEC [ems_advance].[trans].[Cron_job_getdata_battery]

CREATE PROCEDURE [trans].[Cron_job_getdata_battery]
AS
DECLARE @btmaxcurr int,
@bthighv int,
@btlowv int,
@btlowsoh int,
@btlowsoc int,
@bthightemp int,
@btlowtemp int,
@btovdch int,
@btovch int;
begin
----- get min val and max val from alert master -----
SELECT  @btmaxcurr=alert_max_val -- max current
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 293;

SELECT  @bthighv=alert_max_val -- high volt
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 294;

SELECT  @btlowv=alert_min_val -- low volt
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 295;

SELECT  @btlowsoc=alert_min_val -- low soc
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 296;

SELECT  @btlowsoh=alert_min_val -- low soh
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 297;

SELECT  @bthightemp=alert_max_val -- high temp (PCB)
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 298;

SELECT  @btlowtemp=alert_min_val -- low temp (PCB)
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 299;

SELECT  @btovdch=alert_min_val -- over discharge
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 300;

SELECT  @btovch=alert_max_val -- over charge
FROM [ems_shared].[mas].[alert_info]
WHERE alert_id = 301;
----- st of bt current -----
WITH btcrrData AS (
    SELECT
        site_code,
        battery_id,
        TRY_CAST(JSON_VALUE(battery_data, '$.Current') AS DECIMAL(10, 2)) AS bt_crnt,
        received_on
    FROM [trans].[meter_data_battery_bank]
    UNPIVOT (
        battery_data FOR battery_id IN (
            battery_1, battery_2, battery_3, battery_4, battery_5,
            battery_6, battery_7, battery_8, battery_9, battery_10,
            battery_11, battery_12, battery_13, battery_14, battery_15,
            battery_16, battery_17, battery_18, battery_19, battery_20,
            battery_21, battery_22, battery_23, battery_24, battery_25,
            battery_26, battery_27, battery_28, battery_29, battery_30,
            battery_31, battery_32)
    ) AS unpivoted_data
    WHERE received_on >= DATEADD(MINUTE, -10, GETDATE())
),
----- end of bt current -----
----- st of bt voltage -----
btvoltData AS (
    SELECT    
        site_code,
        battery_id,
        TRY_CAST(JSON_VALUE(battery_data, '$.Tot_Bat_Pressure') AS DECIMAL(10, 2)) AS bt_volt,
        received_on
    FROM [trans].[meter_data_battery_bank]
    UNPIVOT (
        battery_data FOR battery_id IN (
            battery_1, battery_2, battery_3, battery_4, battery_5,
            battery_6, battery_7, battery_8, battery_9, battery_10,
            battery_11, battery_12, battery_13, battery_14, battery_15,
            battery_16, battery_17, battery_18, battery_19, battery_20,
            battery_21, battery_22, battery_23, battery_24, battery_25,
            battery_26, battery_27, battery_28, battery_29, battery_30,
            battery_31, battery_32)
    ) AS unpivoted_data
    WHERE received_on >= DATEADD(MINUTE, -10, GETDATE())
),
----- end of bt voltage -----
----- st of bt SOC -----
btSOCData AS (
    SELECT    
        site_code,
        battery_id,
        TRY_CAST(JSON_VALUE(battery_data, '$.Soc') AS DECIMAL(10, 2)) AS bt_SOC,
        received_on
    FROM [trans].[meter_data_battery_bank]
    UNPIVOT (
        battery_data FOR battery_id IN (
            battery_1, battery_2, battery_3, battery_4, battery_5,
            battery_6, battery_7, battery_8, battery_9, battery_10,
            battery_11, battery_12, battery_13, battery_14, battery_15,
            battery_16, battery_17, battery_18, battery_19, battery_20,
            battery_21, battery_22, battery_23, battery_24, battery_25,
            battery_26, battery_27, battery_28, battery_29, battery_30,
            battery_31, battery_32)
    ) AS unpivoted_data
    WHERE received_on >= DATEADD(MINUTE, -10, GETDATE())
),
----- end of bt SOC -----
----- st of bt SOH -----
btSOHData AS (
    SELECT    
        site_code,
        battery_id,
        TRY_CAST(JSON_VALUE(battery_data, '$.Soh') AS DECIMAL(10, 2)) AS bt_SOH,
        received_on
    FROM [trans].[meter_data_battery_bank]
    UNPIVOT (
        battery_data FOR battery_id IN (
            battery_1, battery_2, battery_3, battery_4, battery_5,
            battery_6, battery_7, battery_8, battery_9, battery_10,
            battery_11, battery_12, battery_13, battery_14, battery_15,
            battery_16, battery_17, battery_18, battery_19, battery_20,
            battery_21, battery_22, battery_23, battery_24, battery_25,
            battery_26, battery_27, battery_28, battery_29, battery_30,
            battery_31, battery_32)
    ) AS unpivoted_data
    WHERE received_on >= DATEADD(MINUTE, -10, GETDATE())
),
----- end of bt SOH -----
----- st of bt Temp (PCB) -----
bttempData AS (
    SELECT    
        site_code,
        battery_id,
        TRY_CAST(JSON_VALUE(battery_data, '$.Pcb_Temp') AS DECIMAL(10, 2)) AS bt_temp,
        received_on
    FROM [trans].[meter_data_battery_bank]
    UNPIVOT (
        battery_data FOR battery_id IN (
            battery_1, battery_2, battery_3, battery_4, battery_5,
            battery_6, battery_7, battery_8, battery_9, battery_10,
            battery_11, battery_12, battery_13, battery_14, battery_15,
            battery_16, battery_17, battery_18, battery_19, battery_20,
            battery_21, battery_22, battery_23, battery_24, battery_25,
            battery_26, battery_27, battery_28, battery_29, battery_30,
            battery_31, battery_32)
    ) AS unpivoted_data
    WHERE received_on >= DATEADD(MINUTE, -10, GETDATE())
),
----- end of bt temp (PCB) -----
----- st of bt over_charge -----
btovchData AS (
    SELECT    
        site_code,
        battery_id,
        TRY_CAST(JSON_VALUE(battery_data, '$.Cum_Chrg_Capacity_High') AS DECIMAL(10, 2)) AS bt_ovch,
        received_on
    FROM [trans].[meter_data_battery_bank]
    UNPIVOT (
        battery_data FOR battery_id IN (
            battery_1, battery_2, battery_3, battery_4, battery_5,
            battery_6, battery_7, battery_8, battery_9, battery_10,
            battery_11, battery_12, battery_13, battery_14, battery_15,
            battery_16, battery_17, battery_18, battery_19, battery_20,
            battery_21, battery_22, battery_23, battery_24, battery_25,
            battery_26, battery_27, battery_28, battery_29, battery_30,
            battery_31, battery_32)
    ) AS unpivoted_data
    WHERE received_on >= DATEADD(MINUTE, -10, GETDATE())
),
----- end of bt over_charge -----
----- st of bt over_discharge -----
btovdchData AS (
    SELECT    
        site_code,
        battery_id,
        TRY_CAST(JSON_VALUE(battery_data, '$.Cum_Dchrg_Capacity_Low') AS DECIMAL(10, 2)) AS bt_ovdch,
        received_on
    FROM [trans].[meter_data_battery_bank]
    UNPIVOT (
        battery_data FOR battery_id IN (
            battery_1, battery_2, battery_3, battery_4, battery_5,
            battery_6, battery_7, battery_8, battery_9, battery_10,
            battery_11, battery_12, battery_13, battery_14, battery_15,
            battery_16, battery_17, battery_18, battery_19, battery_20,
            battery_21, battery_22, battery_23, battery_24, battery_25,
            battery_26, battery_27, battery_28, battery_29, battery_30,
            battery_31, battery_32)
    ) AS unpivoted_data
    WHERE received_on >= DATEADD(MINUTE, -10, GETDATE())
),
----- end of bt over_discharge -----
----- ranking the data -----
RankedData AS (
    SELECT
        bd.site_code,
        CASE
            WHEN MAX(bd.bt_crnt) >= CAST(@btmaxcurr AS DECIMAL(10, 2)) THEN 1
            ELSE 0
        END AS tot_bt_curr_high,
		CASE
            WHEN MAX(bv.bt_volt) >= CAST(@bthighv AS DECIMAL(10, 2)) THEN 1
			 WHEN MIN(bv.bt_volt) <= CAST(@btlowv AS DECIMAL(10, 2)) THEN 2
            ELSE 0
        END AS tot_bt_volt,
		CASE
            WHEN MIN(bsoc.bt_SOC) <= CAST(@btlowsoc AS DECIMAL(10, 2)) THEN 1
            ELSE 0
        END AS tot_bt_soc,
		CASE
            WHEN MIN(bsoh.bt_SOH) <= CAST(@btlowsoh AS DECIMAL(10, 2)) THEN 1
            ELSE 0
        END AS tot_bt_soh,
		CASE
            WHEN MAX(btemp.bt_temp) >= CAST(@bthightemp AS DECIMAL(10, 2)) THEN 1
			 WHEN MIN(btemp.bt_temp) <= CAST(@btlowtemp AS DECIMAL(10, 2)) THEN 2
            ELSE 0
        END AS tot_bt_temp,
		CASE
            WHEN MAX(bovch.bt_ovch) >= CAST(@btovch AS DECIMAL(10, 2)) THEN 1
            ELSE 0
        END AS tot_bt_ovch,
		CASE
            WHEN MIN(bovdch.bt_ovdch) <= CAST(@btovdch AS DECIMAL(10, 2)) THEN 1
            ELSE 0
        END AS tot_bt_ovdch,
        ROW_NUMBER() OVER (PARTITION BY bd.site_code ORDER BY MAX(bd.received_on) DESC) AS RowNum
    FROM
        btcrrData bd LEFT JOIN btvoltData bv ON bd.site_code = bv.site_code AND bd.battery_id = bv.battery_id 
		LEFT JOIN btSOCData bsoc ON bv.site_code = bsoc.site_code AND bv.battery_id = bsoc.battery_id
		LEFT JOIN btSOHData bsoh ON bsoc.site_code = bsoh.site_code AND bsoc.battery_id = bsoh.battery_id
		LEFT JOIN bttempData btemp ON bsoh.site_code = btemp.site_code AND bsoh.battery_id = btemp.battery_id
		LEFT JOIN btovchData bovch ON btemp.site_code = bovch.site_code AND btemp.battery_id = bovch.battery_id
		LEFT JOIN btovdchData bovdch ON bovch.site_code = bovdch.site_code AND bovch.battery_id = bovdch.battery_id
    GROUP BY
        bd.site_code
)
----- end of ranking the data -----
----- print alert -----
SELECT
    tot_bt_curr_high,   
    CASE
        WHEN tot_bt_curr_high != 0 THEN ( 
		SELECT STUFF(
                (
                    SELECT '", "' + battery_id
            FROM btcrrData
            WHERE site_code = RankedData.site_code and bt_crnt >= @btmaxcurr
            ORDER BY bt_crnt DESC
                    FOR XML PATH('')
                ), 1, 2, ''
            )
        )
        ELSE ''
    END AS tot_bt_curr_high_bt_name,	
    tot_bt_volt, 
    CASE
        WHEN tot_bt_volt != 0 and tot_bt_volt != 2 THEN (
            SELECT STUFF(
                (
                    SELECT '", "' + battery_id
                    FROM btvoltData
                    WHERE site_code = RankedData.site_code and bt_volt >= @bthighv
                    ORDER BY bt_volt DESC
                    FOR XML PATH('')
                ), 1, 2, ''
            )
        )
        ELSE ''
    END AS tot_bt_volt_high_bt_name,
    CASE
        WHEN tot_bt_volt != 0 and tot_bt_volt != 1 THEN (
            SELECT STUFF(
                (
                    SELECT '", "' + battery_id
                    FROM btvoltData
                    WHERE site_code = RankedData.site_code and bt_volt <= @btlowv
                    ORDER BY bt_volt ASC
                    FOR XML PATH('')
                ), 1, 2, ''
            )
        )
        ELSE ''
    END AS tot_bt_volt_low_bt_name,
	tot_bt_soc,
	CASE
        WHEN tot_bt_soc != 0 THEN (
            SELECT STUFF(
                (
                    SELECT '", "' + battery_id
            FROM btSOCData
            WHERE site_code = RankedData.site_code and bt_SOC <= @btlowsoc
            ORDER BY bt_SOC ASC
                    FOR XML PATH('')
                ), 1, 2, ''
            )
        )
        ELSE ''
    END AS tot_bt_soc_bt_name,
	tot_bt_soh,
	CASE
        WHEN tot_bt_soh != 0 THEN (
            SELECT STUFF(
                (
                    SELECT '", "' + battery_id
            FROM btSOHData
            WHERE site_code = RankedData.site_code and bt_SOH <= @btlowsoh
            ORDER BY bt_SOH ASC
                    FOR XML PATH('')
                ), 1, 2, ''
            )
        )
        ELSE ''
    END AS tot_bt_soh_bt_name,	
    tot_bt_temp, 
    CASE
        WHEN tot_bt_temp != 0 and tot_bt_temp != 2 THEN (
            SELECT STUFF(
                (
                    SELECT '", "' + battery_id
                    FROM bttempData
                    WHERE site_code = RankedData.site_code and bt_temp >= @bthightemp
                    ORDER BY bt_temp DESC
                    FOR XML PATH('')
                ), 1, 2, ''
            )
        )
        ELSE ''
    END AS tot_bt_temp_high_bt_name,
    CASE
        WHEN tot_bt_temp != 0 and tot_bt_temp != 1 THEN (
            SELECT STUFF(
                (
                    SELECT '", "' + battery_id
                    FROM bttempData
                    WHERE site_code = RankedData.site_code and bt_temp <= @btlowtemp
                    ORDER BY bt_temp ASC
                    FOR XML PATH('')
                ), 1, 2, ''
            )
        )
        ELSE ''
    END AS tot_bt_temp_low_bt_name,
	tot_bt_ovch,
	CASE
        WHEN tot_bt_ovch != 0 THEN (
            SELECT STUFF(
                (
                    SELECT '", "' + battery_id
            FROM btovchData
            WHERE site_code = RankedData.site_code and bt_ovch >= @btovch
            ORDER BY bt_ovch ASC
                    FOR XML PATH('')
                ), 1, 2, ''
            )
        )
        ELSE ''
		END AS tot_bt_ovch_bt_name,
	tot_bt_ovdch,
	CASE
        WHEN tot_bt_ovdch != 0 THEN (
            SELECT STUFF(
                (
                    SELECT '", "' + battery_id
            FROM btovdchData
            WHERE site_code = RankedData.site_code and bt_ovdch <= @btovdch
            ORDER BY bt_ovdch ASC
                    FOR XML PATH('')
                ), 1, 2, ''
            )
        )
        ELSE ''
		END AS tot_bt_ovdch_bt_name,
	site_code
FROM
    RankedData
WHERE
    RowNum = 1;
END
-----End of all-----
