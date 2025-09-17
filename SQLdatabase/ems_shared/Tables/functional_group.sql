CREATE TABLE [mas].[functional_group] (
    [s_no]          INT          IDENTITY (1, 1) NOT NULL,
    [func_group_id] INT          NOT NULL,
    [func_group]    VARCHAR (30) NULL,
    [is_deleted]    BIT          CONSTRAINT [DF_functional_group_is_deleted] DEFAULT ((0)) NULL,
    [created_by]    VARCHAR (25) NULL,
    [created_date]  DATETIME     CONSTRAINT [DF_functional_group_created_date] DEFAULT (getdate()) NULL,
    [updated_by]    VARCHAR (25) NULL,
    [updated_date]  DATETIME     NULL,
    CONSTRAINT [PK_functional_group] PRIMARY KEY CLUSTERED ([func_group_id] ASC)
);

