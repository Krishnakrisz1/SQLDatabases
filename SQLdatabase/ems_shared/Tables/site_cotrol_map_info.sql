CREATE TABLE [mas].[site_cotrol_map_info] (
    [s_no]           INT          IDENTITY (1, 1) NOT NULL,
    [control_map_id] INT          NOT NULL,
    [ref_site]       INT          NULL,
    [ref_module_id]  INT          NULL,
    [ref_column_id]  INT          NULL,
    [ref_site_asset] INT          NULL,
    [control_action] INT          NULL,
    [is_deleted]     BIT          CONSTRAINT [DF_site_cotrol_map_info_is_deleted] DEFAULT ((0)) NULL,
    [created_by]     VARCHAR (25) NULL,
    [created_date]   DATETIME     CONSTRAINT [DF_site_cotrol_map_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]     VARCHAR (25) NULL,
    [updated_date]   DATETIME     NULL,
    CONSTRAINT [PK_site_cotrol_map_info] PRIMARY KEY CLUSTERED ([control_map_id] ASC)
);

