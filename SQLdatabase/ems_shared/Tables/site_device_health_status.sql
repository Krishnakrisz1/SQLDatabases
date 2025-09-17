CREATE TABLE [mas].[site_device_health_status] (
    [site_device_health_id] INT          IDENTITY (1, 1) NOT NULL,
    [site_health_status_id] INT          NOT NULL,
    [site_health_status]    VARCHAR (64) NOT NULL,
    [site_down_minuts_min]  DECIMAL (18) NULL,
    [site_down_minuts_max]  DECIMAL (18) NULL,
    [country_time_zone_id]  INT          NULL,
    [is_deleted]            BIT          CONSTRAINT [DF_site_device_health_is_deleted] DEFAULT ((0)) NULL,
    [created_by]            INT          NULL,
    [created_date]          DATETIME     NULL,
    [updated_by]            INT          NULL,
    [updated_date]          DATETIME     NULL,
    CONSTRAINT [PK_site_device_health_id] PRIMARY KEY CLUSTERED ([site_device_health_id] ASC)
);

