CREATE TABLE [mas].[site_mode] (
    [s_no]         INT          IDENTITY (1, 1) NOT NULL,
    [site_mode_id] INT          NOT NULL,
    [site_mode]    VARCHAR (30) NULL,
    [is_deleted]   BIT          CONSTRAINT [DF_site_mode_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_site_mode] PRIMARY KEY CLUSTERED ([site_mode_id] ASC)
);

