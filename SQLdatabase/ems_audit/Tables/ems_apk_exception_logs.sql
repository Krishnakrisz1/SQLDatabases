CREATE TABLE [trans].[ems_apk_exception_logs] (
    [s_no]        INT            IDENTITY (1, 1) NOT NULL,
    [site_code]   VARCHAR (30)   NOT NULL,
    [message]     NVARCHAR (MAX) NOT NULL,
    [received_on] DATETIME       NOT NULL,
    [logged_on]   DATETIME       CONSTRAINT [DF_Logged_on_Timestamp] DEFAULT (getdate()) NOT NULL,
    CONSTRAINT [PK__APK_Logs] PRIMARY KEY CLUSTERED ([s_no] DESC)
);

