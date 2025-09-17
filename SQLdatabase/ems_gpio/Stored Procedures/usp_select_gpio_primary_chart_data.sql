
-- Exec [trans].[usp_select_gpio_primary_chart_data] 12,6,'','',1
CREATE Procedure [trans].[usp_select_gpio_primary_chart_data]
(
   @site_id int =  0,
   @module_id int = 0,
   @p_fromdate date = '',
   @p_todate date = '',
   @p_month int = 0
)
As
Begin

		DECLARE @tblTmpMasterdata VARCHAR(50), @DataFound int = 0, @tmpmioData varchar(100);

		Select @tblTmpMasterdata='tblTmpParamdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))  
		
        Select  si.sensor_id  as sensorid,si.sensor_name as sensor,mci.col_name as paramname,mci.col_display_name 
		into #tblTmpMasterdata
		from  [ems_shared].mas.site_sensor_map_info as ssm with(nolock)
		LEFT JOIN [ems_shared].mas.sensor_info as si with(nolock) ON si.sensor_id=ssm.ref_sensor_id AND ssm.is_display=1 
		LEFT JOIN [ems_shared].mas.module_columns_info as mci with(nolock) ON mci.ref_module =ssm.ref_module_id
		where ref_module_id=@module_id and mci.is_display=1 AND SSM.ref_site = @site_id
		and mci.col_name LIKE 'm_rtd%' AND mci.col_name IS NOT NULL
		
	
	        DECLARE @P_COUNT INT=0;
			SELECT @P_COUNT = COUNT(*) FROM #tblTmpMasterdata;


	Declare @SetQuery nvarchar(max) = '', @ColToSelect nvarchar(max)='';

	IF (@P_COUNT>0) 
	BEGIN
		 
		 Set @DataFound = 1;

		SELECT @ColToSelect = STRING_AGG('Cast(Avg('+ Paramname +') as decimal(18,2)) As '+ Paramname, ',') FROM #tblTmpMasterdata where paramname IS NOT NULL AND sensor IS NOT NULL;


	  --sELECT * FROM ems_advance_dev.trans.meter_data_io WHERE received_on BETWEEN FROMDATRE and todate

	  -- Cast(Avg(m_rtd1) as decimal(18,2)),Cast(Avg(m_rtd2) as decimal(18,2)),Cast(Avg(m_rtd3) as decimal(18,2)),Cast(Avg(m_rtd4) as decimal(18,2))

			IF(ISNULL(@p_fromdate,'') !='' AND ISNULL(@p_todate,'')!='')
            BEGIN
                SET @SetQuery=CONCAT('SELECT '+ Convert(varchar,@P_COUNT)+' as rowaffect, CONVERT(date,received_on) as ''TransDate'' , ',@ColToSelect ,' FROM [trans].[gpio_data_primary]  WITH(NOLOCK) WHERE CAST(received_on as DATE) BETWEEN '''+ Convert(varchar,@p_fromdate,23) +''' AND  '''+ Convert(varchar,@p_todate,23)+''' GROUP BY CAST(received_on as DATE)');
            END;
            ELSE
            BEGIN
                SET @SetQuery=CONCAT('SELECT '+ Convert(varchar,@P_COUNT)+' as rowaffect, CONVERT(date,received_on) as ''TransDate'' , ',@ColToSelect ,' FROM [trans].[gpio_data_primary] WITH(NOLOCK) WHERE (Isnull( '+ convert(varchar,@p_month)+',0) = 0 OR MONTH(received_on)='+ Convert(varchar,@p_month)+') GROUP BY CAST(received_on as DATE)');               
            END;

	Print @SetQuery;
	  
	 
	 END;
	DECLARE @formatted_on DATETIME;

		-- Get the latest received_on datetime
		SELECT @formatted_on = MAX(received_on)
		FROM [trans].[gpio_data_primary]
		WHERE site_id = @site_id;

		-- Now fetch the 36-hour window data
		SELECT  
			4 AS rowaffect, 
			CONVERT(DATETIME, received_on) AS 'TransDate', 
			CAST(AVG(m_rtd1) AS DECIMAL(18,2)) AS Asm_rtd1,
			CAST(AVG(m_rtd2) AS DECIMAL(18,2)) AS Asm_rtd2
		INTO 
			#tmpmioData 
		FROM 
			[trans].[gpio_data_primary]
		WHERE 
			m_rtd3 = 0.0 
			AND site_id = @site_id 
			AND received_on >= DATEADD(HOUR, -36, @formatted_on)
		GROUP BY 
			CAST(received_on AS DATETIME)
		ORDER BY 
			received_on DESC;

	 

	 --If(@DataFound = 1)
	 -- --EXEC(@SetQuery);

	 SELECT * FROM #tmpmioData order by TransDate 
	 --Else
	 -- Select @DataFound as rowaffect,'no data found' as empty;

	  Drop table #tblTmpMasterdata;
	  drop table #tmpmioData;
End

		
