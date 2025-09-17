CREATE TABLE [mas].[site_device_type] (
    [site_device_type_id] INT           IDENTITY (1, 1) NOT NULL,
    [site_device_title]   NVARCHAR (50) NULL,
    [site_device_id]      INT           NOT NULL,
    [site_device_name]    VARCHAR (64)  NULL,
    [is_deleted]          BIT           CONSTRAINT [DF_site_device_is_deleted] DEFAULT ((0)) NULL,
    [created_by]          INT           NULL,
    [created_date]        DATETIME      NULL,
    [updated_by]          INT           NULL,
    [updated_date]        DATETIME      NULL,
    [ref_module_id]       INT           NULL,
    CONSTRAINT [PK_site_device_type_id] PRIMARY KEY CLUSTERED ([site_device_type_id] ASC)
);

