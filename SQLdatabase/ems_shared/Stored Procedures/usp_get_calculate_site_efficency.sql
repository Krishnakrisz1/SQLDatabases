
-- Exec  [mas].[usp_get_calculate_site_efficency]  16
CREATE PROCEDURE  [mas].[usp_get_calculate_site_efficency] 
 (    
  @site_id int = 0
)    
AS    
BEGIN
DECLARE @ref_gateway INT = 0 , @gateway_type INT = 0,@controller_count Int,@cabin_count Int,@TotalCalculatedgriddata Decimal(18,1);
DECLARE @SlaveIDs TABLE (IDList NVARCHAR(MAX));
DECLARE @SlaveIDs1 TABLE (IDList NVARCHAR(MAX));


SELECT @ref_gateway = ref_gateway , @gateway_type = ref_gateway_type
FROM [ems_shared].[mas].[site_info] WITH(NOLOCK)
WHERE site_id = @site_id;



If (@gateway_type = 2 or @gateway_type = 4)
BEGIN
    DELETE FROM @SlaveIDs;
    INSERT INTO @SlaveIDs (IDList) VALUES ('21,43');

    SELECT TOP 1  ref_gateway,site_id,site_code,m_rv,m_yv,m_bv,m_ri,m_yi,m_bi,m_tot_pf,slave_ID,modbus_timer,received_on,logged_on,
      
	    (m_rv * m_ri + m_yv * m_yi + m_bv * m_bi)     
        AS calculated_acmeter_data
    INTO #tblGridData
    FROM ems_advance.trans.meter_data_piu md WITH(NOLOCK)
    INNER JOIN @SlaveIDs s ON 
        md.ref_gateway = @ref_gateway
        AND (
            md.slave_ID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(s.IDList, ','))
            OR md.modbus_timer IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(s.IDList, ','))
        )
          AND md.Eb_Dg_running_status = 1
    ORDER BY md.received_on DESC;


    DELETE FROM @SlaveIDs;
   DECLARE @aircon_count INT;

    -- Only get aircon_count if the site is not deleted
    SELECT @aircon_count = aircon_count 
    FROM ems_gpio.mas.site_cabin_info WITH(NOLOCK)
    WHERE site_id = @site_id 
     and cabin_id = 1
      AND is_deleted = 0; -- Critical condition

    -- If no valid record found (NULL), then @aircon_count will be NULL, and no rows will be inserted
    IF @aircon_count IS NOT NULL
    BEGIN
        INSERT INTO @SlaveIDs (IDList)
        SELECT TOP (@aircon_count) IDList
        FROM (
            VALUES 
                (1, '22,44'),
                (2, '23,45'),
                (3, '24,46'),
                (4, '25,47')
        ) AS T(RowNum, IDList)
        ORDER BY RowNum;
    END;


    SELECT 
        ref_gateway,site_id,site_code,m_rv,m_yv,m_bv,m_ri,m_yi,m_bi,m_tot_pf,slave_ID,modbus_timer,received_on,logged_on,
      
        CASE 
            WHEN m_rv = 0.0 AND m_yv > 0.0 AND m_bv = 0.0 THEN ((m_yv * m_yi)  * m_tot_pf) -- for single phase
            WHEN m_rv > 0.0 AND m_yv > 0.0 AND m_bv > 0.0 THEN ((m_rv * m_ri) + (m_yv *  m_yi) + (m_bv * m_bi)  * m_tot_pf)  -- for three phase
            ELSE 0 
        END AS calculated_acmeter_data
    INTO #CabinAData
    FROM (
        SELECT *,
               ROW_NUMBER() OVER (
                   PARTITION BY s.IDList
                   ORDER BY received_on DESC
               ) AS rn
        FROM ems_advance.trans.meter_data_piu md WITH(NOLOCK)
        INNER JOIN @SlaveIDs s ON 
            md.ref_gateway = @ref_gateway
            AND (
                md.slave_ID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(s.IDList, ','))
                OR md.modbus_timer IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(s.IDList, ','))
            )
    ) AS RankedData
    WHERE rn = 1;

    DELETE FROM @SlaveIDs1;
   DECLARE @aircon_count1 INT;


    -- Only get aircon_count if the site is not deleted
    SELECT @aircon_count1 = aircon_count 
    FROM ems_gpio.mas.site_cabin_info WITH(NOLOCK)
    WHERE site_id = @site_id 
     and cabin_id = 2
      AND is_deleted = 0; 


    IF @aircon_count1 IS NOT NULL
    BEGIN
        INSERT INTO @SlaveIDs1 (IDList)
        SELECT TOP (@aircon_count1) IDList
        FROM (
            VALUES 
                (1, '26,48'),
                (2, '27,49'),
                (3, '28,50'),
                (4, '29,51')
        ) AS T(RowNum, IDList)
        ORDER BY RowNum;
    END;


    SELECT 
        ref_gateway,site_id,site_code,m_rv,m_yv,m_bv,m_ri,m_yi,m_bi,m_tot_pf,slave_ID,modbus_timer,received_on,logged_on,
      
        CASE 
            WHEN m_rv = 0.0 AND m_yv > 0.0 AND m_bv = 0.0 THEN ((m_yv * m_yi)  * m_tot_pf)  -- for single phase
            WHEN m_rv > 0.0 AND m_yv > 0.0 AND m_bv > 0.0 THEN ((m_rv * m_ri) + (m_yv *  m_yi) + (m_bv * m_bi) * m_tot_pf)  -- for three phase
            ELSE 0 
        END AS calculated_acmeter_data
    INTO #CabinBData
    FROM (
        SELECT *,
               ROW_NUMBER() OVER (
                   PARTITION BY s.IDList
                   ORDER BY received_on DESC
               ) AS rn
        FROM ems_advance.trans.meter_data_piu md WITH(NOLOCK)
        INNER JOIN @SlaveIDs1 s ON 
            md.ref_gateway = @ref_gateway
            AND (
                md.slave_ID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(s.IDList, ','))
                OR md.modbus_timer IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(s.IDList, ','))
            )
    ) AS RankedData
    WHERE rn = 1;


    --select * from #CabinAData
    --select * from #CabinBData

    DECLARE @TotalCalculatedData FLOAT;

    SELECT  @TotalCalculatedData = sum(calculated_acmeter_data) -- Cabin A all aircon data Added
    FROM #CabinAData;

    print'Cabin A data: ' + CAST( @TotalCalculatedData AS VARCHAR(20));

    SET @TotalCalculatedData = ISNULL(@TotalCalculatedData, 0);


    DECLARE @TotalCalculatedData1 FLOAT;

    SELECT @TotalCalculatedData1 = sum(calculated_acmeter_data) -- Cabin B all aircon data Added
    FROM #CabinBData;

      print'Cabin B data: ' + CAST( @TotalCalculatedData1 AS VARCHAR(20));

    SET @TotalCalculatedData1 = ISNULL(@TotalCalculatedData1, 0);

    --PRINT 'Total Calculated AC Meter Data Cabin B: ' + CAST(@TotalCalculatedData1 AS VARCHAR(50));
    SELECT @TotalCalculatedgriddata = calculated_acmeter_data 
    FROM #tblGridData;

    SELECT  @cabin_count = COUNT(*) 
    FROM ems_gpio.mas.site_cabin_info as sci WITH(NOLOCK)
    WHERE sci.is_deleted = 0 AND sci.site_id = @site_id; 

END

SELECT  @controller_count = COUNT(*) 
FROM ems_shared.exi_mas.site_controller_info AS msc WITH(NOLOCK)
WHERE msc.is_deleted = 0 AND msc.ref_site = @site_id and cabin_type is not null; 

SELECT      
    msc.controller_id,
    msc.controller_code,
    msc.controller_name,
    msc.controller_type,
    msc.cabin_type,
    tdcps.sys_voltage ,
    tdcps.sys_current,
    rectifer_total_power = 
        ISNULL(CAST(tdcps.sys_voltage AS DECIMAL(18,1)), 0) * 
        ISNULL(CAST(tdcps.sys_current AS DECIMAL(18,1)), 0),
    tdcps.received_on
INTO #TempControllerData
FROM ems_shared.exi_mas.site_controller_info AS msc WITH(NOLOCK)
OUTER APPLY (
    SELECT TOP 1
        tdcps.sys_voltage,
        tdcps.sys_current,
        tdcps.received_on
    FROM ems_basic.exi_trans.exi_dc_power_system AS tdcps WITH(NOLOCK)
    INNER JOIN ems_basic.exi_mas.system_status AS msys WITH(NOLOCK)
        ON COALESCE(TRY_CAST(tdcps.sys_status AS INT), 1) = msys.system_status_id
    WHERE tdcps.ref_controller_id = msc.controller_id
    ORDER BY tdcps.received_on DESC
) AS tdcps
WHERE msc.is_deleted = 0 AND msc.ref_site = @site_id and msc.cabin_type is not null
ORDER BY 
 
    msc.cabin_type;
   
   -- select * from #TempControllerData;

	DECLARE @RectifierPowerA DECIMAL(18,1), @RectifierPowerB DECIMAL(18,1),
	@AcIncomingPowerA DECIMAL(18,1),@site_efficeiency  DECIMAL(18,1) ;
		
	--UPDATE #TempControllerData
	--SET rectifer_total_power =  ISNULL(CAST(sys_voltage AS DECIMAL(18,1)), 0) *  ISNULL(CAST(sys_current AS DECIMAL(18,1)), 0)
				
	-- Ensure temp table exists and is clean

--IF OBJECT_ID('tempdb..#SiteEfficiencyData') IS NOT NULL
--    DROP TABLE #SiteEfficiencyData;

--CREATE TABLE #SiteEfficiencyData (
--    site_efficiency DECIMAL(18, 1)
--);
IF (@gateway_type = 1 or @gateway_type = 3)
BEGIN
	SELECT      
    msc.controller_id,
    msc.controller_code,
    msc.controller_name,
    msc.controller_type,
	tpsi.phase1_volt,
	tpsi.phase2_volt,
	tpsi.phase3_volt,
	tpsi.phase1_curr,
	tpsi.phase2_curr,
	tpsi.phase3_curr,
    msc.cabin_type,
    ac_incoming_total_power = 
        ((ISNULL(CAST(tpsi.phase1_volt AS DECIMAL(18,1)), 0) * 
        ISNULL(CAST(tpsi.phase1_curr AS DECIMAL(18,1)), 0)) +
		 (ISNULL(CAST(tpsi.phase2_volt AS DECIMAL(18,1)), 0) * 
        ISNULL(CAST(tpsi.phase2_curr AS DECIMAL(18,1)), 0)) +
		 (ISNULL(CAST(tpsi.phase3_volt AS DECIMAL(18,1)), 0) * 
        ISNULL(CAST(tpsi.phase3_curr AS DECIMAL(18,1)), 0))),
    tpsi.received_on
INTO #TemprectifergridData --- AC Incoming data from Rectifier
FROM ems_shared.exi_mas.site_controller_info AS msc WITH(NOLOCK)
OUTER APPLY (
    	Select top 1
		mgph.phase_type,tpsi.grid_neutral_curr,
		tpsi.phase1_volt,tpsi.phase2_volt,tpsi.phase3_volt,
		tpsi.phase1_curr,tpsi.phase2_curr,tpsi.phase3_curr,
		tpsi.phase1_freq,tpsi.phase2_freq,tpsi.phase3_freq,
		tpsi.received_on
		from ems_basic.exi_trans.exi_ps_input_info as tpsi with(nolock)
		join ems_basic.exi_mas.grid_phase_type as mgph with(nolock) on mgph.phase_type_id = TRY_CAST(tpsi.ac_phase_type AS INT)
		WHERE tpsi.ref_controller_id = msc.controller_id
		order by tpsi.received_on desc
 
) AS tpsi
WHERE msc.is_deleted = 0 AND msc.ref_site = @site_id and msc.cabin_type is not null
ORDER BY 
    msc.cabin_type;

	IF @controller_count = 1 
    BEGIN
        SELECT 
            @RectifierPowerA = MAX(CASE WHEN cabin_type = 'Cabin A' THEN rectifer_total_power END)
        FROM #TempControllerData;
	       SELECT 
            @AcIncomingPowerA = MAX(CASE WHEN cabin_type = 'Cabin A' THEN ac_incoming_total_power END)
        FROM #TemprectifergridData;
        
        --PRINT 'Rectifier Power A: ' + CAST(@RectifierPowerA AS VARCHAR(20));
        --PRINT 'AC Icoming Power A: ' + CAST(@AcIncomingPowerA AS VARCHAR(20));
      
       SET @site_efficeiency = 
        (ISNULL(@RectifierPowerA, 0) / NULLIF(@AcIncomingPowerA, 0));


        --INSERT INTO #SiteEfficiencyData (site_efficiency)
        --VALUES (@site_efficeiency);

       -- PRINT 'Site Efficiency: ' + CAST(@site_efficeiency AS VARCHAR(20));
	
		
    END
    --ELSE IF @controller_count = 2
    --BEGIN
    --    SELECT 
    --        @RectifierPowerA = MAX(CASE WHEN cabin_type = 'Cabin A' THEN rectifer_total_power END)
    --    FROM #TempControllerData;
	   --    SELECT 
    --        @AcIncomingPowerA = MAX(CASE WHEN cabin_type = 'Cabin A' THEN ac_incoming_total_power END)
    --    FROM #TemprectifergridData;
    --    PRINT 'Rectifier Power A: ' + CAST(@RectifierPowerA AS VARCHAR(20));
    --    PRINT 'AC Icoming Power A: ' + CAST(@AcIncomingPowerA AS VARCHAR(20));

	   --  SET @site_efficeiency = 
    --    (ISNULL(@RectifierPowerA, 0) / NULLIF(@AcIncomingPowerA, 0));

    
    --END

END
	

ELSE  
BEGIN
 DECLARE @TotalAirconData FLOAT;
IF @controller_count = 1 
BEGIN
    SELECT 
        @RectifierPowerA = MAX(CASE WHEN cabin_type = 'Cabin A' THEN rectifer_total_power END)
    FROM #TempControllerData;

 --   PRINT 'Rectifier Power A: ' + CAST(@RectifierPowerA AS VARCHAR(20));
 --   PRINT 'Calculated Grid Data: ' + CAST(@TotalCalculatedgriddata AS VARCHAR(20));
	--PRINT 'Cabin A data : ' + CAST(@TotalCalculatedData AS VARCHAR(20));
	--PRINT 'Cabin B data : ' + CAST( ISNULL(@TotalCalculatedData1, 0) AS VARCHAR(20));
	
	set @TotalAirconData = (ISNULL(@TotalCalculatedData, 0) + ISNULL(@TotalCalculatedData1, 0));
	
    SET @site_efficeiency = 
       ( ISNULL(@RectifierPowerA, 0)  + @TotalAirconData) / 
		 NULLIF(@TotalCalculatedgriddata, 0);

    --INSERT INTO #SiteEfficiencyData (site_efficiency)
    --VALUES (@site_efficeiency);

   -- PRINT 'Site Efficiency: ' + CAST(@site_efficeiency AS VARCHAR(20));
END
ELSE IF @controller_count = 2
BEGIN
    SELECT 
        @RectifierPowerA = MAX(CASE WHEN cabin_type = 'Cabin A' THEN rectifer_total_power END),
        @RectifierPowerB = MAX(CASE WHEN cabin_type = 'Cabin B' THEN rectifer_total_power END)
    FROM #TempControllerData;
	
    
	--PRINT 'Rectifier Power A: ' + CAST(@RectifierPowerA AS VARCHAR(20));
	--PRINT 'Rectifier Power B: ' + CAST(@RectifierPowerB AS VARCHAR(20));
	--PRINT 'Calculated Grid Data: ' + CAST(@TotalCalculatedgriddata AS VARCHAR(20));
	--PRINT 'Cabin A data : ' + CAST(@TotalCalculatedData AS VARCHAR(20));
	--PRINT 'Cabin B data : ' + CAST( ISNULL(@TotalCalculatedData1, 0) AS VARCHAR(20));

    SET @site_efficeiency = 
       ( ( ISNULL(@RectifierPowerA, 0) + ISNULL(@TotalCalculatedData, 0)) + 
       ( ISNULL(@RectifierPowerB, 0) +  ISNULL(@TotalCalculatedData1, 0))
    ) / NULLIF(ISNULL(@TotalCalculatedgriddata, 0), 0);

    --INSERT INTO #SiteEfficiencyData (site_efficiency)
    --VALUES (@site_efficeiency);

   -- PRINT 'Site Efficiency: ' + CAST(@site_efficeiency AS VARCHAR(20));
END
END
	





--SELECT * FROM #TempControllerData;
--SELECT * FROM #CabinAData
--SELECT * FROM #CabinBData
--SELECT * FROM #tblGridData;

--select * from #SiteEfficiencyData;
select CAST(1 AS bit) AS status,
		 'Success' AS message, @site_efficeiency as site_efficiency;

--Select @RectifierPowerA as 'RectifierPowerA',@RectifierPowerB as 'RectifierPowerB',
--@TotalCalculatedgriddata as 'TotalCalculatedgriddata',@TotalCalculatedData as 'TotalCalculatedData',
--@TotalCalculatedData1 as 'TotalCalculatedData1', @AcIncomingPowerA as 'AcIncomingPowerA';

DROP TABLE IF EXISTS #tblGridData, #CabinAData,#CabinBData,#TempControllerData,#SiteEfficiencyData,#TemprectifergridData;


END