CREATE procedure [mas].[usp_insert_update_region]
(
@region_id int = 0,
@zone_id int = 0,
@cluster_id int = 0,
@mode_id int = 0, 
@action int = 0,
@is_active bit,
@uni_code varchar(10) = '',
@title varchar(30)='',
@created_by varchar(25)=''
)
AS
BEGIN

	SET NOCOUNT ON;

	DECLARE @MsgId INT, @Msg VARCHAR(250),@IsDataExist bit = 0

	BEGIN TRANSACTION
    BEGIN TRY

	IF (@mode_id = 1) /* Region */
	BEGIN
		IF (@action = 2) /* Edit */
		BEGIN
			UPDATE [mas].[region_info]
			SET region_name = @title, updated_by = @created_by, updated_date = GETDATE()
			WHERE region_id = @region_id
			SET @MsgId = 2
			SET @Msg = 'Region Updated Successfully.'
		END
		IF (@action = 3) /* Update Active - InActive Status*/
		BEGIN
			UPDATE [mas].[region_info] 
			SET is_deleted = 0, updated_by = @created_by, updated_date = GETDATE()
			WHERE region_code = @uni_code

			update z_info
			set z_info.is_deleted = 0, z_info.updated_by = @created_by, z_info.updated_date = GETDATE()
			from [mas].[zone_info] z_info inner join [mas].[region_info] r_info
			on r_info.region_id = z_info.ref_region 
			AND z_info.ref_region = (SELECT region_id from [mas].[region_info] where region_code = @uni_code)

			update c_info
			set c_info.is_deleted = 0, c_info.updated_by = @created_by, c_info.updated_date = GETDATE()
			from [mas].[cluster_info] c_info inner join [mas].[region_info] r_info
			on r_info.region_id = c_info.ref_region AND c_info.ref_region = (SELECT region_id from [mas].[region_info] where region_code = @uni_code)

			SET @MsgId = 3
			SET @Msg = 'Region Status Updated Successfully.'
		END
		IF (@action = 4 ) /* Check for transaction - Already Exists*/
		BEGIN
			IF EXISTS ( SELECT 'X' FROM [mas].[region_info] r_info INNER JOIN [mas].[site_info] s_info ON s_info.ref_region = r_info.region_id	WHERE r_info.region_code = @uni_code )			
			BEGIN
				SET @MsgId = 4
				SET @Msg = 'Region is mapped with sites. Please remove the sites linked with region to deactive the region.'
			END
			ELSE
			BEGIN
				UPDATE [mas].[region_info] 
				SET is_deleted = 1, updated_by = @created_by, updated_date = GETDATE()
				WHERE region_code = @uni_code

				update z_info
				set z_info.is_deleted = 1, z_info.updated_by = @created_by, z_info.updated_date = GETDATE()
				from [mas].[zone_info] z_info inner join [mas].[region_info] r_info
				on r_info.region_id = z_info.ref_region 
				AND z_info.ref_region = (SELECT region_id from [mas].[region_info] where region_code = @uni_code)

				update c_info
				set c_info.is_deleted = 1, c_info.updated_by = @created_by, c_info.updated_date = GETDATE()
				from [mas].[cluster_info] c_info inner join [mas].[region_info] r_info
				on r_info.region_id = c_info.ref_region AND c_info.ref_region = (SELECT region_id from [mas].[region_info] where region_code = @uni_code)

				SET @MsgId = 3
				SET @Msg = 'Region Status Updated Successfully.'
			END
		END
		IF (@action = 1) /* Add */	
		BEGIN
			IF EXISTS(SELECT 'X' FROM [mas].[region_info] WHERE Lower(region_code) = Lower(@uni_code))
			BEGIN
				SET @IsDataExist = 1
				SET @MsgId = 0	
				SET @Msg = 'Region Code Already Exists.'
			END		
			ELSE IF EXISTS(SELECT 'X' FROM [mas].[region_info] WHERE Lower(region_name) = Lower(@title))
			BEGIN
				SET @IsDataExist = 1
				SET @MsgId = 0
				SET @Msg = 'Region Already Exists.'
			END
			IF (@IsDataExist = 0)
			BEGIN					
				INSERT INTO [mas].[region_info]([region_code],[region_name],[created_by])
				VALUES(@uni_code,@title,@created_by)
				SET @MsgId = 1
				SET @Msg = 'Region Created Successfully.'
			END	
		END
	END
	ELSE IF (@mode_id = 2) /* Zone */
	BEGIN	
		IF (@action = 2) /* Edit */
		BEGIN
			UPDATE [mas].[zone_info]
			SET zone_name = @title, updated_by = @created_by, updated_date = GETDATE()
			WHERE ref_region = @region_id AND zone_id = @zone_id
			SET @MsgId = 2
			SET @Msg = 'Zone Updated Successfully.'
		END
		IF (@action = 3) /* Update Active - InActive Status*/
		BEGIN

			UPDATE [mas].[zone_info] 
			SET is_deleted = 0,updated_by = @created_by, updated_date = GETDATE()
			WHERE zone_code = @uni_code
			
			UPDATE c_info
			set c_info.is_deleted = 0, c_info.updated_by = @created_by, c_info.updated_date = GETDATE()
			from [mas].[cluster_info] c_info inner join [mas].[zone_info] z_info
			on z_info.zone_id = c_info.ref_zone AND c_info.ref_zone = (SELECT zone_id from [mas].[zone_info] where zone_code = @uni_code)


			SET @MsgId = 3
			SET @Msg = 'Zone Status Updated Successfully.'
		END
		IF (@action = 4) /* InActive */
		BEGIN
			IF EXISTS ( SELECT 'X' FROM [mas].[zone_info] z_info INNER JOIN [mas].[site_info] s_info ON s_info.ref_zone = z_info.zone_id WHERE z_info.zone_code = @uni_code )
			BEGIN
				SET @MsgId = 4
				SET @Msg = 'Zone is already mapped with sites. Please remove the sites linked with zone to deactive the zone.'
			END
			ELSE
			BEGIN

				UPDATE [mas].[zone_info] 
				SET is_deleted = 1, updated_by = @created_by, updated_date = GETDATE()
				WHERE zone_code = @uni_code

				update c_info
				set c_info.is_deleted = 1, c_info.updated_by = @created_by, c_info.updated_date = GETDATE()
				from [mas].[cluster_info] c_info inner join [mas].[zone_info] z_info
				on z_info.zone_id = c_info.ref_zone AND c_info.ref_zone = (SELECT zone_id from [mas].[zone_info] where zone_code = @uni_code)

				SET @MsgId = 3
				SET @Msg = 'Zone Status Updated Successfully.'
				
			END
		END		
		IF (@action = 1) /* Add */
		BEGIN			
			IF EXISTS(SELECT 'X' FROM [mas].[zone_info] WHERE ref_region = @region_id AND Lower(zone_code) = Lower(@uni_code))
			BEGIN
				SET @IsDataExist = 1
				SET @MsgId = 0
				SET @Msg = 'Zone Code Already Exists.'
			END
			ELSE IF EXISTS(SELECT 'X' FROM [mas].[zone_info] WHERE ref_region = @region_id AND Lower(zone_name) = Lower(@title))
			BEGIN
				SET @IsDataExist = 1
				SET @MsgId = 0
				SET @Msg = 'Zone Already Exists.'
			END
			IF (@IsDataExist = 0)
			BEGIN
				INSERT INTO [mas].[zone_info]([ref_region],[zone_code],[zone_name],[created_by])
				VALUES(@region_id,@uni_code,@title,@created_by)	
				SET @MsgId = 1
				SET @Msg = 'Zone Created Successfully.'
			END
		END
	END
	ELSE IF (@mode_id = 3) /* Cluster */
	BEGIN
		IF (@action = 2) /* Edit */
		BEGIN
			UPDATE [mas].[cluster_info]
			SET cluster_name = @title, updated_by = @created_by, updated_date = GETDATE()
			WHERE ref_region = @region_id AND ref_zone = @zone_id AND cluster_id = @cluster_id
			SET @MsgId = 2
			SET @Msg = 'Cluster Updated Successfully.'
		END
		IF (@action = 3) /* Update Active - InActive Status*/
		BEGIN
		
			UPDATE [mas].[cluster_info] 
			SET is_deleted = 0, updated_by = @created_by, updated_date = GETDATE()
			WHERE cluster_code = @uni_code

			SET @MsgId = 3
			SET @Msg = 'Cluster Status Updated Successfully.'
		END
		IF (@action = 4) /* Check for transaction - Already Exists */
		BEGIN
			IF EXISTS (SELECT 'X' FROM [mas].[cluster_info] c_info INNER JOIN [mas].[site_info] s_info ON s_info.ref_cluster = c_info.cluster_id WHERE c_info.cluster_code = @uni_code)
			BEGIN
				SET @MsgId = 4
				SET @Msg = 'Cluster is already mapped with sites. Please remove the sites linked with cluster to deactive the cluster.'
			END
			ELSE
			BEGIN
				UPDATE [mas].[cluster_info] 
				SET is_deleted = 1, updated_by = @created_by, updated_date = GETDATE()
				WHERE cluster_code = @uni_code
				
				SET @MsgId = 3
				SET @Msg = 'Cluster Status Updated Successfully.'
			END		
		END
		IF (@action = 1) /* Add */
		BEGIN
			IF EXISTS(SELECT 'X' FROM [mas].[cluster_info] WHERE ref_region = @region_id AND ref_zone = @zone_id AND Lower(cluster_code) = Lower(@uni_code))
			BEGIN
				SET @IsDataExist = 1
				SET @MsgId = 0
				SET @Msg = 'Cluster Code Already Exists.'
			END
			ELSE IF EXISTS(SELECT 'X' FROM [mas].[cluster_info] WHERE ref_region = @region_id AND ref_zone = @zone_id AND Lower(cluster_name) = Lower(@title))
			BEGIN
				SET @IsDataExist = 1
				SET @MsgId = 0
				SET @Msg = 'Cluster Already Exists.'
			END
			IF (@IsDataExist = 0)
			BEGIN
				INSERT INTO [mas].[cluster_info]([ref_region],[ref_zone],[cluster_code],[cluster_name],[created_by])
				VALUES(@region_id,@zone_id,@uni_code,@title,@created_by)
				SET @MsgId = 1
				SET @Msg = 'Cluster Created Successfully.'
			END
		END		
	END
	
	COMMIT TRANSACTION
	END TRY
     BEGIN CATCH
        IF (XACT_STATE() <> 0)
            BEGIN
                ROLLBACK TRANSACTION
            END

        SET @MsgId= -1 --ERROR_NUMBER()
		SET @Msg=ERROR_MESSAGE()
		
     END CATCH

	

	 SELECT 
        @MsgId AS MsgId,
        @Msg AS Msg,
        CASE 
            WHEN @MsgId > 0 THEN CAST(1 AS BIT) 
            ELSE CAST(0 AS BIT) 
        END AS status,
        CASE 
            WHEN @MsgId > 0 THEN 'Success' 
            ELSE 'Failure' 
        END AS message;
END
