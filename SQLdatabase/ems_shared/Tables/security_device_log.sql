CREATE TABLE [mas].[security_device_log] (
    [security_device_log_id] INT            IDENTITY (1, 1) NOT NULL,
    [hash_key]               VARCHAR (512)  NOT NULL,
    [android_device_id]      VARCHAR (1024) NOT NULL,
    [received_on]            DATETIME       NULL,
    [received_on_utc]        DATETIME       NULL,
    [site_details_json]      NVARCHAR (MAX) NULL,
    CONSTRAINT [PK_security_device_log_id] PRIMARY KEY CLUSTERED ([security_device_log_id] ASC)
);

