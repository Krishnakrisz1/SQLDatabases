CREATE TABLE [mas].[functional_sub_group] (
    [s_no]              INT          IDENTITY (1, 1) NOT NULL,
    [func_sub_group_id] INT          NOT NULL,
    [func_sub_group]    VARCHAR (30) NULL,
    [ref_func_group]    INT          NOT NULL,
    [is_deleted]        BIT          CONSTRAINT [DF_functional_sub_group_is_deleted] DEFAULT ((0)) NULL,
    [created_by]        VARCHAR (25) NULL,
    [created_date]      DATETIME     CONSTRAINT [DF_functional_sub_group_created_date] DEFAULT (getdate()) NULL,
    [updated_by]        VARCHAR (25) NULL,
    [updated_date]      DATETIME     NULL,
    CONSTRAINT [PK_functional_sub_group] PRIMARY KEY CLUSTERED ([func_sub_group_id] ASC)
);

