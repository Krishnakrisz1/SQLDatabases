CREATE TABLE [mas].[site_cabin_mapping] (
    [site_cabin_map_id] INT          IDENTITY (1, 1) NOT NULL,
    [site_cabin_id]     INT          NOT NULL,
    [site_id]           INT          NULL,
    [site_code]         VARCHAR (64) NOT NULL,
    [is_available]      BIT          NULL,
    [is_deleted]        BIT          CONSTRAINT [DF_site_cabin_mapp_is_deleted] DEFAULT ((0)) NULL,
    [created_by]        INT          NULL,
    [created_date]      DATETIME     CONSTRAINT [DF_site_cabin_created_date] DEFAULT (getdate()) NULL,
    [updated_by]        INT          NULL,
    [updated_date]      DATETIME     NULL,
    CONSTRAINT [PK_site_cabin_map_id] PRIMARY KEY CLUSTERED ([site_cabin_map_id] ASC)
);

