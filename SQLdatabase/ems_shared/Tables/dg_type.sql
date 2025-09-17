CREATE TABLE [mas].[dg_type] (
    [s_no]       INT          IDENTITY (1, 1) NOT NULL,
    [dg_type_id] INT          NOT NULL,
    [dg_type]    VARCHAR (30) NULL,
    [is_deleted] BIT          CONSTRAINT [DF_dg_type_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_dg_type] PRIMARY KEY CLUSTERED ([dg_type_id] ASC)
);

