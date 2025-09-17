-- Exec [mas].[usp_select_userprioritysitedetails] 0,0,0,0,1
CREATE PROCEDURE [mas].[usp_select_userprioritysitedetails]  
(  
 @region_id int = 0,  
 @zone_id   int = 0,  
 @cluster_id int = 0, 
 @site_id  int = 0, 
 @user_id int = 0        
)  
AS  
BEGIN  
   BEGIN TRY
		BEGIN TRANSACTION 
 ---select * from mas.site_info 
Declare @indoor int=0,@outdoor int=0,@others int=0,@On_grid int=0,@off_grid int=0,@hybrid int=0,@onlygrid int=0, @onlyrec int=0;  
    
select   
@indoor = count(ISNULL(msi.ref_site_mode,0))    
from [mas].[site_info] as msi with(nolock) 
inner join [mas].[group_site_map_info] as msg  with (nolock) on msi.site_id = msg.ref_site        
where msg.ref_user = @user_id  
and msi.is_deleted=0 and msi.ref_site_type = 1 
AND msg.is_deleted = 0
AND (ISNULL(@region_id,0) = 0 OR msi.ref_region = @region_id)  
AND (ISNULL(@zone_id,0) = 0 OR msi.ref_zone = @zone_id )  
AND (ISNULL(@cluster_id,0) = 0 OR msi.ref_cluster = @cluster_id)  
  
select  
@outdoor = count(ISNULL(msi.ref_site_mode,0))    
from [mas].[site_info] as msi with(nolock) 
inner join [mas].[group_site_map_info] as msg  with (nolock) on msi.site_id = msg.ref_site        
where msg.ref_user = @user_id  
AND msg.is_deleted = 0
and  msi.is_deleted=0 and msi.ref_site_type = 2  
AND (ISNULL(@region_id,0) = 0 OR msi.ref_region =@region_id)  
AND (ISNULL(@zone_id,0) = 0 OR msi.ref_zone = @zone_id)  
AND (ISNULL(@cluster_id,0) = 0 OR msi.ref_cluster = @cluster_id)  
  
  
select  
@others = count(ISNULL(msi.ref_site_mode,0))    
from [mas].[site_info] as msi with(nolock) 
inner join [mas].[group_site_map_info] as msg  with (nolock) on msi.site_id = msg.ref_site        
where msg.ref_user = @user_id  
AND msg.is_deleted = 0
and msi.is_deleted=0 and msi.ref_site_type not in (1,2)  
AND (ISNULL(@region_id,0) = 0 OR msi.ref_region =@region_id)  
AND (ISNULL(@zone_id,0) = 0 OR msi.ref_zone = @zone_id)  
AND (ISNULL(@cluster_id,0) = 0 OR msi.ref_cluster = @cluster_id)  
  


  
 
----ON GRID COUNT ----  

SELECT @On_grid = COUNT(*) from(
	SELECT 
    COUNT(DISTINCT msi.site_id) AS count_of_sites_with_device_criteria,
    msi.site_id,
    msi.site_name
FROM 
    [mas].[site_info] AS msi WITH (NOLOCK)
INNER JOIN 
    [mas].[group_site_map_info] AS gsmi  with (nolock) ON msi.site_id = gsmi.ref_site
INNER JOIN 
    [mas].[site_device_mapping] AS msg  with (nolock) ON msi.site_id = msg.site_id
INNER JOIN 
    [mas].[site_device_type] AS msai WITH (NOLOCK) ON msg.site_device_id = msai.site_device_id
WHERE 
    gsmi.ref_user = @user_id
    AND msi.is_deleted = 0
	AND gsmi.is_deleted = 0
    AND msg.is_available = 1
	AND (ISNULL(@region_id,0) = 0 OR msi.ref_region = @region_id)  
	AND (ISNULL(@zone_id,0) = 0 OR msi.ref_zone = @zone_id)  
	AND (ISNULL(@cluster_id,0) = 0 OR msi.ref_cluster = @cluster_id) 
GROUP BY 
    msi.site_id, 
    msi.site_name
HAVING
    (
        -- Sites with device_id = 1 (mandatory) and optionally 4, 10
        (
            COUNT(CASE WHEN msg.site_device_id = 1 THEN 1 END) > 0
            or COUNT(CASE WHEN msg.site_device_id  IN ( 4, 10) THEN 1 END) = 0
        )
        OR
        -- Sites having only device_id 2, 3
        (
            COUNT(CASE WHEN msg.site_device_id IN (2, 3) THEN 1 END) > 0
            AND COUNT(CASE WHEN msg.site_device_id NOT IN (2, 3) THEN 1 END) = 0
        )
    )

) as on_grid



   ----OFF GRID COUNT ----
   SELECT @off_grid = COUNT(*)
FROM (	
 SELECT 
    COUNT(*) AS device_4_or_10_count,
    msi.site_name
FROM 
    [mas].[site_info] AS msi WITH (NOLOCK)
INNER JOIN 
    [mas].[group_site_map_info] AS gsmi  with (nolock) ON  msi.site_id = gsmi.ref_site
INNER JOIN 
    [mas].[site_device_mapping] AS msg  with (nolock) ON   msi.site_id = msg.site_id
INNER JOIN 
    [mas].[site_device_type] AS msai WITH (NOLOCK) ON msg.site_device_id = msai.site_device_id
WHERE 
    gsmi.ref_user = @user_id 
    AND msi.is_deleted = 0
    AND gsmi.is_deleted = 0
    AND msg.is_available = 1
    AND msg.site_device_id IN (1, 4, 10)
    AND (ISNULL(@region_id, 0) = 0 OR msi.ref_region = @region_id)
    AND (ISNULL(@zone_id, 0) = 0 OR msi.ref_zone = @zone_id)
    AND (ISNULL(@cluster_id, 0) = 0 OR msi.ref_cluster = @cluster_id)
GROUP BY 
    msi.site_id, 
    msi.site_name
HAVING 
    COUNT(CASE WHEN msg.site_device_id IN (4, 10) THEN 1 END) > 0
    AND COUNT(CASE WHEN msg.site_device_id = 1 THEN 1 END) = 0
	   ) as off_grid


  

				-----------HYBRID--------------
   SELECT @hybrid = COUNT(*) 
FROM (	
	   SELECT COUNT(DISTINCT msi.site_id) AS Hybrid,msi.site_name
FROM [mas].[site_info] AS msi WITH (NOLOCK)
INNER JOIN [mas].[group_site_map_info] AS gsmi  with (nolock) ON msi.site_id = gsmi.ref_site 
INNER JOIN [mas].[site_device_mapping] AS msg  with (nolock) ON msi.site_id = msg.site_id
INNER JOIN [mas].[site_device_type] AS msai WITH (NOLOCK) ON msg.site_device_id = msai.site_device_id 
WHERE gsmi.ref_user = @user_id
  AND msi.is_deleted = 0
  AND gsmi.is_deleted = 0
  AND msg.is_available = 1 
  AND msg.site_device_id IN (1, 4, 6, 10)
  AND (ISNULL(@region_id,0) = 0 OR msi.ref_region =@region_id)  
AND (ISNULL(@zone_id,0) = 0 OR msi.ref_zone = @zone_id)  
AND (ISNULL(@cluster_id,0) = 0 OR msi.ref_cluster = @cluster_id) 
GROUP BY msi.site_id,msi.site_name
HAVING COUNT(CASE WHEN msg.site_device_id = 6 THEN 1 END) > 0
   AND (
          COUNT(CASE WHEN msg.site_device_id = 4 THEN 1 END) > 0 
       OR COUNT(CASE WHEN msg.site_device_id = 10 THEN 1 END) > 0
       OR (COUNT(CASE WHEN msg.site_device_id IN (4, 10) THEN 1 END) = 2)

	   )
	   )as hybrid



select @indoor as primarysites,@outdoor as secondarysites,@others as othersites,  
@On_grid as ON_GRID,@off_grid as OFF_GRID,@hybrid as HYBRID  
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
   SELECT @MsgId [MsgId],@Msg [Msg]
     END CATCH
end;  
  