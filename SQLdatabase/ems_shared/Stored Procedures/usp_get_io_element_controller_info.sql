-- exec [mas].[usp_get_io_element_controller_info] 12,1
CREATE PROCEDURE  [mas].[usp_get_io_element_controller_info]    
(    
	@site_id int = 0,
	@user_id int = 0
)    
as    
BEGIN    

 DECLARE @tblTmpSiteElemt VARCHAR(50), @tblFinalData VARCHAR(50);
  
  Select @tblTmpSiteElemt='tblTmpSiteElemt' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))    
  
  
DROP TABLE IF EXISTS #@tblTmpSiteElemt;  

	Declare @tblTempRecord Table(  
	row_no int identity(1,1),  
	site_id int Null,
	site_code varchar(64) Null,
	ref_site_elmt_ctrlr_type_id int Null,
	operate_mode_id int Null,
	col_names varchar(64),  
	col_value varchar(8),  
	mod_column_id int,  
	col_display_name varchar(64),  
	is_display bit,	
	start_datetime datetime null,
	end_datetime datetime null,
	start_minval decimal(18,2) null,
	end_maxval decimal(18,2) null
)  

Select top 1 * into #@tblTmpSiteElemt
from [ems_advance].trans.meter_data_io with (nolock)
where Convert(date,received_on) = convert(date,getdate())
and site_id = @site_id
order by received_on desc;

--DECLARE @NA_Aircon_Ids TABLE (ref_aircon_id INT);

--INSERT INTO @NA_Aircon_Ids (ref_aircon_id)
--SELECT ref_site_elmt_ctrlr_type_id
--FROM [ems_shared].[mas].[site_aircon_map_info] with (nolock)
--WHERE ref_site_id = @site_id AND aircon_working_type = 'NA' and aircon_working_type <> 'io1';
 
Insert Into @tblTempRecord (col_names,col_value,site_id,site_code)  
SELECT u1.ColumnName, u1.ColumnValue,t1.site_id,t1.site_code
FROM #@tblTmpSiteElemt as t1   
CROSS APPLY ( VALUES   
('m_r1',t1.m_r1),  
('m_r2',t1.m_r2),  
('m_r3',t1.m_r3),  
('m_r4',t1.m_r4),  
('m_r5',t1.m_r5),  
('m_r6',t1.m_r6),  
('m_r7',t1.m_r7),  
('m_r8',t1.m_r8)  
) AS u1 (ColumnName, ColumnValue); 
   

update tmp1 set tmp1.mod_column_id = mtmc.mod_column_id,
tmp1.col_display_name=mtmc.col_display_name,tmp1.is_display=mtmc.is_display
from @tblTempRecord as tmp1 
inner join mas.module_columns_info as mtmc 
on tmp1.col_names = mtmc.col_name 
where mtmc.ref_module = 4;  

update tmp1 set tmp1.operate_mode_id =msto.operate_mode_id, 
tmp1.ref_site_elmt_ctrlr_type_id = msto.ref_site_elmt_ctrlr_type_id
from @tblTempRecord as tmp1 
inner join mas.site_element_control_operate_mode as msto 
on tmp1.[site_id] = msto.[site_id] 
where msto.is_deleted = 0 and tmp1.mod_column_id = msto.mod_column_id;

--select * from mas.site_element_control_operate_mode where site_id = 8

update tmp1 set tmp1.start_datetime = msecs.start_datetime,tmp1.end_datetime = msecs.end_datetime,
tmp1.start_minval = msecs.start_minval, tmp1.end_maxval = msecs.end_maxval
from @tblTempRecord as tmp1 
inner join mas.site_element_control_scheduler as msecs 
on tmp1.[site_id] = msecs.[site_id] 
where msecs.is_deleted = 0 and tmp1.mod_column_id = msecs.mod_column_id; 

select row_no,site_id,site_code, Isnull(operate_mode_id,0) as operate_mode_id,
isnull(ref_site_elmt_ctrlr_type_id,0) as ref_site_elmt_ctrlr_type_id,
col_names, col_value,  mod_column_id,
col_display_name, is_display, 
start_datetime,end_datetime,
start_minval,end_maxval INTO #@tblFinalData from @tblTempRecord;  


-- select * from @tblTempRecord;
--  UPDATE #@tblFinalData
--SET is_display = 0
--WHERE ref_site_elmt_ctrlr_type_id IN (SELECT ref_aircon_id FROM @NA_Aircon_Ids);
--Select * from #@tblFinalData as tmp
--inner  join [mas].[site_aircon_map_info] as sami with(nolock) on sami.ref_site_id = tmp.site_id
--WHERE sami.ref_site_id = @site_id and elmnt_ctrl_type = 'io1';

 -- Select * from [mas].[site_aircon_map_info] WHERE ref_site_id = 8 and elmnt_ctrl_type = 'io2'

SELECT 
            tmp.row_no,
            tmp.site_id,
            tmp.site_code,
            tmp.operate_mode_id,
            tmp.ref_site_elmt_ctrlr_type_id,
            tmp.col_names,
            tmp.col_value,
            tmp.mod_column_id,
            tmp.col_display_name,
			CAST(
				CASE 
					WHEN info.aircon_condition = 'B' THEN 0
					ELSE tmp.is_display
				END AS BIT
			) AS is_display,
            tmp.start_datetime,
            tmp.end_datetime,
            tmp.start_minval,
            tmp.end_maxval,
            CASE 
                WHEN info.aircon_condition = 'G' THEN ''
                WHEN info.aircon_condition = 'B' THEN ''
                WHEN info.aircon_condition = 'NA' THEN 'Not Available'
                ELSE NULL
            END AS aircon_working_type
        FROM #@tblFinalData AS tmp
        LEFT JOIN [ems_aircon].[mas].[aircon_config] AS info
            ON tmp.site_id = info.ref_site_id     
			 AND tmp.ref_site_elmt_ctrlr_type_id = info.ref_site_elmt_ctrlr_type_id  and info.elmnt_ctrl_type = 'io2'
        WHERE info.ref_site_id = @site_id and info.aircon_condition IN ('G', 'B', 'NA') OR info.ref_site_elmt_ctrlr_type_id IS NULL


END      
  

