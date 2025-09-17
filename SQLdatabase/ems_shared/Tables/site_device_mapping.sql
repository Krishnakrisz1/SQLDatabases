CREATE TABLE [mas].[site_device_mapping] (
    [site_device_map_id]   INT          IDENTITY (1, 1) NOT NULL,
    [site_device_id]       INT          NOT NULL,
    [site_id]              INT          NULL,
    [site_code]            VARCHAR (64) NOT NULL,
    [controller_id]        INT          NULL,
    [controller_code]      VARCHAR (64) NULL,
    [site_power_device_id] INT          NULL,
    [is_available]         BIT          CONSTRAINT [DF_site_device_mapp_is_available] DEFAULT ((0)) NULL,
    [is_deleted]           BIT          CONSTRAINT [DF_site_device_mapp_is_deleted] DEFAULT ((0)) NULL,
    [received_on]          DATETIME     NULL,
    [received_on_utc]      DATETIME     NULL,
    CONSTRAINT [PK_site_device_map_id] PRIMARY KEY CLUSTERED ([site_device_map_id] ASC)
);

