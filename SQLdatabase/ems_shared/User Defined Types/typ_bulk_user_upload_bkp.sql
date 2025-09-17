CREATE TYPE [mas].[typ_bulk_user_upload_bkp] AS TABLE (
    [EmailID]                NVARCHAR (256) NULL,
    [Firstname]              NVARCHAR (256) NULL,
    [Lastname]               NVARCHAR (256) NULL,
    [User_Role]              NVARCHAR (256) NULL,
    [Multiple_Site_Code]     NVARCHAR (MAX) NULL,
    [Gender]                 NVARCHAR (256) NULL,
    [DateOfBirth]            NVARCHAR (256) NULL,
    [Mobile_No]              NVARCHAR (256) NULL,
    [Site_Code]              NVARCHAR (256) NULL,
    [Temporary_Password]     NVARCHAR (256) NULL,
    [Session_Start_Datetime] NVARCHAR (256) NULL,
    [Session_End_Datetime]   NVARCHAR (256) NULL,
    [Device_ID]              INT            NULL);

