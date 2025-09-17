
-- Exec  [mas].[usp_get_co2_calcultion_data] 56
CREATE PROCEDURE  [mas].[usp_get_co2_calcultion_data] 
 (    
  @site_id int = 0,
  @user_id int = 0
)    
AS    

BEGIN
-- Date ranges for previous month and two months back
DECLARE @PreviousMonthStart DATE = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 1, 0);
DECLARE @PreviousMonthEnd DATE = DATEADD(MONTH, 1, @PreviousMonthStart);
DECLARE @TwoMonthsBackStart DATE = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 2, 0);
DECLARE @TwoMonthsBackEnd DATE = DATEADD(MONTH, 1, @TwoMonthsBackStart);

-- Get gateway reference
DECLARE @ref_gateway INT;
SELECT @ref_gateway = ref_gateway 
FROM [ems_shared].[mas].[site_info] WITH (NOLOCK) 
WHERE site_id = @site_id;

-- Last received fallback data
DECLARE @LastReceivedOn DATETIME, @LastReceivedKwh DECIMAL(18,2);
SELECT TOP 1
    @LastReceivedOn = received_on,
    @LastReceivedKwh = m_eb_kwh + m_dg_kwh
FROM ems_advance.trans.meter_data_piu WITH (NOLOCK)
WHERE ref_gateway = @ref_gateway
  AND (
    (
      (slave_ID IN (21,43) OR modbus_timer IN (21,43))
        AND (Eb_Dg_running_status IN (1,2))
    )
    OR
    (
      (slave_ID IN (20,42) OR modbus_timer IN (20,42))
        AND (Eb_Dg_running_status IN (2))
    )
  )

ORDER BY received_on DESC;

-- Previous month data check
DECLARE @PrevMonthDataFound BIT = 0;
DECLARE @PrevMonthLastKwh DECIMAL(18,2), @PrevMonthLastDate DATETIME;

SELECT TOP 1
    @PrevMonthLastKwh = m_eb_kwh + m_dg_kwh,
    @PrevMonthLastDate = received_on,
    @PrevMonthDataFound = 1
FROM ems_advance.trans.meter_data_piu WITH (NOLOCK)
WHERE ref_gateway = @ref_gateway
  AND received_on >= @PreviousMonthStart AND received_on < @PreviousMonthEnd

  AND (
    (
      (slave_ID IN (21,43) OR modbus_timer IN (21,43))
        AND (Eb_Dg_running_status IN (1,2))
    )
    OR
    (
      (slave_ID IN (20,42) OR modbus_timer IN (20,42))
        AND (Eb_Dg_running_status IN (2))
    )
  )

ORDER BY received_on DESC;

-- Fallback to last received if no data in previous month
IF @PrevMonthDataFound = 0 AND @LastReceivedOn IS NOT NULL
BEGIN
    SET @PreviousMonthStart = DATEADD(MONTH, DATEDIFF(MONTH, 0, @LastReceivedOn), 0);
    SET @PreviousMonthEnd = DATEADD(MONTH, 1, @PreviousMonthStart);
    SET @PrevMonthLastKwh = @LastReceivedKwh;
    SET @PrevMonthLastDate = @LastReceivedOn;
    SET @TwoMonthsBackStart = DATEADD(MONTH, -1, @PreviousMonthStart);
    SET @TwoMonthsBackEnd = @PreviousMonthStart;
END

-- Two months back data
DECLARE @TwoMonthsBackLastKwh DECIMAL(18,2), @TwoMonthsBackLastDate DATETIME;

SELECT TOP 1
    @TwoMonthsBackLastKwh = m_eb_kwh + m_dg_kwh,
    @TwoMonthsBackLastDate = received_on
FROM ems_advance.trans.meter_data_piu WITH (NOLOCK)
WHERE ref_gateway = @ref_gateway
  AND received_on >= @TwoMonthsBackStart AND received_on < @TwoMonthsBackEnd
  AND (
    (
      (slave_ID IN (21,43) OR modbus_timer IN (21,43))
        AND (Eb_Dg_running_status IN (1,2))
    )
    OR
    (
      (slave_ID IN (20,42) OR modbus_timer IN (20,42))
        AND (Eb_Dg_running_status IN (2))
    )
  )

ORDER BY received_on DESC;

-- Final output
SELECT
    DATENAME(MONTH, @PreviousMonthStart) + ' ' + CAST(YEAR(@PreviousMonthStart) AS VARCHAR(4)) AS [month],
    @PrevMonthLastKwh AS [month_last_kwh],
    @PrevMonthLastDate AS [month_last_date],
    DATENAME(MONTH, @TwoMonthsBackStart) + ' ' + CAST(YEAR(@TwoMonthsBackStart) AS VARCHAR(4)) AS [previous_months_back],
    @TwoMonthsBackLastKwh AS [previous_months_back_last_kwh],
    @TwoMonthsBackLastDate AS [previous_months_back_last_date],
    COALESCE(@PrevMonthLastKwh, 0) - COALESCE(@TwoMonthsBackLastKwh, 0) AS m_tot_kwh,
    (COALESCE(@PrevMonthLastKwh, 0) - COALESCE(@TwoMonthsBackLastKwh, 0)) / 1000.0 AS m_tot_mwh,
    CAST(((COALESCE(@PrevMonthLastKwh, 0) - COALESCE(@TwoMonthsBackLastKwh, 0)) / 1000.0) * 0.78 AS DECIMAL(18,2)) AS [co2_emission_tons],
    CAST(ROUND((((COALESCE(@PrevMonthLastKwh, 0) - COALESCE(@TwoMonthsBackLastKwh, 0)) / 1000.0) * 0.78) * 43, 0) AS INT) AS [equivalent_trees];
END
