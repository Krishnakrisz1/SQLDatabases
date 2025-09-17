CREATE TABLE [mas].[site_type] (
    [s_no]         INT          IDENTITY (1, 1) NOT NULL,
    [site_type_id] INT          NOT NULL,
    [site_type]    VARCHAR (30) NULL,
    [is_deleted]   BIT          CONSTRAINT [DF_site_type_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_site_type] PRIMARY KEY CLUSTERED ([site_type_id] ASC)
);

