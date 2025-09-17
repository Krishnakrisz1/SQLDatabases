  
  
-- exec [trans].[usp_select_ gridchartdata] 11,3
  
CREATE PROCEDURE  [trans].[usp_select_ gridchartdata]  
(  
 @site_id int = 0,  
 @module_id int =0  
)  
as  
BEGIN  
  --declare @ref_gateway int =0;
-- select  @ref_gateway=ref_gateway from ems_shared.mas.site_info where site_id=@site_id


If(@module_id = 3)   
  BEGIN   
  DECLARE @formatted_on datetime;
		  SET @formatted_on =( SELECT Top 1  CONVERT(varchar(10), received_on, 126) AS formatted_on
		FROM  [trans].[meter_data_piu]  
		WHERE site_id = @site_id
		ORDER BY received_on DESC);
		print @formatted_on
  SELECT  date,value,value1,value2,formatted_received_on  from  
  (  
   SELECT cast(received_on as datetime) date,  
           CONVERT(varchar(10), received_on, 126) AS formatted_received_on,  
          CAST(ROUND(isnull(AVG(m_rv),0),0) as decimal(18,0)) as value,  
    CAST(ROUND(isnull(AVG(m_yv),0),0) as decimal(18,0)) as value1,  
    CAST(ROUND(isnull(AVG(m_bv),0),0) as decimal(18,0)) as value2  
    
  FROM [trans].[meter_data_piu]  
  WHERE site_id=@site_id and moule_id=@module_id 
  --and ( m_rv>0 OR  m_yv>0 OR m_bv>0  )
 -- AND YEAR(received_on)=YEAR( GETDATE())  
  
  Group by received_on,m_rv,m_yv ,m_bv,cast(received_on as date))      
  as finaldata
  where formatted_received_on = @formatted_on
  order by date 
  
  --select * from  [trans].[meter_data_piu]  
    
  

  
  
END  
ELSE  
BEGIN    
        DECLARE @uptimehrs_acs decimal(18,2),@uptimehrs_dece decimal(18,2),@p_uptime decimal(18,2),@p_downtime decimal(18,2)  
    
  SELECT TOP 1 @uptimehrs_dece=ISNULL( m_eb_run_hr,0) FROM [trans].[meter_data_piu] where m_rv>0 AND cast(received_on as date)=cast(GETDATE() as date) order by s_no desc   
     SELECT TOP 1 @uptimehrs_acs= ISNULL( m_eb_run_hr,0) FROM [trans].[meter_data_piu] where m_rv>0 AND cast(received_on as date)=cast(GETDATE() as date) order by s_no asc;  
  set @p_uptime = ROUND((@uptimehrs_acs-@uptimehrs_dece),2)  
  
  DECLARE @downtimehrs_acs decimal(18,2),@downtimehrs_dece decimal(18,2)   
    
  SELECT TOP 1 @downtimehrs_dece=ISNULL( m_eb_down_hr,0) FROM [trans].[meter_data_piu] where m_rv>0 AND cast(received_on as date)=cast(GETDATE() as date) order by s_no desc   
     SELECT TOP 1 @downtimehrs_acs=ISNULL( m_eb_down_hr,0)  FROM [trans].[meter_data_piu] where m_rv>0 AND cast(received_on as date)=cast(GETDATE() as date) order by s_no asc;  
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
END  
  
  
  
  
  