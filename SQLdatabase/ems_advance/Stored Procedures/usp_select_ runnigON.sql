--exec [trans].[usp_select_ runnigON] 6
---exec[trans].[usp_select_grid_parameterdata]6,3
---select * from [trans].[meter_data_bb]
--exec [trans].[usp_select_ runnigON]31

-- update  [trans].[meter_data_piu] Set received_on = getdate()
---update  [trans].[meter_data_dg] Set received_on = getdate()
---update  [trans].[meter_data_io] Set received_on = getdate()
---update [trans].[meter_data_bb] Set received_on = getdate()

CREATE PROCEDURE  [trans].[usp_select_ runnigON]
(
	@site_id int = 0		
)
as
BEGIN
-- update  [trans].[meter_data_piu] Set received_on = getdate()
---update  [trans].[meter_data_dg] Set received_on = getdate()
---update  [trans].[meter_data_io] Set received_on = getdate()
---update  [trans].[meter_data_dc] Set received_on = getdate()
-- select * from [trans].[meter_data_piu] Order by received_on desc

declare @P_EB int = 0, @P_bb int =0, @P_DC int = 0, @P_DG int = 0,@P_Sensor int = 0, @ref_gateway int = 0;

	Select  @ref_gateway=ref_gateway from [ems_shared].[mas].[site_info] where site_id=@site_id;







SET @P_EB = (SELECT  top 1 (CASE WHEN (((isnull(m_rv,0) > 0 OR isnull(m_yv,0) > 0 OR isnull(m_bv,0) > 0) AND 

             (isnull(m_ri,0) > 0 OR isnull(m_yi,0) > 0 OR isnull(m_bi,0) > 0)) AND Datediff(MINUTE,received_on,GETDATE()) <= 2) 
			
			THEN 1 ELSE  0 END) FROM [trans].[meter_data_piu]

			WHERE CAST(received_on AS DATE) = CAST(GETDATE() AS DATE) AND ref_gateway=@ref_gateway

			ORDER BY s_no desc);

SET @P_bb = (SELECT  top 1 (CASE WHEN (((isnull(cell1_v,0) > 0 OR isnull(cell2_v,0) > 0 OR isnull(cell3_v,0) > 0 OR isnull(cell4_v,0) > 0 OR isnull(cell5_v,0) > 0
OR isnull(cell6_v,0) > 0 OR isnull(cell7_v,0) > 0 OR isnull(cell8_v,0) > 0 OR isnull(cell9_v,0) > 0 OR isnull(cell10_v,0) > 0 OR isnull(cell11_v,0) > 0
 OR isnull(cell3_v,0) > 0 OR isnull(cell13_v,0) > 0 OR isnull(cell14_v,0) > 0 OR isnull(cell15_v,0) > 0) AND 

             (isnull(cell_temp1,0) > 0 OR isnull(cell_temp2,0) > 0 OR isnull(cell_temp3,0) > 0 OR isnull(cell_temp4,0) > 0)) AND Datediff(MINUTE,received_on,GETDATE()) <= 2) 
			
			THEN 1 ELSE  0 END) FROM [trans].[meter_data_bb]

			WHERE CAST(received_on AS DATE) = CAST(GETDATE() AS DATE) AND ref_gateway=@ref_gateway

			ORDER BY s_no desc);

SET @P_DG = (SELECT top 1 (CASE WHEN (((isnull(m_rv,0) >0 OR isnull(m_yv,0) > 0 OR isnull(m_bv,0) > 0) AND

			(m_avg_ph1_watt>0 OR m_avg_ph2_watt>0 OR m_avg_ph3_watt>0)) AND datediff(MINUTE,received_on,GETDATE()) <= 2) 

			THEN 1 ELSE 0 END) FROM [trans].[meter_data_dg]

            WHERE CAST(received_on AS DATE) = CAST(GETDATE() AS DATE) AND  ref_gateway = @ref_gateway

			ORDER BY s_no desc );

SET @P_Sensor = (SELECT top 1 (CASE WHEN (((isnull(m_rtd1,0) >0 OR isnull(m_rtd2,0) > 0 OR isnull(m_rtd3,0) > 0 OR isnull(m_rtd4,0)> 0 ))

				 AND datediff(MINUTE,received_on,GETDATE()) <= 2)

				THEN 1 ELSE 0 END) FROM [trans].[meter_data_io]

				WHERE CAST(received_on AS DATE) = CAST(GETDATE() AS DATE) AND  ref_gateway = @ref_gateway

				ORDER BY s_no desc );

SET @P_DC = (SELECT top 1 (CASE WHEN (((m_v1 > 0 OR m_v2 > 0) AND (m_w1 = 1 OR m_w2 = 1)) 

			AND datediff(MINUTE,received_on,GETDATE()) < 2)  

			THEN 1 WHEN datediff(MINUTE,received_on,GETDATE()) < 60 THEN 0 ELSE 2 END)	FROM [trans].[meter_data_dc] 

			WHERE CAST(received_on AS DATE) = CAST(GETDATE() AS DATE) AND ref_gateway = @ref_gateway

			ORDER BY s_no desc);





SELECT CASE WHEN @P_EB = 1 THEN 'Grid' WHEN @P_bb = 1 THEN 'Battery' WHEN @P_DG = 1 THEN 'DG' WHEN @P_Sensor = 1 THEN 'Sensor' WHEN @P_DC = 1 THEN 'DC' ELSE 'NA' END AS RUNNINGON,
CASE WHEN @P_EB = 1 THEN 'Connected' WHEN @P_bb = 1 THEN 'Connected' WHEN @P_DG = 1 THEN 'Connected' WHEN @P_Sensor = 1 THEN 'Connected' WHEN @P_DC = 1 THEN 'Connected' ELSE 'Not Connected' END AS SiteConnectStage,
CASE WHEN @P_EB = 1 THEN 1 WHEN @P_bb = 1 THEN 1 WHEN @P_DG = 1 THEN 1 WHEN @P_DC = 1 THEN 1 ELSE 0 END AS SiteConnectStageID;



END










