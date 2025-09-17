/*    
   Declare @type_table [mas].[typ_bulk_user_upload]    
    
   INSERT @type_table VALUES   
    ('devph@gmail.com','DevPH', 'FS','','IN-1019560,IN-1019561,IN-1019562','Male','','6112145645',NULL,NULL,NULL,NULL,0),
	('testrx@gmail.com','','QA','Service Provider','IN-1019571,IN-1019572,IN-1019573','Male','13-09-1970 00:00','9975234235',NULL,NULL,NULL,NULL,0),
	('developere@gmail.com',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'','TestDing','16-06-2023 08:00:00','16-06-2023 08:00:00',1),
	('testere@gmail.com',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'IN-1019576','',NULL,NULL,1)

   Exec [mas].[usp_bulk_user_import_validate] 1,@type_table    
    
*/    
    
CREATE Procedure [mas].[usp_bulk_user_import_validate]    
(    
	@user_id int = 0,    
	@type_table as [mas].[typ_bulk_user_upload] readonly    
)    
As    
BEGIN    

Declare @TotalRecords int = 0, @InsertedRecords int = 0,@UpdatedRecords int = 0, @ErrorRecords int = 0, @ExistsRecords int = 0;    
Declare @TotalRecordsExe int = 0, @InsertedRecordsExe int = 0,@UpdatedRecordsExe int = 0, @ErrorRecordsExe int = 0, @ExistsRecordsExe int = 0;    

-- Declare table variable
DECLARE @tblGender TABLE (
    ID INT identity(1,1),
	GendorShortName VARCHAR(5),
    GenderName VARCHAR(50)    
);

-- Insert data into the table variable
INSERT INTO @tblGender (GendorShortName, GenderName)
VALUES ('M', 'Male'),('F', 'Female'),('O', 'Others');
    
 -- Delete Exists Upload Records From Table     
  Delete From [mas].[bulk_user_upload] Where [UploadBy] = @user_id and Convert(date,[UploadDatetime]) < Convert(date,GETDATE());
        
 IF(Select COUNT(*) from @type_table) > 0    
 --IF(Select COUNT(*) from [mas].[bulk_user_upload]) > 0    
 BEGIN    
     
	 DECLARE @Upl_Unique_Id VARCHAR(64)
 Select @Upl_Unique_Id='Upl_' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT)) 
 --Select @Upl_Unique_Id

	Insert Into [mas].[bulk_user_upload]([EmailID],[Firstname],[Lastname],[Role],[Sites],[Gender],
	[DateOfBirth],[Mobile_No],[Device_ID],[IsStatus],[IsActive],[UploadDatetime],[UploadBy],[Upl_Unique_Id])
	
	Select [EmailID],[Firstname],[Lastname],[Role],[Sites],[Gender],
	[DateOfBirth],[Mobile_No],[Device_ID],1,1,GETDATE(),@user_id,@Upl_Unique_Id From @type_table where [Device_ID] = 0;
     
	--Insert Into [mas].[bulk_user_upload]([EmailID],[Site_Code],[Session_Start_Datetime],[Session_End_Datetime],
	--[Temporary_Password],[Device_ID],[IsStatus],[IsActive],[UploadDatetime],[UploadBy],[Upl_Unique_Id])

	--Select [EmailID],[Site_Code],[Session_Start_Datetime],[Session_End_Datetime],
	--[Temporary_Password],[Device_ID],0,1,GETDATE(),@user_id, @Upl_Unique_Id From @type_table where [Device_ID] = 1;	

    
 -- Trim Values     
      UPDATE [mas].[bulk_user_upload] SET    
		[EmailID] = LTRIM(RTRIM([EmailID])),
		[Firstname] = LTRIM(RTRIM([Firstname])),
		[Lastname] = LTRIM(RTRIM([Lastname])),
		[Role] = LTRIM(RTRIM([Role])),
		--[Site_Code] = LTRIM(RTRIM([Site_Code])),
		[Sites] = LTRIM(RTRIM([Sites])),
		[Gender] = LTRIM(RTRIM([Gender])),
		[DateOfBirth] = LTRIM(RTRIM([DateOfBirth])),
		[Mobile_No] = LTRIM(RTRIM([Mobile_No]))
		--[Session_Start_Datetime] = LTRIM(RTRIM([Session_Start_Datetime])),
		--[Session_End_Datetime]	 = LTRIM(RTRIM([Session_End_Datetime])),
		--[Temporary_Password]	 = LTRIM(RTRIM([Temporary_Password]))  
	Where [UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;
       
  --  Delete Empty Rows      
    DELETE FROM [mas].[bulk_user_upload]     
    WHERE [UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id  
	And	[EmailID]	 IS NULL
	And	[Firstname]	 IS NULL
	And	[Lastname]	 IS NULL
	And	[Role]	 IS NULL
	--And	[Site_Code]	 IS NULL
	And	[Sites]  IS NULL
	And	[Gender] IS NULL
	And	[DateOfBirth]	 IS NULL		
	And	[Mobile_No]	 IS NULL
	--And	[Session_Start_Datetime]  IS NULL
	--And	[Session_End_Datetime]	 IS NULL
	--And	[Temporary_Password] IS NULL;    
    
 -- Checking Mandatory fields column for portal user.  
     UPDATE [mas].[bulk_user_upload]  SET ValidateMessage = (
                 CASE    
                      WHEN ISNULL([EmailID],'') = ''    
                         THEN 'EmailID is mandatory.'    
           
                      WHEN ISNULL([Firstname],'') = ''    
                         THEN 'Firstname is mandatory.'    
           
                      WHEN ISNULL([Role],'') = ''    
                         THEN 'Role is mandatory.'    
                       
                      WHEN ISNULL([Sites],'') = ''    
                       THEN 'Sites is mandatory.'    
                   END)    
    Where [UploadBy] = @user_id and [Device_ID] = 0 and Upl_Unique_Id = @Upl_Unique_Id;    

	-- Checking Mandatory fields column for Exe user.  
    -- UPDATE [mas].[bulk_user_upload]  SET ValidateMessage = (
    --             CASE    
    --                  WHEN ISNULL([EmailID],'') = ''    
    --                     THEN 'EmailID is mandatory.'    
           
    --                  WHEN ISNULL([Temporary_Password],'') = ''    
    --                     THEN 'Temporary password is mandatory.'    
                                
    --                  WHEN ISNULL([Site_Code],'') = ''    
    --                   THEN 'site code is mandatory.'    
    --               END)    
    --Where [UploadBy] = @user_id and [Device_ID] = 1 and Upl_Unique_Id = @Upl_Unique_Id;   
       
  If Exists(Select * From [mas].[bulk_user_upload] Where DateOfBirth LIKE '%_-__%-__%' and [UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id and [Device_ID] = 0 AND ValidateMessage IS NULL)    
  Begin    
    UPDATE temp    
     Set temp.DateOfBirth = convert(date,DateOfBirth,105) --cast(DateOfBirth as date)    
     From [mas].[bulk_user_upload] as temp    
     Where temp.DateOfBirth LIKE '%_-__%-__%'    
     AND temp.ValidateMessage IS NULL    
     AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;      
  End    

  --If Exists(Select * From [mas].[bulk_user_upload] Where Session_Start_Datetime LIKE '%_-__%-__%' and [UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id and [Device_ID] = 1 AND ValidateMessage IS NULL)    
  --Begin    
  --  UPDATE temp    
  --   Set temp.Session_Start_Datetime = convert(datetime,Session_Start_Datetime,105)    
  --   From [mas].[bulk_user_upload] as temp    
  --   Where temp.Session_Start_Datetime LIKE '%_-__%-__%'    
  --   AND temp.ValidateMessage IS NULL    
  --   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;      
  --End

  --If Exists(Select * From [mas].[bulk_user_upload] Where Session_End_Datetime LIKE '%_-__%-__%' and [UploadBy] = @user_id and [Device_ID] = 1 AND ValidateMessage IS NULL)    
  --Begin    
  --  UPDATE temp    
  --   Set temp.Session_End_Datetime = convert(datetime,Session_End_Datetime,105)   
  --   From [mas].[bulk_user_upload] as temp    
  --   Where temp.Session_End_Datetime LIKE '%_-__%-__%'    
  --   AND temp.ValidateMessage IS NULL    
  --   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;      
  --End
    
    -- Checking other field data type based data in column         
 UPDATE temp SET temp.ValidateMessage = ( CASE                  
     WHEN (Firstname) IS NOT NULL AND (LEN(Firstname)) > 24    
      THEN 'Max length exceeds in Firstname.'
	 WHEN (Firstname) IS NOT NULL AND Replace(Firstname,' ','Space') LIKE '%[^A-Z]%'
	  THEN 'Firstname only allow alphabets.'

	   WHEN (Lastname) IS NOT NULL AND (LEN(Lastname)) > 24    
        THEN 'Max length exceeds in Lastname.'
	 WHEN (Lastname) IS NOT NULL AND Replace(Lastname,' ','Space') LIKE '%[^A-Z]%'
	  THEN 'Lastname only allow alphabets.'

     WHEN (Mobile_No) IS NOT NULL AND (LEN(Mobile_No)) > 10    
         THEN 'Max length exceeds in mobile number.'    
     WHEN (Mobile_No) IS NOT NULL AND (LEN(Mobile_No)) < 10    
       THEN 'Minimum 10 digit length of mobile number.'    
     WHEN (Mobile_No) IS NOT NULL AND ISNUMERIC(Replace(Replace(Mobile_No,'+','A'),'-','A') + '.0e0') = 0    
       THEN 'Mobile number not allow text.'    
         
     WHEN (DateOfBirth) IS NOT NULL AND ISDATE(DateOfBirth) = 0    
          THEN 'Date of birth is invalid. Format should be (dd-mm-yyyy).'
		  
	--WHEN (Session_Start_Datetime) IS NOT NULL AND ISDATE(Session_Start_Datetime) = 0    
 --         THEN 'Session start datetime is invalid. Format should be (dd-mm-yyyy HH:mm).'
		  
	--WHEN (Session_End_Datetime) IS NOT NULL AND ISDATE(Session_End_Datetime) = 0    
 --         THEN 'Session end datetime is invalid. Format should be (dd-mm-yyyy HH:mm).' 
		  
     WHEN (EmailID) IS NOT NULL AND (LEN(EmailID)) > 100     
       THEN 'Email Id exceeds in 100 character.'    
     WHEN (EmailID) IS NOT NULL AND (EmailID) NOT LIKE '%_@__%.__%'    
       THEN 'Email Id not valid address.'             

     --WHEN (Temporary_Password) IS NOT NULL AND (LEN(Temporary_Password)) > 25     
     --  THEN 'Temporary_Password exceeds in 25 character.'    

     WHEN (Gender) IS NOT NULL AND (LEN(Gender)) > 10     
       THEN 'Gender exceeds in 10 character.'        
      END)    
       From [mas].[bulk_user_upload] as temp    
       Where temp.ValidateMessage IS NULL    
       AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;      
       
   --Select ValidateMessage,IsStatus, * From [mas].[bulk_user_upload]    
   
   -- Check duplicate records in portal users 

      UPDATE temp SET temp.ValidateMessage ='Duplicate Record(s) are avaliable in the excel sheet.'    
		 from [mas].[bulk_user_upload] as temp    
		 Where temp.[UploadBy] = @user_id  and Upl_Unique_Id = @Upl_Unique_Id           
         AND temp.ValidateMessage IS NULL 
		 AND [Device_ID] = 0
         AND EXISTS (    
                SELECT t.EmailID,t.Firstname,t.Lastname,t.Role,
				t.[Sites],t.Gender,t.DateOfBirth,t.Mobile_No
                FROM [mas].[bulk_user_upload] t WHERE t.UploadBy = temp.UploadBy 
				AND [Device_ID] = 0 and Upl_Unique_Id = @Upl_Unique_Id
                    AND t.ValidateMessage IS NULL    
                    AND ISNULL(t.EmailID,'') = ISNULL(temp.EmailID,'')
					AND ISNULL(t.Firstname,'') = ISNULL(temp.Firstname,'')
					AND ISNULL(t.Lastname,'') = ISNULL(temp.Lastname,'')
					AND ISNULL(t.Role,'') = ISNULL(temp.Role,'')
					AND ISNULL(t.[Sites],'') = ISNULL(temp.[Sites],'')
					AND ISNULL(t.Gender,'') = ISNULL(temp.Gender,'')
					AND ISNULL(t.DateOfBirth,'') = ISNULL(temp.DateOfBirth,'')
					AND ISNULL(t.Mobile_No,'') = ISNULL(temp.Mobile_No,'') 
					
                GROUP BY t.EmailID,t.Firstname,t.Lastname,t.Role,
				t.[Sites],t.Gender,t.DateOfBirth,t.Mobile_No HAVING COUNT (*) > 1);  
				
	-- Check duplicate records in exe users 

   --   UPDATE temp SET temp.ValidateMessage ='Duplicate Record(s) are avaliable in the excel sheet.'    
		 --from [mas].[bulk_user_upload] as temp    
		 --Where temp.[UploadBy] = @user_id  and Upl_Unique_Id = @Upl_Unique_Id           
   --      AND temp.ValidateMessage IS NULL  
		 --AND [Device_ID] = 1
   --      AND EXISTS (    
   --             SELECT t.EmailID,t.Site_Code,t.Session_Start_Datetime,
			--	t.Session_End_Datetime,t.Temporary_Password
   --             FROM [mas].[bulk_user_upload] t WHERE t.UploadBy = temp.UploadBy 
			--	AND [Device_ID] = 1 and Upl_Unique_Id = @Upl_Unique_Id
   --                 AND t.ValidateMessage IS NULL    
   --                 AND ISNULL(t.EmailID,'') = ISNULL(temp.EmailID,'')
			--		AND ISNULL(t.Site_Code,'') = ISNULL(temp.Site_Code,'')
			--		AND ISNULL(t.Session_Start_Datetime,'') = ISNULL(temp.Session_Start_Datetime,'')
			--		AND ISNULL(t.Session_End_Datetime,'') = ISNULL(temp.Session_End_Datetime,'')
			--		AND ISNULL(t.Temporary_Password,'') = ISNULL(temp.Temporary_Password,'')
					
   --             GROUP BY t.EmailID,t.Site_Code,t.Session_Start_Datetime,
			--	t.Session_End_Datetime,t.Temporary_Password HAVING COUNT (*) > 1);  
    
  --Select * From [mas].[bulk_user_upload] Where [UploadBy] = @user_id;    
          
   UPDATE temp SET temp.ValidateMessage ='Duplicate Records in Phone Number.'    
   from [mas].[bulk_user_upload] as temp    
   Where temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id            
   AND temp.ValidateMessage IS NULL    
   AND EXISTS (    
		SELECT t.Mobile_No    
		FROM [mas].[bulk_user_upload] t    
		WHERE t.UploadBy = temp.UploadBy
		and t.Upl_Unique_Id = temp.Upl_Unique_Id
        AND t.ValidateMessage IS NULL    
        AND ISNULL(t.Mobile_No,'') = ISNULL(temp.Mobile_No,'')    
        GROUP BY t.Mobile_No HAVING COUNT (t.Mobile_No) > 1);    
        
   --- master data check the value     
  UPDATE temp SET temp.ValidateMessage = 'Invalid Gender.'    
  from [mas].[bulk_user_upload] as temp    
       WHERE NOT EXISTS (    
                SELECT ged.GenderName FROM @tblGender ged    
                 WHERE Lower(LTRIM(RTRIM(ged.GenderName))) =  Lower(LTRIM(RTRIM(temp.Gender))))             
         AND temp.[Gender] IS NOT NULL    
   AND temp.ValidateMessage IS NULL    
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id    
    
  UPDATE temp SET temp.ValidateMessage = 'Invalid Role.'    
  from [mas].[bulk_user_upload] as temp    
       WHERE NOT EXISTS (    
                SELECT ur.role_name FROM [mas].[user_role] as ur    
                 WHERE ur.is_deleted = 0    
                 AND Lower(LTRIM(RTRIM(ur.role_name))) = Lower(LTRIM(RTRIM(temp.Role))))    
         AND temp.Role IS NOT NULL    
   AND temp.ValidateMessage IS NULL    
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id    
    
  --UPDATE temp SET temp.ValidateMessage = 'Invalid Site Code.'    
  --from [mas].[bulk_user_upload] as temp    
  --     WHERE NOT EXISTS (    
  --              SELECT si.site_id FROM [mas].[site_info] si
  --               WHERE si.is_deleted = 0    
  --               AND Lower(si.site_short_name) =  Lower(temp.[Site_Code]))             
  --       AND temp.[Site_Code] IS NOT NULL    
  -- AND temp.ValidateMessage IS NULL    
  -- AND temp.[UploadBy] = @user_id AND [Device_ID] = 1 and Upl_Unique_Id = @Upl_Unique_Id;    
      
   UPDATE temp SET temp.ValidateMessage = 'Invalid Site Name.'    
   from [mas].[bulk_user_upload] as temp    
       WHERE NOT EXISTS (    
             SELECT si.site_id FROM [mas].[site_info] si
             WHERE si.is_deleted = 0       
             AND si.site_name In(SELECT value FROM STRING_SPLIT(temp.[Sites], ',')))    
         AND temp.[Sites] IS NOT NULL    
   AND temp.ValidateMessage IS NULL    
   AND temp.[UploadBy] = @user_id AND [Device_ID] = 0 and Upl_Unique_Id = @Upl_Unique_Id;    
           
  --- master data check and update id value.
  
  UPDATE temp SET temp.[ref_gender] = ged.GendorShortName
  From [mas].[bulk_user_upload] as temp    
   Join @tblGender ged On Lower(LTRIM(RTRIM(ged.GenderName))) = Lower(LTRIM(RTRIM(temp.Gender)))    
   Where temp.[Gender] IS NOT NULL    
   AND temp.ValidateMessage IS NULL       
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;    
    
   UPDATE temp SET temp.ref_role_id = ur.role_id
   from [mas].[bulk_user_upload] as temp    
   Join [mas].[user_role] ur ON Lower(LTRIM(RTRIM(ur.role_name))) = Lower(LTRIM(RTRIM(temp.Role)))    
   Where temp.Role IS NOT NULL    
   AND temp.ValidateMessage IS NULL          
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;    
    
   --UPDATE temp SET temp.[site_id] = si.site_id                                                                  
   --from [mas].[bulk_user_upload] as temp    
   --Join  [mas].[site_info] si On Lower(si.site_short_name) =  Lower(temp.Site_Code)    
   --Where temp.[Site_Code] IS NOT NULL         
   --AND temp.ValidateMessage IS NULL    
   --AND si.is_deleted = 0
   --AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;    
      
	UPDATE temp
	SET temp.[multi_site_id] = (
		SELECT STRING_AGG(si.site_id, ',')
		FROM [mas].[site_info] si
		WHERE LOWER(si.site_name) IN (
			SELECT value
			FROM STRING_SPLIT(temp.[Sites], ',')
		)
			AND si.is_deleted = 0
	)
	FROM [mas].[bulk_user_upload] AS temp
	WHERE temp.[Sites] IS NOT NULL
		AND temp.ValidateMessage IS NULL
		AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;
   
     
    
 ---- If Already Exists Check    
    
  UPDATE temp SET temp.IsStatus = 2,
  temp.ValidateMessage = 'Email Id Already Exists.'    
   from [mas].[bulk_user_upload] as temp    
       WHERE EXISTS (    
                SELECT * FROM [mas].[user_info] tmp    
                 WHERE tmp.user_mail_id = temp.EmailID)             
         AND temp.ValidateMessage IS NULL    
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;    
    
  --UPDATE temp SET temp.IsStatus = 2,
  --temp.ValidateMessage = 'Site '+ temp.Site_Code+' Already Exists.'    
  -- from [mas].[bulk_user_upload] as temp    
  --     WHERE EXISTS ( 	   
  --              SELECT * FROM mas.group_site_map_info tmp    
  --               WHERE tmp.is_deleted = 0    
  --               AND tmp.ref_site = temp.site_id
		--		 and ref_user in (Select s_no from mas.user_info where is_deleted = 0 and device_id = 1)
		--		 )             
  --       AND temp.ValidateMessage IS NULL    
		-- AND temp.[UploadBy] = @user_id and Device_ID = 1 and Upl_Unique_Id = @Upl_Unique_Id;    
            
             END;   -- END IF         	  

    UPDATE temp SET temp.IsStatus = 0 from [mas].[bulk_user_upload] as temp    
   Where temp.ValidateMessage IS NOT NULL    
   And temp.IsStatus != 2    
   AND temp.[UploadBy] = @user_id and Upl_Unique_Id = @Upl_Unique_Id;    
    
--===========Validation Logic End Here =================

	DECLARE @tblTmpPortalUser VARCHAR(50), @tblTmpExeUser  VARCHAR(50)
	Select @tblTmpPortalUser='tblTmpPortalUser' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))   
	Select @tblTmpExeUser='tblTmpExeUser'+CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))   
	         
	DROP TABLE IF EXISTS #@tblTmpPortalUser;  
	--DROP TABLE IF EXISTS #@tblTmpExeUser;  
	
	--========  Portal User ==========

	Select ROW_NUMBER() Over(Order by S_No) as Row_No, S_No,EmailID,Firstname,Lastname,Role,ref_role_id,Site_Code,site_id,Sites,multi_site_id,Gender,ref_gender,
	DateOfBirth,Mobile_No,Session_Start_Datetime,Session_End_Datetime,Temporary_Password,Device_ID,ValidateMessage,IsStatus,IsActive,UploadDatetime,UploadBy
	Into #@tblTmpPortalUser
	from [mas].[bulk_user_upload] Where [UploadBy] = @user_id  and Upl_Unique_Id = @Upl_Unique_Id
	and  ValidateMessage IS NULL -- and Device_ID = 0

	--Select * from [mas].[bulk_user_upload] Where [UploadBy] = @user_id  and Upl_Unique_Id = @Upl_Unique_Id
	--========  Exe User ==========

	--Select ROW_NUMBER() Over(Order by S_No) as Row_No, S_No,EmailID,Firstname,Lastname,User_Role,ref_role_id,Site_Code,site_id,Multiple_Site_Code,multi_site_id,Gender,ref_gender,
	--DateOfBirth,Mobile_No,Session_Start_Datetime,Session_End_Datetime,Temporary_Password,Device_ID,ValidateMessage,IsStatus,IsActive,UploadDatetime,UploadBy
	--Into #@tblTmpExeUser
	--from [mas].[bulk_user_upload] Where [UploadBy] = @user_id and Device_ID = 1 and IsStatus = 1;    

	Declare @PortLoop int = 1, @ExeLoop int = 1;
	Declare @PortCnt int = 0, @ExeCnt int = 0;

	Select @PortCnt = Isnull(Count(*),0) From #@tblTmpPortalUser;
	--Select @ExeCnt = Isnull(Count(*),0) From #@tblTmpExeUser;

	-- Create a table variable to store the result set
	DECLARE @ResultTable TABLE (
		MsgId INT,
		Msg VARCHAR(max)
	);

-- Declare a variable to store the return value
DECLARE @ReturnValue INT;

-- Retrieve the result set and return value
--SELECT * FROM #@tblTmpPortalUser;

--SELECT @ReturnValue;	

	While(@PortLoop <= @PortCnt)
	Begin 

	Declare
	@s_no int = 0,
	@mode_id int = 0,
	@device_id	int = 0,
	@user_key varchar(64) = '',
	@user_code varchar(32)='',
	@ref_role_id	int = 0,
	@user_first_name varchar(64) = '',
	@user_last_name	varchar(64) = '',
	@user_gender varchar(64) = '',
	@user_dob date = '',
	@ref_company_type int = 0,
	@user_mobile_no	varchar(64) = '',
	@user_mail_id varchar(64) = '',
	@is_password_expired bit = 0,
	@password_expired_on datetime = '',
	@user_temp_password	varchar(64) = '',
	@password_expired_off datetime = '',	
	@is_deleted bit = 0,
	@site_access_ids nvarchar(max) = '';

	--Select * from #@tblTmpPortalUser Where Row_No = @PortLoop

	Select 
	@s_no = S_No,
	@mode_id=1,
	@device_id	= Device_ID,
	@user_key = '',
	@user_code ='',
	@ref_role_id = ref_role_id,
	@user_first_name = Firstname,
	@user_last_name	= Lastname,
	@user_gender = ref_gender,
	@user_dob= DateOfBirth,
	@ref_company_type = 1,
	@user_mobile_no	= Mobile_No,
	@user_mail_id	= EmailID,
	@is_password_expired = 0,
	@password_expired_on = Session_Start_Datetime,
	@user_temp_password	= Temporary_Password,
	@password_expired_off = Session_End_Datetime,	
	@is_deleted = 0,
	@site_access_ids = Isnull(multi_site_id,site_id)
	from #@tblTmpPortalUser Where Row_No = @PortLoop;

	-- Clear the data every row
	Delete from @ResultTable;

	-- Execute the stored procedure and insert the result into the table variable
	INSERT INTO @ResultTable (MsgId, Msg)
	EXEC @ReturnValue = [mas].[usp_user_info_cred_opt] @mode_id,@device_id,@user_key,@user_code,@ref_role_id,@user_first_name,@user_last_name,@user_gender,@user_dob,
	@ref_company_type, @user_mobile_no,@user_mail_id,@is_password_expired,@password_expired_on,@user_temp_password,@password_expired_off,@user_id, @is_deleted,@site_access_ids;

	If Exists(Select * from @ResultTable where MsgId != 1)
	begin
	   Declare @ErrorMsg varchar(max)='', @MsgId int;
	   Select @ErrorMsg = Msg from @ResultTable where MsgId != 1;
	   Update mas.bulk_user_upload set IsStatus = 0 , ValidateMessage = @ErrorMsg Where S_No = @s_no;
	end

	Set @PortLoop = @PortLoop + 1;

	End

	
 Select @TotalRecords = Isnull(COUNT(*),0) from [mas].[bulk_user_upload] Where UploadBy = @user_id and Upl_Unique_Id = @Upl_Unique_Id;-- and device_id = 0;    
    
 Select @ExistsRecords = Isnull(COUNT(*),0) from [mas].[bulk_user_upload] Where UploadBy = @user_id and Upl_Unique_Id = @Upl_Unique_Id and IsStatus = 2; -- and device_id = 0;   
    
 Select @InsertedRecords = Isnull(COUNT(*),0) from [mas].[bulk_user_upload] Where UploadBy = @user_id and Upl_Unique_Id = @Upl_Unique_Id and IsStatus = 1; -- and device_id = 0;    
    
 Select @ErrorRecords = Isnull(COUNT(*),0) from [mas].[bulk_user_upload] Where UploadBy = @user_id and Upl_Unique_Id = @Upl_Unique_Id and IsStatus = 0; -- and device_id = 0;    
    
  
 --Select @TotalRecordsExe = Isnull(COUNT(*),0) from [mas].[bulk_user_upload] Where UploadBy = @user_id and Upl_Unique_Id = @Upl_Unique_Id and device_id = 1;    
    
 --Select @ExistsRecordsExe = Isnull(COUNT(*),0) from [mas].[bulk_user_upload] Where UploadBy = @user_id and Upl_Unique_Id = @Upl_Unique_Id and IsStatus = 2 and device_id = 1;   
    
 --Select @InsertedRecordsExe = Isnull(COUNT(*),0) from [mas].[bulk_user_upload] Where UploadBy = @user_id and Upl_Unique_Id = @Upl_Unique_Id and IsStatus = 1 and device_id = 1;    
    
 --Select @ErrorRecordsExe = Isnull(COUNT(*),0) from [mas].[bulk_user_upload] Where UploadBy = @user_id and Upl_Unique_Id = @Upl_Unique_Id and IsStatus = 0 and device_id = 1;    
   
   Select @TotalRecords As TotalRecords, @InsertedRecords As InsertedRecords,@UpdatedRecords As UpdatedRecords,    
	@ErrorRecords As ErrorRecords, @ExistsRecords As ExistsRecords, 'TotalReport' As TableName

	Select [ValidateMessage], [EmailID],[Firstname],[Lastname],[Role],[Sites],[Gender],
	[DateOfBirth],[Mobile_No], 'PortalUsers' as [SheetName] 
	From [mas].[bulk_user_upload] 
	where [Device_ID] = 0 and UploadBy = @user_id and Upl_Unique_Id = @Upl_Unique_Id and IsStatus != 1;
     
	--Select [ValidateMessage], [EmailID],[Site_Code],[Temporary_Password],[Session_Start_Datetime],
	--[Session_End_Datetime],'ExeUsers' as [SheetName] From [mas].[bulk_user_upload] 
	--where [Device_ID] = 1 and UploadBy = @user_id and Upl_Unique_Id = @Upl_Unique_Id and IsStatus != 1;  

	
	--Select @TotalRecordsExe As TotalRecords, @InsertedRecordsExe As InsertedRecords,@UpdatedRecordsExe As UpdatedRecords,    
	--@ErrorRecordsExe As ErrorRecords, @ExistsRecordsExe As ExistsRecords   
	
 DROP TABLE #@tblTmpPortalUser;  
 --DROP TABLE #@tblTmpExeUser; 
    
END;
