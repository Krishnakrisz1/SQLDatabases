
-- Exec [trans].[usp_select_ac_meter_grid_parameterdata] 12,3,20
CREATE PROCEDURE [trans].[usp_select_ac_meter_grid_parameterdata]
(
  @site_id  int = 0,
  @module_id int = 0,
  @slave_id int = 0
)
As
Begin

IF (@site_id IS NOT NULL AND @module_id IS NOT NULL)
BEGIN
    IF (@module_id = 3)
    BEGIN
      DECLARE @tblTmpMasterdata VARCHAR(50), @tblTmpTransdata VARCHAR(50),@tblTmpTransColdata  VARCHAR(50),@tblTmpUnPvtColdata  VARCHAR(50),@resultData VARCHAR(255);
		
	Declare @ref_gateway int =0, @SlaveId1 nvarchar(max), @SlaveId int, @aircon_missing_status NVARCHAR(100), @#RankedAlarms varchar(50);
	Select  @ref_gateway=ref_gateway from [ems_shared].[mas].[site_info] where site_id=@site_id;

	SET @SlaveId1 = 
    CASE 
	    when @slave_id = 20 THEN '20,42,21,43'
        WHEN @slave_id = 21 THEN '21,43'
        WHEN @slave_id = 22 THEN '22,44'
        WHEN @slave_id = 23 THEN '23,45'
        WHEN @slave_id = 24 THEN '24,46'
        WHEN @slave_id = 25 THEN '25,47'
        WHEN @slave_id = 26 THEN '26,48'
        WHEN @slave_id = 27 THEN '27,49'
        WHEN @slave_id = 28 THEN '28,50'
        WHEN @slave_id = 29 THEN '29,51'
        ELSE ''  -- You can set a default value if needed
    END;

	DECLARE @AirconAlarmMap TABLE (
		slave_id INT,
		alarm_id_faulty INT,
		alarm_id_missing INT,
		cabin_type VARCHAR(50)
	);
	

	INSERT INTO @AirconAlarmMap(slave_id, alarm_id_faulty, alarm_id_missing, cabin_type)
	VALUES
	(22, 42, 43, 'Cabin A'),
	(23, 44, 46, 'Cabin A'),
	(24, 47, 48, 'Cabin A'),
	(25, 49, 50, 'Cabin A'),
	(26, 42, 43, 'Cabin B'),
	(27, 44, 46, 'Cabin B'),
	(28, 47, 48, 'Cabin B'),
	(29, 49, 50, 'Cabin B');
	
	

    Select @tblTmpMasterdata='tblTmpParamdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))  
	Select @tblTmpTransdata='tblTmpTransdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))  	
	Select @tblTmpUnPvtColdata='tblTmpUnPvtColdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))


	Select top 1 * into #@tblTmpTransdata from trans.meter_data_piu with(nolock) 
	WHERE ref_gateway = @ref_gateway
  AND (
        slave_ID IN (SELECT value FROM STRING_SPLIT(@SlaveId1, ','))
        OR modbus_timer IN (SELECT value FROM STRING_SPLIT(@SlaveId1, ','))
      )

     AND (
        -- Case 1: @slave_id = 20 → allow 20/42 (any status), but 21/43 only if status = 2
        (@slave_id = 20 AND (
            (slave_ID IN (20,42) OR modbus_timer IN (20,42))  -- 20/42: no status check
            OR 
            ((slave_ID IN (21,43) OR modbus_timer IN (21,43)) AND ISNULL(Eb_Dg_running_status, 0) = 2)  -- 21/43: require status = 2
        ))
        -- Case 2: @slave_id = 21 → only allow 21/43 if status = 1
        OR (@slave_id = 21 AND ISNULL(Eb_Dg_running_status, 0) = 1)
        -- Case 3: All other @slave_id values → no Eb_Dg_running_status restriction
        OR (@slave_id NOT IN (20, 21))
      )
  --AND (
  --      (@slave_id = 20 AND Eb_Dg_running_status = 2)  -- Only status 2 for slave 20
  --      OR 
  --      (@slave_id = 21 AND Eb_Dg_running_status = 1)  -- Only status 1 for slave 21
  --      OR 
  --      (@slave_id NOT IN (20, 21))                     -- Others: no restriction
  --    )
ORDER BY received_on DESC;
	
-- DEBUG: See what was fetched
-- SELECT @slave_id AS Input_SlaveID, slave_ID, modbus_timer, Eb_Dg_running_status, received_on FROM #@tblTmpTransdata;
	SELECT @SlaveId = 
		CASE 
			WHEN slave_ID = 0 THEN modbus_timer 
			ELSE slave_ID 
		END
	FROM #@tblTmpTransdata;

	CREATE TABLE #TempModuleColumns (
			col_name NVARCHAR(255),
			col_display_name NVARCHAR(255),
			col_uom NVARCHAR(255),
			is_display INT,
			col_data_type NVARCHAR(50),
			col_data_len NVARCHAR(50),
			col_position NVARCHAR(50)
			);

DECLARE @m_rv DECIMAL(10, 2), @m_yv DECIMAL(10, 2), @m_bv DECIMAL(10, 2),@is_single_phase BIT = 0,@is_three_phase BIT = 0;

SELECT 
    @m_rv = CAST(ISNULL(m_rv, 0.0) AS DECIMAL(10, 2)),
    @m_yv = CAST(ISNULL(m_yv, 0.0) AS DECIMAL(10, 2)),
    @m_bv = CAST(ISNULL(m_bv, 0.0) AS DECIMAL(10, 2))
FROM #@tblTmpTransdata;

IF (@m_rv = 0.0 AND @m_yv > 0.0 AND @m_bv = 0.0)
BEGIN
    SET @is_single_phase = 1;
END
ELSE IF(@m_rv > 0.0 AND @m_yv > 0.0 AND @m_bv > 0.0)

BEGIN
	SET @is_three_phase = 1
END


IF (@is_single_phase = 1)
BEGIN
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
			WHERE ref_module = 3 AND col_type = 'T' AND is_display = 1
			AND col_name <> 'm_rv'
			AND col_name <> 'm_bv'
			AND col_name <> 'm_ri'
			AND col_name <> 'm_bi'
			AND col_name <> 'm_ry_v'
			AND col_name <> 'm_yb_v'
			AND col_name <> 'm_br_v'

		UPDATE #TempModuleColumns SET col_display_name = 
					CASE 
                        WHEN col_name = 'm_yv' THEN 'Voltage'
                        WHEN col_name = 'm_yi' THEN 'Current'
                        ELSE col_display_name 
                    END
            WHERE col_name IN ('m_yv', 'm_yi');
END
ELSE
BEGIN
	INSERT INTO #TempModuleColumns (col_name, col_display_name, col_uom, is_display, col_data_type, col_data_len,col_position)
		SELECT 
			col_name,
			col_display_name,
			col_uom,
			is_display,
			col_data_type,
			col_data_len,
			col_position
		FROM [ems_shared].[mas].[module_columns_info] WITH (NOLOCK)
		WHERE ref_module = 3 and col_type = 'T' and is_display = 1

END

			
-- Get Eb_Dg_running_status from the latest record
DECLARE @Eb_Dg_running_status INT;
SELECT TOP 1 @Eb_Dg_running_status = CAST(Eb_Dg_running_status AS INT)
FROM #@tblTmpTransdata;
--SELECT * FROM #TempModuleColumns;
-- Now adjust is_display for m_eb_kwh, m_eb_run_hr, m_dg_kwh, m_dg_run_hr based on conditions
UPDATE #TempModuleColumns
SET is_display = CASE
    -- When slave_id = 21 and Eb_Dg_running_status = 1 → show EB, hide DG
    WHEN @slave_id = 21 AND @Eb_Dg_running_status = 1 THEN
        CASE 
            WHEN col_name IN ('m_eb_kwh', 'm_eb_run_hr') THEN 1
            WHEN col_name IN ('m_dg_kwh', 'm_dg_run_hr') THEN 0
            ELSE is_display 
        END
    -- When (slave_id = 21 and Eb_Dg_running_status = 2) OR slave_id = 20 → show DG, hide EB
    WHEN (@slave_id = 21 AND @Eb_Dg_running_status = 2) OR @slave_id = 20 THEN
        CASE 
            WHEN col_name IN ('m_dg_kwh', 'm_dg_run_hr') THEN 1
            WHEN col_name IN ('m_eb_kwh', 'm_eb_run_hr') THEN 0
            ELSE is_display 
        END
     WHEN @slave_id NOT IN (20, 21) THEN
        CASE 
            WHEN col_name IN ('m_dg_kwh', 'm_dg_run_hr') THEN 0
            ELSE is_display 
        END
    -- Otherwise, keep default
    ELSE is_display
END;
---SELECT * FROM #TempModuleColumns;
		--==================== EB Power Source Input Parameter  ==============================

	 Select ROW_NUMBER() Over(ORDER BY @module_id) as row_no,col_name,col_display_name,col_uom,is_display,col_data_type,col_data_len,col_position
	 into #@tblTmpMasterdata
	 From (
		select  col_name,col_display_name,col_uom,is_display,col_data_type,col_data_len,col_position     
		from  #TempModuleColumns with(nolock)  where is_display = 1
		union all
		Select 'received_on'as col_name,'Received On','',1,'varchar','50','100'
				
		) As FinalData 
		--select * from #@tblTmpMasterdata;
		--- ===================  Transaction Data =============================

		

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
	;
End
 
Set @SetQuery = @SetQuery + @TransConCatColName + @SetUnpivot + @GetConCatColName;

Set @SetQuery = @SetQuery + ')) As unpvt'; 


--Print @SetQuery

EXEC (@SetQuery);

-- Check if #@tblTmpUnPvtColdata is not empty before inserting ac meter type
-- Check if #@tblTmpUnPvtColdata is not empty before inserting ac meter type
IF EXISTS (SELECT 1 FROM #@tblTmpUnPvtColdata)
BEGIN
    SELECT alarm_id, is_resolved, cabin_type,
           ROW_NUMBER() OVER (PARTITION BY alarm_id, cabin_type ORDER BY received_on DESC) AS rn
    INTO #RankedAlarms
    FROM [ems_basic].[exi_trans].[exi_sys_traps_info] WITH(NOLOCK)
    WHERE alarm_id IN (42,43,44,46,47,48,49,50) AND site_id = @site_id;

    IF EXISTS (
        SELECT 1
        FROM @AirconAlarmMap aam
        JOIN #RankedAlarms ra ON ra.alarm_id = aam.alarm_id_faulty AND ra.cabin_type = aam.cabin_type AND ra.rn = 1 AND ra.is_resolved = 0
        WHERE aam.slave_id = @slave_id
    )
        SET @aircon_missing_status = 'Faulty (Unable to OFF)';
    ELSE IF EXISTS (
        SELECT 1
        FROM @AirconAlarmMap aam
        JOIN #RankedAlarms ra ON ra.alarm_id = aam.alarm_id_missing AND ra.cabin_type = aam.cabin_type AND ra.rn = 1 AND ra.is_resolved = 0
        WHERE aam.slave_id = @slave_id
    )
        SET @aircon_missing_status = 'Missing/Faulty (Unable to ON)';
    ELSE
        SET @aircon_missing_status = 'Normal';

    IF @slave_id BETWEEN 22 AND 29 AND @slave_id NOT IN (20,21)
    BEGIN
        DECLARE @aircon_status_value VARCHAR(5), @aircon_control INT, @aircon_control_text VARCHAR(10);

        SELECT @aircon_control = autocontrol
        FROM [ems_gpio].[mas].[site_cabin_info] WITH(NOLOCK)
        WHERE site_id = @site_id AND cabin_id = CASE WHEN @slave_id <= 25 THEN 1 ELSE 2 END;

        SET @aircon_control_text = CASE WHEN @aircon_control = 1 THEN 'Auto' ELSE 'Manual' END;

        -- Use the correct column name instead of m_yi below
        SELECT @aircon_status_value = 
            CASE 
                WHEN TRY_CAST(m_yi AS DECIMAL(10,2)) > 0 THEN 'ON'
                ELSE 'OFF'
            END
        FROM #@tblTmpTransdata;

        INSERT INTO #@tblTmpUnPvtColdata (trans_col_name, trans_col_value)
        VALUES ('aircon_control', @aircon_control_text),
               ('aircon_status', @aircon_status_value),
               ('aircon_missing', @aircon_missing_status);

        DECLARE @maxRowNo INT = ISNULL((SELECT MAX(row_no) FROM #@tblTmpMasterdata), 0);
        
        INSERT INTO #@tblTmpMasterdata 
            (row_no, col_name, col_display_name, col_uom, is_display, col_data_type, col_data_len, col_position)
        VALUES
            (@maxRowNo + 1, 'aircon_control', 'Aircon Control', '', 1, 'varchar', '10', '1'),
            (@maxRowNo + 2, 'aircon_status', 'Aircon Status', '', 1, 'varchar', '10', '0'),
            (@maxRowNo + 3, 'aircon_missing', 'Aircon Missing/Lost', '', 1, 'varchar', '10', '-1');
    END

    
END
INSERT INTO #@tblTmpUnPvtColdata (trans_col_name, trans_col_value)
    VALUES ('ac_meter_type', CASE WHEN @is_single_phase = 1 THEN 'Single Phase'
                                  WHEN @is_three_phase = 1 THEN 'Three Phase' ELSE '' END);
INSERT INTO #@tblTmpMasterdata (row_no, col_name, col_display_name, col_uom, is_display, col_data_type, col_data_len, col_position)
VALUES ((SELECT ISNULL(MAX(row_no), 0) + 1 FROM #@tblTmpMasterdata), 'ac_meter_type', 'Type', 'NA', 1, 'varchar', '50', '21');


--select * from #@tblTmpMasterdata
-- Update operation

UPDATE tmp
SET tmp.trans_col_value = mtdt.val
FROM #@tblTmpUnPvtColdata AS tmp
INNER JOIN (
    SELECT col_name, j.id, j.val
    FROM [ems_shared].mas.module_columns_info
    CROSS APPLY OPENJSON(json_data)
    WITH (
        id VARCHAR(10) '$.id',
        val VARCHAR(10) '$.value'
    ) AS j
    WHERE ref_module = 3
) AS mtdt
ON tmp.trans_col_name = mtdt.col_name 
WHERE CONVERT(VARCHAR, mtdt.id) = CONVERT(VARCHAR, tmp.trans_col_value);




-- Select query with case logic
SELECT 
    mst.row_no,
    mst.col_name,
    mst.col_display_name, 
    CASE 
        WHEN LOWER(mst.col_name) = 'received_on' THEN 
            CONVERT(VARCHAR(20), CAST(upvt.trans_col_value AS DATETIME), 120)
        WHEN LOWER(mst.col_name) = 'slave_id' AND CAST(trans_col_value AS DECIMAL) <>   CAST(@SlaveId AS DECIMAL) THEN 
             CAST(@SlaveId AS VARCHAR) 
       WHEN LOWER(mst.col_name) = 'slave_id' AND CAST(trans_col_value AS DECIMAL) =   CAST(@SlaveId AS DECIMAL) THEN 
			  REPLACE(CAST(@SlaveId AS VARCHAR), '.0', '') 
        WHEN LOWER(mst.col_name) = 'm_eb_run_hr' THEN 
            CONVERT(VARCHAR(20), FORMAT(ROUND(CAST(upvt.trans_col_value AS DECIMAL(10, 2)) / 3600.0, 2), 'N2'))
        WHEN LOWER(mst.col_name) = 'm_dg_run_hr' THEN 
            CONVERT(VARCHAR(20), FORMAT(ROUND(CAST(upvt.trans_col_value AS DECIMAL(10, 2)) / 3600.0, 2), 'N2'))
        ELSE 
            upvt.trans_col_value 
    END AS col_value,
    mst.col_uom,
    upvt.trans_col_name,
	mst.col_position,
     CAST(1 AS bit) AS status,
		 'Success' AS message
	--INTO #@resultData
FROM #@tblTmpMasterdata AS mst WITH (NOLOCK)
INNER JOIN #@tblTmpUnPvtColdata AS upvt WITH (NOLOCK) 
    ON mst.col_name = upvt.trans_col_name
ORDER BY CAST(col_position AS INT);


--select * from #@resultData order  by col_position;
-- Add this part for debugging the condition where slave_id matches 0.0:





Drop Table #@tblTmpMasterdata;
Drop Table #@tblTmpTransdata;
Drop Table #@tblTmpUnPvtColdata;
    END
    ELSE
		BEGIN
			SELECT CAST(0 AS bit) AS status ,'Invalid Input Parameters' AS message;
		END
END
ELSE
		BEGIN
			SELECT CAST(0 AS bit) AS status ,'Invalid Input Parameters' AS message;
		END



End;