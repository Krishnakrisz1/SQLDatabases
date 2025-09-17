
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
-- EXEC [mas].[sp_insert_update_site_controller] 0,'SPE-000001','EXICOM-M2000','M2000','192.168.10.205',161,3888,'V2','public','public','NA','NA','NA','NA','NA','NA',1,'Admin'
CREATE PROCEDURE [exi_mas].[sp_insert_update_site_controller_info] 
(
@controller_id int,
@ref_site int,
@controller_code varchar(10),
@controller_name varchar(30),
@controller_type varchar(20),
@controller_ip varchar(15),
@controller_port int,
@trap_port int,
@controller_version varchar(5),
@read_community varchar(20),
@write_community varchar(20),
@controller_username varchar(20),
@security_level varchar(20),
@auth_profile varchar(5),
@auth_password varchar(20),
@privacy_profile varchar(5),
@privacy_password varchar(20),
@is_active bit,
@created_by varchar(30)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @MsgId INT, @Msg VARCHAR(250)
	BEGIN TRANSACTION
    BEGIN TRY
	
	    IF (@controller_id = 0)
		   BEGIN
		          DECLARE @maxVal INT
				  SELECT @maxVal = ISNULL(max([controller_id]),1) from [exi_mas].[site_controller_info] with (nolock)
				  
				  DBCC CHECKIDENT('[exi_mas].[site_controller_info]', RESEED, @maxVal)

				  INSERT INTO [exi_mas].[site_controller_info]
				  (
				  [ref_site],[controller_code],[controller_name],[controller_type],[controller_ip],[snmp_port],[trap_port],
				  [controller_version],[read_community],[write_community],[snmp_username],[security_level],
				  [auth_profile],[auth_password],[privacy_profile],[privacy_password],[created_by]
				  )
				  VALUES
				  (
				  @ref_site, CONCAT('CTR-',REPLICATE('0',6-LEN(RTRIM(@maxVal))) + RTRIM(@maxVal+1)),
				  @controller_name,@controller_type,@controller_ip,@controller_port,@trap_port,
				  @controller_version,@read_community,@write_community,@controller_username,@security_level,
				  @auth_profile,@auth_password,@privacy_profile,@privacy_password,@created_by
				  )

				  SET @MsgId=1
			      SET @Msg= CONCAT('Controller',' => ',CONCAT('[ ',@controller_name,' ]'),'  Added Successfully...!')
		   END
		ELSE
		   BEGIN
		      
			    UPDATE [exi_mas].[site_controller_info]
				set 
				[controller_name]=@controller_name,[controller_type]=@controller_type,
				[controller_ip]=@controller_ip,[snmp_port]=@controller_port,[trap_port]=@trap_port,
				[controller_version]=@controller_version,[read_community]=@read_community,[write_community]=@write_community,
				[snmp_username]=@controller_username,[security_level]=@security_level,
				[auth_profile]=@auth_profile,[auth_password]=@auth_password,
				[privacy_profile]=@privacy_profile,[privacy_password]=@privacy_password,
				[is_deleted]=@is_active,[updated_by]=@created_by
				WHERE [controller_id]=@controller_id

				SET @MsgId=1
			    SET @Msg= CONCAT('Controller',' => ',CONCAT('[ ',@controller_name,' ]'),'  Updated Successfully...!')
		   END
		    COMMIT TRANSACTION
	END TRY
     BEGIN CATCH
        IF (XACT_STATE() <> 0)
            BEGIN
                ROLLBACK TRANSACTION
            END

        SET @MsgId=ERROR_NUMBER()
		SET @Msg=ERROR_MESSAGE()
		-- SELECT @MsgId [Column1],@Msg [Column2]
     END CATCH

	 SELECT @MsgId [MsgId],@Msg [Msg]

END
