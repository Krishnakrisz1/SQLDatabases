	
--- Exec [trans].[usp_select_li_ion_report] 56,'01-02-2000','2023-11-17','battery_1'
--  select * from   [trans].[meter_data_battery_bank]

   --select * from [ems_shared].mas.site_info
CREATE PROCEDURE [trans].[usp_select_li_ion_report]
(
    @site_id VARCHAR(10),
    @fdate DATE = '',
    @tdate DATE = '',
    @columns NVARCHAR(MAX) = '' -- Add a new parameter for columns
)
AS
BEGIN
    DECLARE @sql NVARCHAR(MAX)

    IF @columns = '0'
    BEGIN
	--select * from  [trans].[meter_data_battery_bank] where site_id=@site_id  AND CAST(received_on AS DATE) BETWEEN CAST(@fdate AS DATE) AND CAST(@tdate AS DATE)
	SET @sql = 'SELECT ref_columns,m.site_id,m.site_code,	ref_gateway,ref_gateway_code,battery_1,battery_2,battery_3,	battery_4,battery_5,battery_6,battery_7,battery_8,battery_9,battery_10,battery_11,	battery_12,	battery_13,battery_14,battery_15,battery_16,battery_17,	battery_18,	battery_19,	battery_20,battery_21,	battery_22,	battery_23,	battery_24,	battery_25,	battery_26,	battery_27,	battery_28,	battery_29,	battery_30,	battery_31,battery_32,component_status, b.received_on,logged_on,received_on_utc,controller_code,key_name,value_data'


    END
    ELSE
   BEGIN
        SET @columns = @columns  + ',m.site_id, m.site_code,b.received_on ' -- Prefix with table alias 'm'
        SET @sql = 'SELECT ' + @columns
    END

    SET @sql = @sql + '
        FROM [trans].[meter_data_battery_bank] AS m
        right JOIN [trans].[meter_data_battery_bank_bkp] AS b
        ON m.site_id = b.site_id
        WHERE m.site_id = @site_id
            AND CAST(m.received_on AS DATE) BETWEEN CAST(@fdate AS DATE) AND CAST(@tdate AS DATE)
			order by received_on desc'

    

    EXEC sp_executesql @sql, N'@site_id VARCHAR(10), @fdate DATE, @tdate DATE', @site_id, @fdate, @tdate
END

