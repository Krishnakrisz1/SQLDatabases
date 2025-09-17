-- EXEC [trans].[usp_select_aircon_temp_chart_data] 10, '2024-10-14','2024-10-14'
CREATE Procedure [trans].[usp_select_aircon_temp_chart_data]
(
   @site_id int = 0,
   @start_date date = '',
   @end_date date = ''
)
As
BEGIN
    --;WITH TempChart AS (
        SELECT
            samhi.s_no,
            samhi.aircon_name,
            samhi.ref_aircon_id,
            samhi.currnt_ruuning_mode,
            samhi.aircon_temperature,
			samhi.running_duration,
            samhi.start_datetime as received_on,
            samhi.end_datetime,
            samhi.received_on as start_datetime
            --CASE WHEN samhi.currnt_ruuning_mode = 'Backup' THEN CAST(samhi.aircon_temperature AS FLOAT) ELSE NULL END AS backupdata,
            --CASE WHEN samhi.currnt_ruuning_mode = 'Delta' THEN CAST(samhi.aircon_temperature AS FLOAT) ELSE NULL END AS deltadata,
            --CASE WHEN samhi.currnt_ruuning_mode = 'Cyclic' AND samhi.aircon_name = 'AIRCON I' THEN CAST(samhi.aircon_temperature AS FLOAT) ELSE NULL END AS aircon1data,
            --CASE WHEN samhi.currnt_ruuning_mode = 'Cyclic' AND samhi.aircon_name = 'AIRCON II' THEN CAST(samhi.aircon_temperature AS FLOAT) ELSE NULL END AS aircon2data,
            --CASE WHEN samhi.currnt_ruuning_mode = 'Cyclic' AND samhi.aircon_name = 'AIRCON III' THEN CAST(samhi.aircon_temperature AS FLOAT) ELSE NULL END AS aircon3data,
           -- ROW_NUMBER() OVER (ORDER BY samhi.s_no) AS rn
        FROM 
            [ems_shared].[mas].[site_aircon_map_history_info] AS samhi
        WHERE 
            samhi.ref_site_id = @site_id  
            AND CAST(samhi.received_on AS DATE) BETWEEN CAST(@start_date AS DATE) AND CAST(@end_date AS DATE)
			order by  samhi.start_datetime asc
    --)
    --SELECT 
    --    t.s_no,
    --    t.aircon_name,
    --    t.ref_aircon_id,
    --    t.currnt_ruuning_mode,
    --    t.aircon_temperature,
    --    t.start_datetime,
    --    t.end_datetime,
    --    t.received_on,
    --    COALESCE(t.backupdata, t_prev.backupdata) AS backupdata,
    --    COALESCE(t.deltadata, t_prev.deltadata) AS deltadata,
    --    COALESCE(t.aircon1data, t_prev.aircon1data) AS aircon1data,
    --    COALESCE(t.aircon2data, t_prev.aircon2data) AS aircon2data,
    --    COALESCE(t.aircon3data, t_prev.aircon3data) AS aircon3data
    --FROM 
    --    TempChart t
    --LEFT JOIN 
    --    TempChart t_prev ON t.rn = t_prev.rn + 1
    --ORDER BY 
    --    t.s_no ASC 
END
