--EXEC [mas].[usp_company_info_cred_opt] 1, 'asd', 'asd', 'coimbatore', 'CountryCode','3465465',2,'2346465', 'eatgad',2

--Exec [mas].[usp_company_info_cred_opt] 3277, 'asd','awdcsdf','covai','we','124235665',2,'34654787843','asd',41

--select * from [mas].[company_info]
CREATE procedure [mas].[usp_company_info_cred_opt]
(
--Declare
@userId int = '',
@short_name varchar(10)='',
@company_name varchar(100)='',
@company_address varchar(350) = '',
@country_code varchar(10) = '',
@contact_number varchar(10) = '', 
@mode int =0, -- 1 Add 2 Edit 3 Delete
@landline_number varchar(20)='',
@logo_path varchar(1000) = '',
@is_activestatus bit, -- 0 Active 1 Inactive
@company_id int=0
)
AS
BEGIN
DECLARE @maxVal INT,@maxCompanyId INT;
	DECLARE @MsgId INT, @Msg VARCHAR(250),@IsDataExist bit = 0;
	
	--BEGIN TRANSACTION
    --BEGIN TRY

	IF (@mode = 1)
		BEGIN
		IF EXISTS(SELECT 'X' FROM [mas].[company_info] WHERE Lower(company_name) = Lower(@company_name))
		BEGIN
			SET @IsDataExist = 1
			SET @MsgId = 0
			SET @Msg = 'Company already exists.'
		END
		IF (@IsDataExist = 0)
		BEGIN

		SELECT @maxCompanyId = ISNULL(max([company_id]),1) from [mas].[company_info] with (nolock);

            Set @company_id = @maxCompanyId + 1;
		
		--select * from [mas].[company_info]
				
			INSERT INTO [mas].[company_info] (company_id,company_name,company_address,short_name,country_code,contact_number,landline_number,logo_path,created_by)
			values(	@company_id,@company_name,@company_address,@short_name,@country_code,@contact_number,@landline_number,@logo_path,@userId);
										
			

			SET @MsgId = 1
			SET @Msg = 'Company Created Successfully.'
		
		END
		end

	
	 IF (@mode = 2) -- Edit mode
    BEGIN
        
                   UPDATE [mas].[company_info]
            SET
                company_name = @company_name,
                company_address = @company_address,
                short_name = @short_name,
                country_code = @country_code,
                contact_number = @contact_number,
                landline_number = @landline_number,
                logo_path = @logo_path,
				updated_by = @userId,
				updated_date = GETDATE()
               -- is_activestatus = @is_activestatus
            WHERE company_id = @company_id;

            SET @MsgId = 2;
            SET @Msg = 'Company Updated Successfully.';
                    
   
END

	 IF (@mode = 3) -- Delete mode
		BEGIN
       
           UPDATE [mas].[company_info]
            SET is_deleted = @is_activestatus,
				updated_by = @userId,
				updated_date = GETDATE()
            WHERE company_id = @company_id;

            SET @MsgId = 3;
            SET @Msg = 'Company Status Updated Successfully.';        
 
    
END



		SELECT @MsgId as MsgId,@Msg as Msg,@company_id as company_id;
END





--	COMMIT TRANSACTION
--	END TRY
--     BEGIN CATCH
--        IF (XACT_STATE() <> 0)
--            BEGIN
--                ROLLBACK TRANSACTION
--            END

--        SET @MsgId= -1 --ERROR_NUMBER()
--		SET @Msg=ERROR_MESSAGE()
		
--     END CATCH

--	Select @MsgId as MsgId, @Msg as Msg 
--END