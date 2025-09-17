
CREATE PROCEDURE [exi_trans].[sp_select_exi_battery_health_info]
(@site_id int,@controller_id int)
AS
BEGIN

CREATE TABLE #battery_health (s_no INT NOT NULL identity(1,1),gdate date,gbattery varchar(20),gsoc DECIMAL(18,2),gsoh  DECIMAL(18,2))


INSERT INTO #battery_health
SELECT CAST(A.tdate as DATE) as 'gdate',
--FORMAT(CAST(A.tdate as DATE),N'yyyy-MM-dd') as 'gdate',
A.battery as 'gbattery',
CAST(AVG(CAST(A.soc AS DECIMAL(18,2))) as DECIMAL(18,2)) as 'gsoc',
CAST(AVG(CAST(A.soh as DECIMAL(18,2))) as DECIMAL(18,2)) as 'gsoh'
FROM
(
select L.[received_on] as 'tdate',
CONCAT('battery', LE.li_index) as 'battery',LE.li_module_soc as 'soc',LE.li_module_soh as 'soh'
FROM [exi_trans].[exi_li_ion_info] L
--INNER JOIN [mas].[tblController] C ON C.[controller_code]=L.[controller_code] AND C.[is_active]=1
LEFT JOIN [ems_shared].[mas].[gateway_info] gwi on gwi.[gateway_serial_no]=L.[ref_gateway_code] and gwi.[is_deleted]=0
LEFT JOIN [ems_shared].[mas].[site_info] si on si.[ref_gateway]=gwi.[gateway_id] and si.[is_deleted]=0
INNER JOIN [exi_trans].[exi_li_ion_entry_info] LE ON LE.[ref_li_ion]=L.[s_no]
WHERE si.site_id=@site_id and L.[ref_controller_id]=@controller_id and
CAST(ISNULL(L.[active_module],0) as INT) > 0  AND L.[active_module]!='' 
-- WHERE CAST(ISNULL(L.[active_module],0) as INT) > 0  AND L.[active_module]!='' 
-- AND L.[site_code]=@site_code AND L.[controller_code]=@controller_code
-- AND CAST(L.[received_on] AS DATE)=CAST(GETDATE() as date)
) A GROUP BY CAST(A.tdate as DATE),A.battery ORDER BY CAST(A.tdate as DATE) ASC

-- SELECT * FROM #battery_health

DECLARE @cols AS NVARCHAR(MAX),
     @query  AS NVARCHAR(MAX),
	 @query1  AS NVARCHAR(MAX),
	 @soc_val NVARCHAR(MAX),
	 @soh_val NVARCHAR(MAX)

select @cols = STUFF((SELECT ',' + QUOTENAME(gbattery)
                    from #battery_health
                    group by gbattery
            FOR XML PATH(''), TYPE
            ).value('.', 'NVARCHAR(MAX)') 
        ,1,1,'')

set @query = N'SELECT @soc_val = (SELECT gdate as ''date'', ' + @cols + N' from 
             (
                select gdate, gsoc, gbattery
                from #battery_health
            ) x
            pivot 
            (
                max(gsoc)
                for gbattery in (' + @cols + N')
            ) p FOR JSON PATH,ROOT(''SOC''))'

set @query1 = N'SELECT @soh_val =(SELECT gdate as ''date'', ' + @cols + N' from 
             (
                select gdate, gsoh, gbattery
                from #battery_health
            ) x
            pivot 
            (
                max(gsoh)
                for gbattery in (' + @cols + N')
            ) p FOR JSON PATH,ROOT(''SOH''))'

exec sp_executesql @query,N'@soc_val NVARCHAR(MAX) OUTPUT',@soc_val=@soc_val output;

exec sp_executesql @query1,N'@soh_val NVARCHAR(MAX) OUTPUT',@soh_val=@soh_val output;


SELECT @soc_val as 'SOC',@soh_val as 'SOH'

drop table #battery_health

END
