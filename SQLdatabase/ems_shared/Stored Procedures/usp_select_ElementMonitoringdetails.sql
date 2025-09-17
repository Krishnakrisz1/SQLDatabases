
-- exec [mas].[usp_select_ElementMonitoringdetails]6
--select * from [trans].[meter_data_piu] where ref_gateway= 1;
-- update  [trans].[meter_data_piu] Set received_on = getdate() where s_no=2
---update  [trans].[meter_data_dg] Set received_on = getdate() where s_no=2
---update  [trans].[meter_data_io] Set received_on = getdate() ref_gateway= 1
---update  [trans].[meter_data_dc] Set received_on = getdate() where s_no=1
CREATE PROCEDURE  [mas].[usp_select_ElementMonitoringdetails]  
(  
--Declare
@site_id int = 0
)  
AS    
BEGIN
declare  @ref_gateway int = 0;  
Select  @ref_gateway=ref_gateway from [ems_shared].[mas].[site_info] where site_id=@site_id;

DECLARE @devicestatus TABLE(row_no int identity(1,1), device_id INT,device_name varchar(45),connection_status_id int ,connection_status varchar(64),alertcount int)
INSERT INTO  @devicestatus (device_id,device_name) values 
 (3 ,'Grid'),
 (4 ,'Sensor'),
 (6 , 'Rctifier'),
 (5 , 'DG'),
 (2 , 'Solar')
--grid
update @devicestatus set connection_status_id =(
			   SELECT  top 1  (CASE WHEN (((isnull(m_rv,0) > 0 OR isnull(m_yv,0) > 0 OR isnull(m_bv,0) > 0) AND   
			   (isnull(m_ri,0) > 0 OR isnull(m_yi,0) > 0 OR isnull(m_bi,0) > 0)) AND Datediff(MINUTE,received_on,GETDATE()) <= 2)   
			   THEN 1 ELSE  0 END) As Connection_Status
			   FROM [ems_advance].[trans].[meter_data_piu]  
			   WHERE CAST(received_on AS DATE) = CAST(GETDATE() AS DATE)  AND ref_gateway=@ref_gateway
			   order by s_no desc) 
			   where device_id=3 

			   
   
update @devicestatus set alertcount =
			   (Select Isnull(count(*),0) from ems_advance.trans.instant_data_alert where is_resolved = 0 and ref_gateway = @ref_gateway and ref_module_id = 3)
			   where device_id=3

--DG
update @devicestatus set connection_status_id =(
			   SELECT top 1  (CASE WHEN (((isnull(m_rv,0) >0 OR isnull(m_yv,0) > 0 OR isnull(m_bv,0) > 0) AND  
			   (m_avg_ph1_watt>0 OR m_avg_ph2_watt>0 OR m_avg_ph3_watt>0)) AND datediff(MINUTE,received_on,GETDATE()) <= 2)   
			   THEN 1 ELSE 0 END) As Connection_Status
			   FROM [ems_advance].[trans].[meter_data_dg]
			   WHERE CAST(received_on AS DATE) = CAST(GETDATE() AS DATE)  AND ref_gateway=@ref_gateway 
			   order by s_no desc)
			   where device_id=5

update @devicestatus set alertcount =
			   (Select Isnull(count(*),0) from ems_advance.trans.instant_data_alert where is_resolved = 0 and ref_gateway = @ref_gateway and ref_module_id = 5)
			   where device_id=5  
---dc
update @devicestatus set connection_status_id =(
SELECT top 1 (CASE WHEN (((m_v1 > 0 OR m_v2 > 0) AND (m_w1 = 1 OR m_w2 = 1)) 

				AND datediff(MINUTE,received_on,GETDATE()) < 2)  
				THEN 1 WHEN datediff(MINUTE,received_on,GETDATE()) < 60 THEN 0 ELSE 2 END) As Connection_Status
				FROM [ems_advance].[trans].[meter_data_dc] 
				WHERE CAST(received_on AS DATE) = CAST(GETDATE() AS DATE) AND ref_gateway = @ref_gateway
				order by s_no desc)
				where device_id=2

update @devicestatus set alertcount =
				(Select Isnull(count(*),0) from ems_advance.trans.instant_data_alert where is_resolved = 0 and ref_gateway = @ref_gateway and ref_module_id = 2)
				where device_id=2

---senc
update @devicestatus set connection_status_id =(
SELECT top 1 (CASE WHEN (((isnull(m_rtd1,0) >0 OR isnull(m_rtd2,0) > 0 OR isnull(m_rtd3,0) > 0 OR isnull(m_rtd4,0)> 0 ))
			    AND datediff(MINUTE,received_on,GETDATE()) <= 2)
				THEN 1 ELSE 0 END)As Connection_Status
				FROM [ems_advance].[trans].[meter_data_io]
				WHERE CAST(received_on AS DATE) = CAST(GETDATE() AS DATE) AND  ref_gateway = @ref_gateway
				order by s_no desc)
			    where device_id=4

update @devicestatus set alertcount =
				(Select Isnull(count(*),0) from ems_advance.trans.instant_data_alert where is_resolved = 0 and ref_gateway = @ref_gateway and ref_module_id = 4)
				where device_id=4


--Rctifie

Update @devicestatus set connection_status_id = 2 where connection_status_id Is null;
Update @devicestatus set alertcount = 0 where alertcount Is null;

Update @devicestatus set connection_status = case when connection_status_id = 0 then 'Not Connected' when connection_status_id = 1 then 'Connected' 
Else  'Not Available' end ;

Select  * from @devicestatus 

end  

