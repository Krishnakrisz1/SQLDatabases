CREATE TABLE [mas].[security_device_mapping] (
    [security_device_map_id] INT            IDENTITY (1, 1) NOT NULL,
    [hash_key]               VARCHAR (512)  NOT NULL,
    [android_device_id]      VARCHAR (1024) NOT NULL,
    [site_id]                INT            NULL,
    [site_code]              VARCHAR (64)   NULL,
    [last_check_at_utc]      DATETIME       NULL,
    [is_deleted]             BIT            CONSTRAINT [DF_security_device_map_is_deleted] DEFAULT ((0)) NULL,
    [created_by]             INT            NULL,
    [created_date]           DATETIME       NULL,
    [updated_by]             INT            NULL,
    [updated_date]           DATETIME       NULL,
    [aggregator_ip]          VARCHAR (15)   NOT NULL,
    [cabina_controller_ip]   VARCHAR (15)   NOT NULL,
    [cabinb_controller_ip]   VARCHAR (15)   NULL,
    [router_ip]              VARCHAR (15)   NULL,
    [poc3_ip]                VARCHAR (15)   NOT NULL,
    [data_frequency]         INT            NULL,
    [site_details_json]      NVARCHAR (MAX) NULL,
    [firmware_version]       VARCHAR (20)   NULL,
    [installed_date]         DATETIME       NULL,
    CONSTRAINT [PK_security_device_map_id] PRIMARY KEY CLUSTERED ([security_device_map_id] ASC)
);

