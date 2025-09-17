
-- Exec [trans].[usp_select_batterycharger_parameterdata] 12,12


CREATE PROCEDURE [trans].[usp_select_batterycharger_parameterdata]
(
  @site_id  int = 0,
  @module_id int = 0
)
As
Begin

DECLARE @tblTmpMasterdata VARCHAR(50), @tblTmpTransdata  VARCHAR(50),@tblTmpTransColdata  VARCHAR(50),@tblTmpUnPvtColdata  VARCHAR(50),@received_on datetime;
	
	Declare @ref_gateway int =0,@genset_battery_type_id int =0;
	Select  @ref_gateway=ref_gateway,@genset_battery_type_id = genset_battery_type_id from [ems_shared].[mas].[site_info] where site_id=@site_id;

    Select @tblTmpMasterdata='tblTmpParamdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))  
	Select @tblTmpTransdata='tblTmpTransdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))  	
	Select @tblTmpUnPvtColdata='tblTmpUnPvtColdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))


	IF (@site_id IS NOT NULL AND @module_id IS NOT NULL)
	BEGIN
		IF (@module_id = 12)
		BEGIN
			 Select ROW_NUMBER() Over(ORDER BY @module_id) as row_no,col_name,col_display_name,col_uom,is_display,col_data_type,col_data_len,col_position
	 into #@tblTmpMasterdata
	 From (
		select  col_name,col_display_name,col_uom,is_display,col_data_type,col_data_len,col_position
		
		from  [ems_shared].[mas].[module_columns_info] with(nolock) 
		where ref_module=@module_id and col_type='T' and is_display=1 
		union all
		 Select 'received_on'as col_name,'Received On','',1,'varchar','50', '100' 
				
		) As FinalData 
		
		--select * from #@tblTmpMasterdata
		--- ===================  Transaction Data =============================
	
		Select top 1 * into #@tblTmpTransdata from trans.meter_data_BTCharger with(nolock) Where ref_gateway = @ref_gateway Order by received_on Desc
	
	 -- select * from #@tblTmpTransdata

		Declare @SetQuery nvarchar(max) ='',@SetUnpivot nvarchar(1024)=' From #@tblTmpTransdata) Trans UNPIVOT (trans_col_value for trans_col_name IN(' ,    
		@CntRow int = 0, @LopVal int  = 1, @TransConCatColName nvarchar(max)='', @GetConCatColName nvarchar(max)='';    
    
		Select @CntRow = COUNT(*) From #@tblTmpMasterdata    
   
		  --Select * from #@tblTmpMasterdata;    
    
		--  Select * from #@tblTmpTransdata;    
    
		Create Table #@tblTmpUnPvtColdata    
		(    
		  RowId int identity(1,1),    
		  trans_col_name varchar(256),    
		  trans_col_value varchar(50),   
		)    

	    
		Select @SetQuery = ' Insert Into #@tblTmpUnPvtColdata(trans_col_name,trans_col_value)     
		Select trans_col_name, Convert(varchar(50),trans_col_value) From (Select ';    
    
	    print @SetQuery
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
       
	 
	 	IF EXISTS(SELECT 1 FROM #@tblTmpTransdata)
		BEGIN
			DECLARE @battery_voltage DECIMAL(18,2);
				SELECT @battery_voltage = battery_voltage FROM #@tblTmpTransdata;
				-- Insert column metadata (unchanged)
				INSERT INTO #@tblTmpMasterdata (
					row_no, col_name, col_display_name, col_uom, is_display, col_data_type, col_data_len, col_position
				)
				VALUES (
					(SELECT ISNULL(MAX(row_no), 0) + 1 FROM #@tblTmpMasterdata),
					'battery_health_status', 'Battery Health Status', 'NA', 0, 'varchar', '10', '0'
				);
 
				-- Determine healthy voltage based on battery type
				DECLARE @healthy_voltage FLOAT;
 
				IF @genset_battery_type_id = 12
					SET @healthy_voltage = 10.8;
				ELSE IF @genset_battery_type_id = 24
					SET @healthy_voltage = 21.6;
 
				IF @genset_battery_type_id IN (12, 24)
				BEGIN
					INSERT INTO #@tblTmpUnPvtColdata (trans_col_name, trans_col_value)
					VALUES (
						'battery_health_status',
						CASE 
							WHEN @battery_voltage <= @healthy_voltage THEN 'Not Healthy'
							ELSE 'Healthy'
						END
					);
				END
 
				-- Always insert 'genset_battery_lost' with default value 'Normal'
				INSERT INTO #@tblTmpUnPvtColdata (trans_col_name, trans_col_value)
				VALUES ('genset_battery_lost', 'Normal');
 
				INSERT INTO #@tblTmpMasterdata (row_no, col_name, col_display_name, col_uom, is_display, col_data_type, col_data_len, col_position)
				VALUES (
					(SELECT ISNULL(MAX(row_no), 0) + 1 FROM #@tblTmpMasterdata),
					'genset_battery_lost', 'Genset Battery Lost', 'NA', 0, 'varchar', '10', '6'
				);
		
		END
 

			-- If battery voltage <= 0, check last 3 entries for 0.0 to override as 'Active'
			IF (@battery_voltage <= 0.0)
			BEGIN
				IF (
					SELECT COUNT(*) 
					FROM (
						SELECT TOP 3 Battery_Voltage
						FROM [ems_advance].[trans].[meter_data_BTCharger] WITH(NOLOCK)
						WHERE ref_gateway = @ref_gateway
						ORDER BY received_on DESC
					) AS t
					WHERE t.Battery_Voltage = 0.0
				) = 3
				BEGIN
					-- Update the inserted value to 'Active'
					UPDATE #@tblTmpUnPvtColdata
					SET trans_col_value = 'Active'
					WHERE trans_col_name = 'genset_battery_lost';
				END
			END
	
	
				UPDATE tmp
			SET tmp.trans_col_value = mtdt.value
			FROM #@tblTmpUnPvtColdata AS tmp
			INNER JOIN (
				SELECT col_name, j.id, j.value
				FROM [ems_shared].mas.module_columns_info 
				CROSS APPLY OPENJSON(json_data)
				WITH (
					id INT '$.id',
					value VARCHAR(30) '$.value'
				) AS j
				WHERE ref_module = 12  
			) AS mtdt 
			ON tmp.trans_col_name = mtdt.col_name
			WHERE CONVERT(VARCHAR, mtdt.id) = CONVERT(VARCHAR, tmp.trans_col_value);

			 


		Select '1' as row_no,mst.col_name, mst.col_display_name,     
		Case When lower(mst.col_name) = 'received_on' Then Convert(varchar(20),CAST(upvt.trans_col_value As datetime),120)    
		Else CAST(upvt.trans_col_value As varchar(64)) End As col_value,    
		mst.col_uom,
		upvt.trans_col_name,mst.col_position,
		 CAST(1 AS bit) AS status,
		 'Success' AS message
		from #@tblTmpMasterdata as mst with(nolock)    
		Inner Join #@tblTmpUnPvtColdata as upvt with(nolock)     
		On mst.[col_name] = upvt.trans_col_name    
       ORDER BY CAST(col_position AS INT);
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
		--Drop Table #@tblTmpTransMioata  
    
		End  



