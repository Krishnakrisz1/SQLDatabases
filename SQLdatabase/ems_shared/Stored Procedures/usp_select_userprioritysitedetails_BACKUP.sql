-- Exec [mas].[usp_select_userprioritysitedetails_BACKUP] 0,0,0,0,116
CREATE PROCEDURE [mas].[usp_select_userprioritysitedetails_BACKUP]  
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
		declare @indoor INT = 0, @On_grid INT =0, @outdoor INT = 0,@others INT = 0, @off_grid INT =0, @hybrid INT = 0;
		
		-- Common filtering conditions
		DECLARE @userSites TABLE (
			site_id INT,
			site_type INT,
			site_device_id INT,
			site_name NVARCHAR(255)
		)
		
		INSERT INTO @userSites (site_id, site_type, site_device_id, site_name)
		SELECT 
			msi.site_id, 
			msi.ref_site_type, 
			sdmap.site_device_id, 
			msi.site_name
		FROM 
			[mas].[site_info] AS msi
		INNER JOIN 
			[mas].[group_site_map_info] AS msg ON msi.site_id = msg.ref_site
		INNER JOIN 
			[mas].[site_device_mapping] AS sdmap ON msi.site_id = sdmap.site_id
		WHERE 
			msg.ref_user = @user_id
			AND msi.is_deleted = 0
			AND msg.is_deleted = 0
			AND (ISNULL(@region_id, 0) = 0 OR msi.ref_region = @region_id)
			AND (ISNULL(@zone_id, 0) = 0 OR msi.ref_zone = @zone_id)
			AND (ISNULL(@cluster_id, 0) = 0 OR msi.ref_cluster = @cluster_id)

		-- Primary, Secondary, Others Calculation
		SELECT 
			@indoor = COUNT(CASE WHEN site_type = 1 THEN 1 END),
			@outdoor = COUNT(CASE WHEN site_type = 2 THEN 1 END),
			@others = COUNT(CASE WHEN site_type NOT IN (1, 2) THEN 1 END)
		FROM 
			@userSites
		
		-- ON_GRID, OFF_GRID, HYBRID Calculation
		SELECT 
			@On_grid = COUNT(DISTINCT CASE 
				WHEN site_device_id = 1 THEN site_id 
				WHEN site_device_id IN (4, 10) THEN site_id 
				END),
			@off_grid = COUNT(DISTINCT CASE 
				WHEN site_device_id IN (4, 10) AND site_device_id != 1 THEN site_id 
				END),
			@hybrid = COUNT(DISTINCT CASE 
				WHEN site_device_id IN (1, 4, 6, 10) THEN site_id 
				END)
		FROM 
			@userSites
		
		-- Returning the result
		SELECT 
			@indoor AS primarysites,
			@outdoor AS secondarysites,
			@others AS othersites,
			@On_grid AS ON_GRID,
			@off_grid AS OFF_GRID,
			@hybrid AS HYBRID
		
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
END;
