-- exec [mas].[usp_get_gpio_primary_control_info] 12,116

CREATE PROCEDURE [mas].[usp_get_gpio_primary_control_info]
(
    @site_id INT = 0,
    @user_id INT = 0
)
AS
BEGIN
    SET NOCOUNT ON;
    
 BEGIN TRY
        BEGIN TRANSACTION;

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
	is_display bit
)  

Select top 1 * into #tblTmpSiteElemt
from [trans].[gpio_data_primary] with (nolock)
where Convert(date,received_on) = convert(date,getdate())
and site_id = @site_id
order by received_on desc;

Insert Into @tblTempRecord (col_names,col_value,site_id,site_code)  
SELECT u1.ColumnName, u1.ColumnValue,t1.site_id,t1.site_code
FROM #tblTmpSiteElemt as t1   
CROSS APPLY (VALUES
        ('m_r1', t1.m_r1),
        ('m_r2', t1.m_r2),
        ('m_r3', t1.m_r3),
        ('m_r4', t1.m_r4),
        ('m_r5', t1.m_r5),
        ('m_r6', t1.m_r6),
        ('m_r8', t1.m_r8)
) AS u1 (ColumnName, ColumnValue); 
   

update tmp1 set tmp1.mod_column_id = mtmc.mod_column_id,
tmp1.col_display_name=mtmc.col_display_name,tmp1.is_display=mtmc.is_display
from @tblTempRecord as tmp1 
inner join [ems_shared].[mas].[module_columns_info] as mtmc  with (nolock)
on tmp1.col_names = mtmc.col_name 
where mtmc.ref_module = 6;  

update tmp1 set tmp1.operate_mode_id =msto.operate_mode_id, 
tmp1.ref_site_elmt_ctrlr_type_id = msto.ref_site_elmt_ctrlr_type_id
from @tblTempRecord as tmp1 
inner join [mas].[site_gpio_control_operate_mode] as msto  with (nolock)
on tmp1.[site_id] = msto.[site_id] 
where msto.is_deleted = 0 and tmp1.mod_column_id = msto.mod_column_id;


select row_no,site_id,site_code, Isnull(operate_mode_id,0) as operate_mode_id,
isnull(ref_site_elmt_ctrlr_type_id,0) as ref_site_elmt_ctrlr_type_id,
col_names, col_value,  mod_column_id,
col_display_name, is_display INTO #@tblFinalData from @tblTempRecord;  


INSERT INTO #@tblFinalData (
    site_id, site_code, operate_mode_id, ref_site_elmt_ctrlr_type_id,
    col_names, col_value, mod_column_id, col_display_name, is_display
		)
		SELECT top 1
			t.site_id,
			t.site_code,
			0 AS operate_mode_id,
			0 AS ref_site_elmt_ctrlr_type_id,
			'gpio_live_status' AS col_names,              
			'' AS col_value,                  
			0 AS mod_column_id,                   
			'Gpio Live Status' AS col_display_name,    
			ISNULL(gpio_live_status, 1) AS is_display               
		FROM @tblTempRecord t 
		LEFT JOIN [ems_gpio].[mas].[site_cabin_info] sci  with (nolock)
			ON t.site_id = sci.site_id
			AND sci.site_id = @site_id 
			AND sci.cabin_id = 1     

			INSERT INTO #@tblFinalData (
    site_id, site_code, operate_mode_id, ref_site_elmt_ctrlr_type_id,
    col_names, col_value, mod_column_id, col_display_name, is_display
		)
		SELECT top 1
			t.site_id,
			t.site_code,
			0 AS operate_mode_id,
			0 AS ref_site_elmt_ctrlr_type_id,
			'gpio_temp' AS col_names,              
			ts.m_rtd1 AS col_value,                  
			0 AS mod_column_id,                   
			'Gpio Temperature' AS col_display_name,    
			1 AS is_display                   
		FROM @tblTempRecord t 
		LEFT JOIN #tblTmpSiteElemt ts  with (nolock)
			ON t.site_id = ts.site_id
			AND ts.site_id = @site_id 
	 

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
            CASE 
                WHEN info.aircon_condition = 'G' THEN ''
                WHEN info.aircon_condition = 'B' THEN ''
                WHEN info.aircon_condition = 'NA' THEN 'Not Available'
                ELSE NULL
            END AS aircon_working_type
        FROM #@tblFinalData AS tmp
        LEFT JOIN [mas].[site_aircon_info] AS info  with (nolock)
            ON tmp.site_id = info.ref_site_id     
			 AND tmp.ref_site_elmt_ctrlr_type_id = info.ref_site_elmt_ctrlr_type_id  and info.elmnt_ctrl_type = 'io1'
        WHERE info.ref_site_id = @site_id and info.aircon_condition IN ('G', 'B', 'NA') OR info.ref_site_elmt_ctrlr_type_id IS NULL


      COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH

END;
