-- Exec [trans].[usp_select_gpio_data_secondary] 12,4
CREATE PROCEDURE [trans].[usp_select_gpio_data_secondary]    
(    
--Declare
  @site_id  int = 0,    
  @module_id int = 0    
)    
As    
Begin    
    
	IF (@site_id IS NOT NULL AND @module_id IS NOT NULL)
BEGIN
    IF (@module_id = 4)
    BEGIN
      
DECLARE @tblTmpMasterdata VARCHAR(50), @tblTmpTransdata  VARCHAR(50),@tblTmpTransMioata  VARCHAR(50),@tblTmpUnPvtColdata  VARCHAR(50)    
     
 Declare @ref_gateway int =0, @controller_code varchar(15);    
 Select  @ref_gateway=ref_gateway from [ems_shared].[mas].[site_info] WITH(NOLOCK) where site_id=@site_id; 
 
 Select @controller_code = controller_code From [ems_shared].[exi_mas].[site_controller_info] where ref_site = @site_id and cabin_type = 'Cabin B' and is_deleted = 0;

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
			col_data_len NVARCHAR(50),
			col_position NVARCHAR(50)
			);

			INSERT INTO #TempModuleColumns (col_name, col_display_name, col_uom, is_display, col_data_type, col_data_len, col_position)
			SELECT 
				col_name,
				col_display_name,
				col_uom,
				is_display,
				col_data_type,
				col_data_len,
				col_position
			FROM [ems_shared].[mas].[module_columns_info] WITH (NOLOCK)
			WHERE 
			(ref_module = 4 AND col_type = 'T' AND col_name IN ('m_rtd1')) OR
			(ref_module = 6 AND col_type = 'T' AND is_display = 1 AND col_name IN ('m_ip7', 'm_ip8'));

		

		INSERT INTO #TempModuleColumns (col_name, col_display_name, col_uom, is_display, col_data_type, col_data_len, col_position)
			SELECT 
				col_name,
				col_display_name,
				col_uom,
				is_display,
				col_data_type,
				col_data_len,
				col_position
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
    
  Select ROW_NUMBER() Over(ORDER BY @module_id) as row_no,col_name,col_display_name,col_uom,is_display,col_data_type,col_data_len, col_position   
  into #@tblTmpMasterdata    
  From (    
  select  col_name,col_display_name,col_uom,is_display,col_data_type,col_data_len,col_position     
      
  from  #TempModuleColumns with(nolock)     
  union all    
  Select 'received_on'as col_name,'Received On','',1,'varchar','50' , '100'   
        
  ) As FinalData     
    
  --- ===================  Transaction Data =============================    
    
  Select top 1 * into #@tblTmpTransdata from [trans].[gpio_data_secondary]  WITH(NOLOCK) Where ref_gateway = @ref_gateway Order by received_on Desc  
  Select top 1 * into #@tblTmpTransdata1 from [trans].[gpio_data_primary] WITH(NOLOCK) Where ref_gateway = @ref_gateway Order by received_on Desc  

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
    
Create Table #@tblTmpUnPvtColdata    
(    
  RowId int identity(1,1),    
  trans_col_name varchar(256),    
  trans_col_value varchar(50)    
)    
    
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
    
    
    
EXEC (@SetQuery)    

IF EXISTS(SELECT 'X' FROM #@tblTmpUnPvtColdata)
	BEGIN
		IF @controller_code is not null
		BEGIN
			DECLARE @MFR_Status INT,@AOL_Status INT, @MFR_status_text VARCHAR(5) = '', @AOL_status_text VARCHAR(5) = '';

			WITH RankedAlarms AS (
				SELECT alarm_id, is_resolved,
					   ROW_NUMBER() OVER (PARTITION BY alarm_id ORDER BY received_on DESC) AS rn
				FROM [ems_basic].[exi_trans].[exi_sys_traps_info] WITH(NOLOCK)
				WHERE alarm_id IN (1, 7) AND site_id = @site_id and controller_code =  @controller_code
			)
			SELECT 
				@MFR_Status = ISNULL(MAX(CASE WHEN alarm_id = 1 AND rn = 1 THEN is_resolved END), 1),
				@AOL_Status = ISNULL(MAX(CASE WHEN alarm_id = 7 AND rn = 1 THEN is_resolved END), 1)
			FROM RankedAlarms;

			SET @MFR_status_text = CASE WHEN @MFR_Status = 0 THEN 'ON' ELSE 'OFF' END;
			SET @AOL_status_text = CASE WHEN @AOL_Status = 0 THEN 'ON' ELSE 'OFF' END;
			INSERT INTO #@tblTmpUnPvtColdata (trans_col_name, trans_col_value)
			VALUES ('mfr', ISNULL(@MFR_status_text, '')),
					('aol', ISNULL(@AOL_status_text, ''));

			INSERT INTO #@tblTmpMasterdata (
				row_no, col_name, col_display_name, col_uom, is_display, col_data_type, col_data_len,col_position
			)
			VALUES (
				(SELECT ISNULL(MAX(row_no), 0) + 1 FROM #@tblTmpMasterdata),
				'mfr', 'MFR', 'NA', 1, 'varchar', '10','23'
			),
			(
				(SELECT ISNULL(MAX(row_no), 0) + 2 FROM #@tblTmpMasterdata),
				'aol', 'AOL', 'NA', 1, 'varchar', '10','24'
			);

		END
		
	END

    
UPDATE tup
SET tup.trans_col_value = CASE 
    WHEN tup.trans_col_name = 'm_ip7' THEN td1.m_ip7
    WHEN tup.trans_col_name = 'm_ip8' THEN td1.m_ip8

END
FROM #@tblTmpUnPvtColdata tup 
INNER JOIN #@tblTmpTransdata1 td1 
    ON tup.trans_col_name IN ('m_ip7', 'm_ip8');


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
mst.col_uom,upvt.trans_col_name, mst.col_position 
from #@tblTmpMasterdata as mst with(nolock)    
Inner Join #@tblTmpUnPvtColdata as upvt with(nolock)     
On mst.[col_name] = upvt.trans_col_name   
   ORDER BY  row_no;
  
    
Drop Table #@tblTmpMasterdata;    
Drop Table #@tblTmpTransdata;    
Drop Table #@tblTmpUnPvtColdata;  
--Drop Table #@tblTmpTransMioata  
    END
END

    
End  
