CREATE TABLE [mas].[site_cabin_type] (
    [s_no]                  INT          IDENTITY (1, 1) NOT NULL,
    [cabin_type_id]         INT          NOT NULL,
    [cabin_type]            VARCHAR (20) NULL,
    [cabin_type_short_name] VARCHAR (20) NULL,
    [is_deleted]            BIT          CONSTRAINT [DF_cabin_type_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_cabin_type] PRIMARY KEY CLUSTERED ([cabin_type_id] ASC)
);

