CREATE TABLE [mas].[site_asset_info] (
    [s_no]            INT          IDENTITY (1, 1) NOT NULL,
    [site_asset_id]   INT          NOT NULL,
    [ref_site]        INT          NULL,
    [ref_asset_type]  INT          NULL,
    [site_asset_code] VARCHAR (10) NULL,
    [site_asset_name] VARCHAR (30) NULL,
    [is_deleted]      BIT          CONSTRAINT [DF_site_asset_info_is_deleted] DEFAULT ((0)) NULL,
    [created_by]      VARCHAR (25) NULL,
    [created_date]    DATETIME     CONSTRAINT [DF_site_asset_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]      VARCHAR (25) NULL,
    [updated_date]    DATETIME     NULL,
    CONSTRAINT [PK_site_asset_info] PRIMARY KEY CLUSTERED ([site_asset_id] ASC)
);

