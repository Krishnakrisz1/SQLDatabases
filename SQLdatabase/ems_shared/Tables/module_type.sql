CREATE TABLE [mas].[module_type] (
    [s_no]           INT          IDENTITY (1, 1) NOT NULL,
    [module_type_id] INT          NOT NULL,
    [module_type]    VARCHAR (30) NULL,
    [is_deleted]     BIT          CONSTRAINT [DF_module_type_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_module_type] PRIMARY KEY CLUSTERED ([module_type_id] ASC)
);

