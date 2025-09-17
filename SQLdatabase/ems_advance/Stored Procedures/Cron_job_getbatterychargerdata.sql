

-- Exec [trans].[Cron_job_getbatterychargerdata]
CREATE PROCEDURE [trans].[Cron_job_getbatterychargerdata]
AS
BEGIN
	SET NOCOUNT ON;
    WITH RankedData AS (
        SELECT
           Battery_Voltage
		  ,Charging_Status
		  ,Mains_Failure
		  ,Charging_Failure
		  ,Battery_Undervoltage_Warning
		  ,site_code,
            ROW_NUMBER() OVER (PARTITION BY site_code ORDER BY received_on DESC) AS RowNum
        FROM
            [ems_advance].[trans].[meter_data_BTCharger]
        WHERE
            received_on >= DATEADD(minute, -10, GETDATE())
    )
    SELECT
         Battery_Voltage
		  ,Charging_Status
		  ,Mains_Failure
		  ,Charging_Failure
		  ,Battery_Undervoltage_Warning
		  ,site_code
    FROM
        RankedData
    WHERE
        RowNum = 1;
END
