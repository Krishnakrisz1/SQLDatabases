 -- Exec [mas].[usp_get_element_monitoring_dtls] 10,121
 
 ---select * from  mas.site_device_mapping where site_id=10
-- UPDATE   mas.site_device_mapping SET site_code ='IN-1019561' where site_id=16 and site_device_id in (1,4,5)

CREATE PROCEDURE [mas].[usp_get_element_monitoring_dtls]        
(        
 --Declare      
 @site_id int = 0,   
 @user_id int = 0
)        
AS          
BEGIN      
declare  @ref_gateway int = 0;        
Select  @ref_gateway=ref_gateway from [ems_shared].[mas].[site_info] with (nolock) where site_id=@site_id;    
    
DECLARE @tblTmpSiteDtls VARCHAR(50);    
 Select @tblTmpSiteDtls ='tbltmpsitedtls' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))         
    Declare @li_ionid int = 0;
	Select  @li_ionid = li_ion  from [ems_shared].[mas].[site_info] where site_id=@site_id;  

 DROP TABLE IF EXISTS #@tblTmpSiteDtls;    
    
Select msdt.site_device_id,msdt.site_device_name,sdpt.data_frequency, 
Isnull(msdt.ref_module_id,0) as ref_module_id,msdm.received_on, msdm.received_on_utc,msdm.is_available
--CASE 
--    WHEN (msdt.site_device_id = 4 AND msdm.is_available = 0)
--      OR  (msdt.site_device_id IN (9, 12) AND msdm.is_available = 1)
--    THEN CAST(1 AS BIT)
--    ELSE CAST(ISNULL(msdm.is_available, 0) AS BIT)
--END AS is_available


,    
[mas].[fn_UtcToStdDatetime](msdm.received_on_utc,msi.country_utc_offset) as stddatetime,    
[mas].[fn_UtcToStdDatetime](GETUTCDATE(),msi.country_utc_offset) as countrydatetime,    
0 As [site_health_status_id], 0 as site_active_status_id, convert(varchar(64),'') as site_active_status,    
0 as diff_minutes,0 as alertcount  ,@li_ionid as Li_ionid

Into #@tblTmpSiteDtls  

from [mas].[site_device_type] as msdt with(nolock)    
left join [mas].[site_device_mapping] as msdm with(nolock)    
left join [mas].[site_info] as msi with(nolock) on msdm.site_id = msi.site_id    
on msdt.site_device_id = msdm.site_device_id and msdm.site_id = @site_id  
Left join mas.security_device_mapping as sdpt with(nolock) on sdpt.site_id = msi.site_id 
Where msdt.is_deleted = 0;


UPDATE t
SET is_available = 1
FROM #@tblTmpSiteDtls t
WHERE t.site_device_id = 4
  AND t.is_available = 0
  AND EXISTS (
      SELECT 1
      FROM #@tblTmpSiteDtls t2
      WHERE (t2.site_device_id = 12)
        AND t2.is_available = 1
  );

  
UPDATE t
SET is_available = 1
FROM #@tblTmpSiteDtls t
WHERE t.site_device_id = 4
  AND t.is_available = 0
  AND EXISTS (
      SELECT 1
      FROM #@tblTmpSiteDtls t2
      WHERE (t2.site_device_id = 9)
        AND t2.is_available = 1
  );



--- select * from mas.security_device_mapping 
  
 Update tmp set tmp.diff_minutes = DateDiff(MINUTE,tmp.stddatetime,tmp.countrydatetime)    
 from #@tblTmpSiteDtls as tmp with(nolock)    
 Where tmp.received_on_utc Is Not Null;    
    
--Select * from #@tblTmpSiteDtls  
   
 Update tmp Set tmp.site_health_status_id = (    
  Select top 1 matched_site_device_health_id from (SELECT         
  CASE     
   WHEN site_down_minuts_min <= tmp.diff_minutes AND (site_down_minuts_max >= tmp.diff_minutes OR ISNUll(site_down_minuts_max,0) = 0) THEN site_device_health_id    
        ELSE Null END AS matched_site_device_health_id    
  FROM [mas].[site_device_health_status]) as Final Where matched_site_device_health_id IS NOT NULL)    
 from #@tblTmpSiteDtls as tmp with(nolock)    
 Where received_on_utc Is Not Null;    
    
    Update tmp set site_active_status_id = Case when  DateDiff(MINUTE,tmp.stddatetime,tmp.countrydatetime) <= tmp.data_frequency  Then 0 else 1 end -- 4 = Down , 1 = Inactive Status    
 -- [site_health_status_id] = 4,     
 from #@tblTmpSiteDtls as tmp with(nolock)    
 
 Update tmp set site_active_status_id = 1 -- 2 = Not Available Status     
 from #@tblTmpSiteDtls as tmp with(nolock)    
 Where received_on Is Null;    

   

	--if(@li_ionid = 2)
	--BEGIN
	--DECLARE @site_active_status_id INT = 
 --   CASE 
 --       WHEN EXISTS (
 --           SELECT 1
 --           FROM [ems_basic].[exi_trans].[exi_li_ion_info]WITH (NOLOCK)
 --           WHERE site_id = @site_id
 --             AND logged_on >= DATEADD(MINUTE, -10, GETDATE()) 
 --       ) THEN 0
 --       ELSE 1
 --   END;

	--UPDATE tmp
	--SET site_active_status_id = @site_active_status_id
	--FROM #@tblTmpSiteDtls AS tmp WITH (NOLOCK)
	--WHERE site_device_id = 10;

	--END

	-- Declare variables
DECLARE @controller_id INT,@battery_type_id INT,@controller_id_b INT,@battery_type_id_b INT,@site_active_status_id_1 INT,@site_active_status_id_2 INT,
@site_active_status_idb_1 INT,@site_active_status_idb_2 INT,@site_active_status_id_3 INT,@site_active_status_idb_3 INT;


-- Initialize status variable (if not set, it will be NULL)
SET @site_active_status_id_1 = NULL
SET @site_active_status_id_2 = NULL
SET @site_active_status_id_3 = NULL
SET @site_active_status_idb_1 = NULL
SET @site_active_status_idb_2 = NULL
SET @site_active_status_idb_3 = NULL

-- Get controller and battery info for cabin 1
SELECT
    @controller_id = controller_id,
    @battery_type_id = battery_type_id
FROM [ems_shared].[mas].[site_cabin_battery_info]
WHERE site_id = @site_id AND is_deleted = 0 AND cabin_id = 1

-- Get controller and battery info for cabin 2
SELECT
    @controller_id_b = controller_id,
    @battery_type_id_b = battery_type_id
FROM [ems_shared].[mas].[site_cabin_battery_info]
WHERE site_id = @site_id AND is_deleted = 0 AND cabin_id = 2

-- Process battery type for cabin 1
IF (@battery_type_id = 1)
BEGIN
    IF EXISTS (
        SELECT 1
        FROM [ems_basic].[exi_trans].[exi_battery_info] WITH (NOLOCK)
        WHERE site_id = @site_id AND ref_controller_id = @controller_id
        AND logged_on >= DATEADD(MINUTE, -10, GETDATE())
    )
        SET @site_active_status_id_1 = 0
    ELSE
        SET @site_active_status_id_1 = 1
END
ELSE IF (@battery_type_id = 2)
BEGIN
    IF EXISTS (
        SELECT 1
        FROM [ems_basic].[exi_trans].[exi_li_ion_info] WITH (NOLOCK)
        WHERE site_id = @site_id AND ref_controller_id = @controller_id
        AND logged_on >= DATEADD(MINUTE, -10, GETDATE())
    )
        SET @site_active_status_id_2 = 0
    ELSE
        SET @site_active_status_id_2 = 1
END
ELSE IF (@battery_type_id = 3)
BEGIN
    IF EXISTS (
        SELECT 1
        FROM [ems_advance].[trans].[meter_data_battery_bank_bkp] WITH (NOLOCK)
        WHERE site_id = @site_id 
        AND logged_on >= DATEADD(MINUTE, -10, GETDATE())
    )
        SET @site_active_status_id_3 = 0
    ELSE
        SET @site_active_status_id_3 = 1
END

-- Process battery type for cabin 2
IF (@battery_type_id_b = 1)
BEGIN
    IF EXISTS (
        SELECT 1
        FROM [ems_basic].[exi_trans].[exi_battery_info] WITH (NOLOCK)
        WHERE site_id = @site_id AND ref_controller_id = @controller_id_b
        AND logged_on >= DATEADD(MINUTE, -10, GETDATE())
    )
        SET @site_active_status_idb_1 = 0
    ELSE
        SET @site_active_status_idb_1 = 1
END
ELSE IF (@battery_type_id_b = 2)
BEGIN
    IF EXISTS (
        SELECT 1
        FROM [ems_basic].[exi_trans].[exi_li_ion_info] WITH (NOLOCK)
        WHERE site_id = @site_id AND ref_controller_id = @controller_id_b
        AND logged_on >= DATEADD(MINUTE, -10, GETDATE())
    )
        SET @site_active_status_idb_2 = 0
    ELSE
        SET @site_active_status_idb_2 = 1
END
ELSE IF (@battery_type_id_b = 3)
BEGIN
    IF EXISTS (
        SELECT 1
        FROM [ems_advance].[trans].[meter_data_battery_bank_bkp] WITH (NOLOCK)
        WHERE site_id = @site_id 
        AND logged_on >= DATEADD(MINUTE, -10, GETDATE())
    )
        SET @site_active_status_idb_3 = 0
    ELSE
        SET @site_active_status_idb_3 = 1
END

-- Update tmp table based on status
-- NOTE: #@tblTmpSiteDtls will not work; use #tblTmpSiteDtls or @tblTmpSiteDtls as appropriate.
-- Assuming you meant #tblTmpSiteDtls as a temp table.

-- If any status is 0, set site_active_status_id to 0
IF (
    ISNULL(@site_active_status_id_1, 1) = 0
    OR ISNULL(@site_active_status_id_2, 1) = 0
    OR ISNULL(@site_active_status_idb_1, 1) = 0
    OR ISNULL(@site_active_status_idb_2, 1) = 0
    OR ISNULL(@site_active_status_id_3, 1) = 0
    OR ISNULL(@site_active_status_idb_3, 1) = 0
)
BEGIN
    UPDATE tmp
	SET site_active_status_id = 0
	FROM #@tblTmpSiteDtls AS tmp WITH (NOLOCK)
	WHERE site_device_id = 10
END



    
    -- Select * from #@tblTmpSiteDtls
    
 Update tmp set site_active_status = case when site_active_status_id = 0 then 'Connected' when site_active_status_id = 1 then 'Not Connected'       
 Else 'Not Available' end     
 from #@tblTmpSiteDtls as tmp with(nolock);    
    
 update tmp set alertcount =      
      (Select Isnull(count(*),0) from ems_advance.trans.instant_data_alert as trnalrt    
     where tmp.ref_module_id = trnalrt.ref_module_id and trnalrt.site_id = @site_id     
  and trnalrt.is_resolved = 0)    
   from #@tblTmpSiteDtls as tmp with(nolock)          
      Where tmp.received_on_utc Is Not Null;     
     
 Select * from #@tblTmpSiteDtls  
      
 Drop Table #@tblTmpSiteDtls;      
      
end        