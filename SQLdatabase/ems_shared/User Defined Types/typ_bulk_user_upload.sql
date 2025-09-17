CREATE TYPE [mas].[typ_bulk_user_upload] AS TABLE (
    [EmailID]     NVARCHAR (256) NULL,
    [Firstname]   NVARCHAR (256) NULL,
    [Lastname]    NVARCHAR (256) NULL,
    [Role]        NVARCHAR (256) NULL,
    [Sites]       NVARCHAR (MAX) NULL,
    [Gender]      NVARCHAR (256) NULL,
    [DateOfBirth] NVARCHAR (256) NULL,
    [Mobile_No]   NVARCHAR (256) NULL,
    [Device_ID]   INT            NULL);

