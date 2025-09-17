-- Exec [trans].[usp_select_io_sensor_parameterdata] 8,4
CREATE PROCEDURE [trans].[usp_select_io_sensor_parameterdata]    
(    
--Declare
  @site_id  int = 0,    
  @module_id int = 0    
)    
As    
Begin    
    
DECLARE @tblTmpMasterdata VARCHAR(50), @tblTmpTransdata  VARCHAR(50),@tblTmpTransMioata  VARCHAR(50),@tblTmpUnPvtColdata  VARCHAR(50)    
     
 Declare @ref_gateway int =0;    
 Select  @ref_gateway=ref_gateway from [ems_shared].[mas].[site_info] where site_id=@site_id;    
    --print @ref_gateway
 Select @tblTmpMasterdata='tblTmpParamdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))      
 Select @tblTmpTransdata='tblTmpTransdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))       
 Select @tblTmpUnPvtColdata='tblTmpUnPvtColdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))  
 Select @tblTmpTransMioata='tblTmpTransMioata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))  
  

		   CREATE TABLE #TempModuleColumns (
			col_name NVARCHAR(255),
			col_display_name NVARCHAR(255),
			col_uom NVARCHAR(255),
			is_display INT,
			col_data_type NVARCHAR(50),
			col_data_len NVARCHAR(50)
			);

			INSERT INTO #TempModuleColumns (col_name, col_display_name, col_uom, is_display, col_data_type, col_data_len)
			SELECT 
				col_name,
				col_display_name,
				col_uom,
				is_display,
				col_data_type,
				col_data_len
			FROM [ems_shared].[mas].[module_columns_info] WITH (NOLOCK)
			WHERE 
			(ref_module = 4 AND col_type = 'T' AND col_name IN ('m_rtd1')) OR
			(ref_module = 6 AND col_type = 'T' AND is_display = 1 AND col_name IN ('m_ip7', 'm_ip8'));

		

		INSERT INTO #TempModuleColumns (col_name, col_display_name, col_uom, is_display, col_data_type, col_data_len)
			SELECT 
				col_name,
				col_display_name,
				col_uom,
				is_display,
				col_data_type,
				col_data_len
			FROM [ems_shared].[mas].[module_columns_info] WITH (NOLOCK)
			WHERE ref_module = 4
			  AND col_type = 'T' 
			  AND is_display = 1
			   AND col_name <> 'm_r1'
			  AND col_name <> 'm_r2'
			  AND col_name <> 'm_r3'
			  AND col_name <> 'm_r4'
			  AND col_name <> 'm_r5'
			  AND col_name <> 'm_r6'
			  AND col_name <> 'm_r7'
			  AND col_name <> 'm_r8'
			  AND col_name <> 'm_ip7'
			  AND col_name <> 'm_ip6'
			  AND col_name <> 'm_ip8'
			  AND col_name <> 'm_ip4'
			  AND col_name <> 'm_ip5'
			  AND col_name <> 'm_rtd1';

			  
		
  --==================== Sensor Source Input Parameter  ==============================    
    
  Select ROW_NUMBER() Over(ORDER BY @module_id) as row_no,col_name,col_display_name,col_uom,is_display,col_data_type,col_data_len    
  into #@tblTmpMasterdata    
  From (    
  select  col_name,col_display_name,col_uom,is_display,col_data_type,col_data_len     
      
  from  #TempModuleColumns with(nolock)     
  union all    
  Select 'received_on'as col_name,'Received On','',1,'varchar','50'    
        
  ) As FinalData     
    
  --- ===================  Transaction Data =============================    
    
  Select top 1 * into #@tblTmpTransdata from trans.meter_data_io with(nolock) Where ref_gateway = @ref_gateway Order by received_on Desc  
  Select top 1 * into #@tblTmpTransdata1 from trans.meter_data_mio with(nolock) Where ref_gateway = @ref_gateway Order by received_on Desc  


  
    -- ALTER TABLE #@tblTmpTransdata
    --DROP COLUMN [m_r1];
--	Select * from #@tblTmpMasterdata; 
	  UPDATE #@tblTmpMasterdata
				SET col_display_name =
				CASE 
                        WHEN col_name = 'm_rtd1' THEN 'Cabin Temperature'
                        WHEN col_name = 'm_rtd2' THEN 'Ambient Temperature'
                        ELSE col_display_name 
                    END
            WHERE col_name IN ('m_rtd1', 'm_rtd2');

Declare @SetQuery nvarchar(max) ='',@SetUnpivot nvarchar(1024)=' From #@tblTmpTransdata) Trans UNPIVOT (trans_col_value for trans_col_name IN(' ,    
@CntRow int = 0, @LopVal int  = 1, @TransConCatColName nvarchar(max)='', @GetConCatColName nvarchar(max)='';    
    
Select @CntRow = COUNT(*) From #@tblTmpMasterdata    
    
    
 -- Select * from #@tblTmpMasterdata;    
    
  --Select * from #@tblTmpTransdata;    
    
Create Table #@tblTmpUnPvtColdata    
(    
  RowId int identity(1,1),    
  trans_col_name varchar(256),    
  trans_col_value varchar(50)    
)    

--Select trans_col_name, Convert(varchar(50),trans_col_value) From (Select CAST(ISNULL(moule_id,0) As varhcar(50)) As moule_id,CAST(ISNULL(module_status,0) As varhcar(50)) As module_status,CAST(ISNULL(m_rtd1,0) As varhcar(50)) As m_rtd1,CAST(ISNULL(m_rtd2,0) As varhcar(50)) As m_rtd2,CAST(ISNULL(m_rtd3,0) As varhcar(50)) As m_rtd3,CAST(ISNULL(m_rtd4,0) As varhcar(50)) As m_rtd4,CAST(ISNULL(m_batt_volt1,0) As varhcar(50)) As m_batt_volt1,CAST(ISNULL(m_batt_volt2,0) As varhcar(50)) As m_batt_volt2,CAST(ISNULL(m_rtd1_status,0) As varhcar(50)) As m_rtd1_status,CAST(ISNULL(m_rtd2_status,0) As varhcar(50)) As m_rtd2_status,CAST(ISNULL(m_rtd3_status,0) As varhcar(50)) As m_rtd3_status,CAST(ISNULL(m_rtd4_status,0) As varhcar(50)) As m_rtd4_status,CAST(ISNULL(m_rtd1_range,0) As varhcar(50)) As m_rtd1_range,CAST(ISNULL(m_rtd2_range,0) As varhcar(50)) As m_rtd2_range,CAST(ISNULL(m_rtd3_range,0) As varhcar(50)) As m_rtd3_range,CAST(ISNULL(m_rtd4_range,0) As varhcar(50)) As m_rtd4_range,CAST(ISNULL(m_ip1,0) As varhcar(50)) As m_ip1,CAST(ISNULL(m_ip2,0) As varhcar(50)) As m_ip2,CAST(ISNULL(m_ip3,0) As varhcar(50)) As m_ip3,CAST(ISNULL(m_ip4,0) As varhcar(50)) As m_ip4,CAST(ISNULL(m_ip5,0) As varhcar(50)) As m_ip5,CAST(ISNULL(m_ip6,0) As varhcar(50)) As m_ip6,CAST(ISNULL(m_ip7,0) As varhcar(50)) As m_ip7,CAST(ISNULL(m_ip8,0) As varchar(50)) As m_ip8,CAST(ISNULL(m_r1,0) As varchar(50)) As m_r1,CAST(ISNULL(m_r2,0) As varchar(50)) As m_r2,CAST(ISNULL(m_r3,0) As varchar(50)) As m_r3,CAST(ISNULL(m_r4,0) As varchar(50)) As m_r4,CAST(ISNULL(m_r5,0) As varchar(50)) As m_r5,CAST(ISNULL(m_r6,0) As varchar(50)) As m_r6,CAST(ISNULL(m_r7,0) As varchar(50)) As m_r7,CAST(ISNULL(m_r8,0) As varchar(50)) As m_r8,CAST(ISNULL(received_on,0) As varchar(50)) As received_on From #@tblTmpTransdata) Trans UNPIVOT (trans_col_value for trans_col_name IN(moule_id,module_status,m_rtd1,m_rtd2,m_rtd3,m_rtd4,m_batt_volt1,m_batt_volt2,m_rtd1_status,m_rtd2_status,m_rtd3_status,m_rtd4_status,m_rtd1_range,m_rtd2_range,m_rtd3_range,m_rtd4_range,m_ip1,m_ip2,m_ip3,m_ip4,m_ip5,m_ip6,m_ip7,m_ip8,m_r1,m_r2,m_r3,m_r4,m_r5,m_r6,m_r7,m_r8,received_on)) As unpvt
    
Select @SetQuery = ' Insert Into #@tblTmpUnPvtColdata(trans_col_name,trans_col_value)     
Select trans_col_name, Convert(varchar(50),trans_col_value) From (Select ';    
    
While(@LopVal <=  @CntRow)    
Begin    
        
 Declare @Col_Name varchar(256) ='', @Col_Value varchar(50)='',@col_data_type varchar(50)='',@col_data_len varchar(50);    
    
 Select @Col_Name = [col_name], @col_data_type = [col_data_type], @col_data_len = Convert(varchar,col_data_len) From #@tblTmpMasterdata Where row_no = @LopVal;     
    
    Select @TransConCatColName +=  'CAST(ISNULL(' + @Col_Name + ',0) As ' + @col_data_type +'('+ @col_data_len +')) As '+ @Col_Name + Case When @Col_Name = 'received_on' Then '' Else ',' End;    
    
 Set @GetConCatColName += @Col_Name + Case When @Col_Name = 'received_on' Then '' Else ',' End ;    
    
 Set @LopVal = @LopVal + 1;    
    
End    
     
Set @SetQuery = @SetQuery + @TransConCatColName + @SetUnpivot + @GetConCatColName;    
    
Set @SetQuery = @SetQuery + ')) As unpvt';     
    
    
--Print @SetQuery    
    
EXEC (@SetQuery)    
    
UPDATE tup
SET tup.trans_col_value = CASE 
    WHEN tup.trans_col_name = 'm_ip7' THEN td1.m_ip7
    WHEN tup.trans_col_name = 'm_ip8' THEN td1.m_ip8
    --ELSE tup.trans_col_value
END
FROM #@tblTmpUnPvtColdata tup 
INNER JOIN #@tblTmpTransdata1 td1 
    ON tup.trans_col_name IN ('m_ip7', 'm_ip8');



 --Select * from #@tblTmpUnPvtColdata;   
 /*   
Select top 1 s_no as row_no,'m_rtd1_hd' as [col_name], 'Humidity' as [col_display_name],  
CAST(Isnull(m_rtd1,0) As varchar(64))  as col_value,  
'%' as [col_uom],'m_rtd1_hd' as [trans_col_name]   
into #@tblTmpTransMioata  
from trans.meter_data_mio   
order by s_no desc  
   */
--Select * 
update tmp set tmp.trans_col_value = mtdt.value
from #@tblTmpUnPvtColdata as tmp
inner join
(SELECT col_name, j.id, j.value
FROM [ems_shared].mas.module_columns_info
CROSS APPLY OPENJSON(json_data)
WITH (
    id INT '$.id',
    value VARCHAR(10) '$.value'
) AS j
where ref_module = @module_id) as mtdt on tmp.trans_col_name = mtdt.col_name and tmp.trans_col_name not in ('m_ip7','m_ip8')
where convert(varchar,mtdt.id) = convert(varchar,tmp.trans_col_value)

update tmp set tmp.trans_col_value = mtdt.value
from #@tblTmpUnPvtColdata as tmp
inner join
(SELECT col_name, j.id, j.value
FROM [ems_shared].mas.module_columns_info
CROSS APPLY OPENJSON(json_data)
WITH (
    id INT '$.id',
    value VARCHAR(10) '$.value'
) AS j
where ref_module = 6) as mtdt on tmp.trans_col_name = mtdt.col_name and tmp.trans_col_name  in ('m_ip7','m_ip8') and tmp.trans_col_name  not in ('m_rtd1','m_ip1','m_ip2','m_ip3')
where convert(varchar,mtdt.id) = convert(varchar,tmp.trans_col_value)

Select mst.row_no,mst.col_name, mst.col_display_name,     
Case When lower(mst.col_name) = 'received_on' Then Convert(varchar(20),CAST(upvt.trans_col_value As datetime),120)    
Else CAST(upvt.trans_col_value As varchar(64)) End As col_value,    
mst.col_uom,upvt.trans_col_name    
from #@tblTmpMasterdata as mst with(nolock)    
Inner Join #@tblTmpUnPvtColdata as upvt with(nolock)     
On mst.[col_name] = upvt.trans_col_name   
  
--Union All  
  
--Select row_no,col_name,col_display_name,col_value,col_uom,trans_col_name  
--From #@tblTmpTransMioata  
  
    
Drop Table #@tblTmpMasterdata;    
Drop Table #@tblTmpTransdata;    
Drop Table #@tblTmpUnPvtColdata;  
--Drop Table #@tblTmpTransMioata  
    
End  
