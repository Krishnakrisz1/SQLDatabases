CREATE TABLE [mas].[site_sensor_map_info] (
    [s_no]          INT          IDENTITY (1, 1) NOT NULL,
    [sensor_map_id] INT          NOT NULL,
    [ref_site]      INT          NULL,
    [ref_module_id] INT          NULL,
    [ref_column_id] INT          NULL,
    [ref_sensor_id] INT          NULL,
    [ref_alert]     INT          NULL,
    [is_display]    BIT          CONSTRAINT [DF_site_sensor_map_info_is_display] DEFAULT ((0)) NULL,
    [is_deleted]    BIT          CONSTRAINT [DF_site_sensor_map_info_is_deleted] DEFAULT ((0)) NULL,
    [created_by]    VARCHAR (25) NULL,
    [created_date]  DATETIME     CONSTRAINT [DF_site_sensor_map_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]    VARCHAR (25) NULL,
    [updated_date]  DATETIME     NULL,
    CONSTRAINT [PK_site_sensor_map_info] PRIMARY KEY CLUSTERED ([sensor_map_id] ASC)
);

