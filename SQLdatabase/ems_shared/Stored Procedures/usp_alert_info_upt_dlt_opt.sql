

--select * from mas.alert_info
--exec[mas].[usp_alert_info_upt_dlt_opt] 12,5,10,'HRT','HRT01',3,5,'1',0,2

-- Exec [mas].[usp_alert_info_upt_dlt_opt] 2,10,50,'Mains Fail','MF01',1,4,'1',0,2
CREATE PROCEDURE[mas].[usp_alert_info_upt_dlt_opt]
(
@alert_id int,
@alert_set_val decimal(10,3),
@alert_clear_val decimal(10,3),
@alert_desc varchar(100),
@alert_code varchar(20),
@ref_alert_severity int,
@battery_type_id int,
@gateway_type_list varchar(10),
@ref_device int,
@created_by varchar(50),
@is_active bit,
@actionType int----1 show 2 edit 3 delete
)


AS
   BEGIN
    BEGIN TRANSACTION
    BEGIN TRY

   DECLARE @MsgId INT, @Msg VARCHAR(250),@IsDataExist bit = 0,@Maxalertid int=0
   IF @actionType =1 --add sitealert--
   BEGIN
	   IF EXISTS(SELECT 'X' FROM [mas].[alert_info] with (nolock) WHERE Lower(alert_code) = Lower(@alert_code))
		BEGIN
			SET @IsDataExist = 1
			SET @MsgId = 0
			SET @Msg = 'Alert Short Name Already Exists.'
		END		
		

		
	 IF (@IsDataExist = 0)
          BEGIN
		   set @Maxalertid= (select max(alert_id)+1 from mas.alert_info)

				 INSERT INTO [mas].[alert_info]([alert_id],[alert_set_val],[alert_clear_val],
									  [alert_desc],[ref_alert_severity],[alert_code],
									  [ref_device],[is_active],[gateway_type_list],[battery_type_id],[created_by],[created_date],[from_device])

				VALUES(@Maxalertid,
			       CASE WHEN @alert_set_val IS NULL THEN NULL ELSE @alert_set_val END,
				   CASE WHEN @alert_clear_val IS NULL THEN NULL ELSE @alert_clear_val END,
				  @alert_desc,@ref_alert_severity,@alert_code,@ref_device,@is_active,@gateway_type_list,@battery_type_id,@created_by,getdate(),0)

				SET @MsgId = 1
				SET @Msg = 'Alert Info Created Successfully.'
        END
   END

   IF @actionType =2 --Edit sitealert--
	BEGIN

	
		   UPDATE [mas].[alert_info]
            SET alert_desc=@alert_desc ,
			 alert_set_val = CASE WHEN @alert_set_val IS NULL THEN NULL ELSE @alert_set_val END,
             alert_clear_val = CASE WHEN @alert_clear_val IS NULL THEN NULL ELSE @alert_clear_val END,
			ref_alert_severity=@ref_alert_severity,
			ref_device=@ref_device,
			alert_code=@alert_code,
			is_active=@is_active,
			gateway_type_list = @gateway_type_list,
			@battery_type_id = battery_type_id,
			updated_by=@created_by,
			updated_date=getdate()
            WHERE  alert_id = @alert_id 
       
				SET @MsgId = 3
				SET @Msg = 'Alert Info Updated Successfully.'
        END
   
   IF @actionType =3 --Delete site--
	 BEGIN
           UPDATE  [mas].[alert_info]
            SET    is_active=@is_active,
			updated_by=@created_by,
			updated_date=getdate()
            WHERE  alert_id = @alert_id 

			SET @MsgId = 4
				SET @Msg = 'Alert Info Status Updated Successfully.'
        END
--====== Get User Site info start =======
 
 
--====== Get User Site  info status end =======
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



  
