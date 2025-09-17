

-- exec [trans].[usp_select_ dgchartdata] 56,5

CREATE PROCEDURE  [trans].[usp_select_ dgchartdata]
(
	@site_id int = 0,
	@module_id int =0
)
as
BEGIN
  BEGIN TRY
		BEGIN TRANSACTION
--declare @ref_gateway int =0;
-- select  @ref_gateway=ref_gateway from ems_shared.mas.site_info where site_id=@site_id 

 If(@module_id = 3)   

  BEGIN   
 
	
DECLARE @formatted_on VARCHAR(10);
DECLARE @CutoffTime DATETIME = DATEADD(HOUR, -36, GETDATE());
DECLARE @TodayHasData BIT = 0;



-- Check if there is any data for today
IF EXISTS (
    SELECT 1 
    FROM [trans].[meter_data_piu] with(nolock)
    WHERE site_id = @site_id 
      AND CAST(received_on AS DATE) = CAST(GETDATE() AS DATE)
         AND moule_id = @module_id
      AND (
            (slave_ID IN (20, 42) OR modbus_timer IN (20, 42))
            OR 
            (
                (slave_ID IN (21, 43) OR modbus_timer IN (21, 43))
                AND Eb_Dg_running_status = 2
            )
          )
)
BEGIN
    SET @TodayHasData = 1;
END


IF @TodayHasData = 1
BEGIN
    -- Fetch data for the latest date (today), within last 36 hours
    SELECT 
        received_on AS date,
        CONVERT(VARCHAR(10), received_on, 126) AS formatted_received_on,
        CAST(ROUND(ISNULL(AVG(m_rv), 0), 0) AS DECIMAL(18,0)) AS value,
        CAST(ROUND(ISNULL(AVG(m_yv), 0), 0) AS DECIMAL(18,0)) AS value1,
        CAST(ROUND(ISNULL(AVG(m_bv), 0), 0) AS DECIMAL(18,0)) AS value2
    FROM [trans].[meter_data_piu] with(nolock)
    WHERE site_id = @site_id
      AND moule_id = @module_id
      AND (
            (slave_ID IN (20, 42) OR modbus_timer IN (20, 42))
            OR 
            (
                (slave_ID IN (21, 43) OR modbus_timer IN (21, 43))
                AND Eb_Dg_running_status = 2
            )
          )
      --AND (m_rv > 0 OR m_yv > 0 OR m_bv > 0)
      AND received_on >= @CutoffTime -- Last 36 hours
    GROUP BY received_on
    ORDER BY received_on
END
ELSE
BEGIN
    
    SELECT TOP 3000
        received_on AS date,
        CONVERT(VARCHAR(10), received_on, 126) AS formatted_received_on,
        CAST(ROUND(ISNULL(AVG(m_rv), 0), 0) AS DECIMAL(18,0)) AS value,
        CAST(ROUND(ISNULL(AVG(m_yv), 0), 0) AS DECIMAL(18,0)) AS value1,
        CAST(ROUND(ISNULL(AVG(m_bv), 0), 0) AS DECIMAL(18,0)) AS value2
    FROM [trans].[meter_data_piu] with(nolock)
    WHERE site_id = @site_id
      AND moule_id = @module_id
      AND (
            (slave_ID IN (20, 42) OR modbus_timer IN (20, 42))
            OR 
            (
                (slave_ID IN (21, 43) OR modbus_timer IN (21, 43))
                AND Eb_Dg_running_status = 2
            )
          )
     -- AND (m_rv > 0 OR m_yv > 0 OR m_bv > 0)
    
    GROUP BY received_on
    ORDER BY received_on asc
END
  
END  
ELSE
BEGIN		
      
        DECLARE @uptimehrs_acs decimal(18,2),@uptimehrs_dece decimal(18,2),@p_uptime decimal(18,2),@p_downtime decimal(18,2)
		
		SELECT TOP 1 @uptimehrs_dece=ISNULL( m_dg_run_hr,0) FROM [trans].[meter_data_dg] where m_rv>0 AND cast(received_on as date)=cast(GETDATE() as date) order by s_no desc 
	    SELECT TOP 1 @uptimehrs_acs= ISNULL( m_dg_run_hr,0) FROM [trans].[meter_data_dg] where m_rv>0 AND cast(received_on as date)=cast(GETDATE() as date) order by s_no asc;
		set @p_uptime = ROUND((@uptimehrs_acs-@uptimehrs_dece),2)

		DECLARE @downtimehrs_acs decimal(18,2),@downtimehrs_dece decimal(18,2)	
		
		SELECT TOP 1 @downtimehrs_dece=ISNULL( m_dg_run_hr,0) FROM [trans].[meter_data_dg] where m_rv>0 AND cast(received_on as date)=cast(GETDATE() as date) order by s_no desc 
	    SELECT TOP 1 @downtimehrs_acs=ISNULL( m_dg_run_hr,0)  FROM [trans].[meter_data_dg] where m_rv>0 AND cast(received_on as date)=cast(GETDATE() as date) order by s_no asc;
		set @p_downtime = ROUND((@downtimehrs_acs-@downtimehrs_dece),2)

        declare @er_uptime varchar(46);
		declare @er_downtime varchar(46);
        set @er_uptime=CONCAT(FLOOR(@p_uptime/60),'.',(@p_uptime%60));
        set @er_downtime=CONCAT(FLOOR(@p_downtime/60),'.',(@p_downtime%60));
	
        if(isnull( @er_uptime,'.')='.')
		set @er_uptime=0.0
		if(isnull( @er_downtime,'.')='.')
		set @er_downtime=0.0
		SELECT cast(GETDATE()as date) date,		
		Cast(@er_uptime as decimal (18,0)) as value,
		cast(@er_downtime as decimal(18,0)) as value1 ,
		cast (0.0 as decimal (18,0)) as value2
		
END
COMMIT TRANSACTION
		END TRY
     BEGIN CATCH
        IF (XACT_STATE() <> 0)
            BEGIN
                ROLLBACK TRANSACTION
            END
		declare @MsgId int, @Msg varchar(255);
        SET @MsgId= -1 --ERROR_NUMBER()
		SET @Msg=ERROR_MESSAGE()
     END CATCH
 
  -- SELECT @MsgId [MsgId],@Msg [Msg]
END








