CREATE TABLE [mas].[module_info] (
    [s_no]            INT           IDENTITY (1, 1) NOT NULL,
    [module_id]       INT           NOT NULL,
    [module_name]     VARCHAR (30)  NULL,
    [ref_module_type] INT           NOT NULL,
    [module_desc]     VARCHAR (250) NOT NULL,
    [module_comm_id]  INT           NULL,
    [total_reg]       INT           NULL,
    [total_params]    INT           NULL,
    [start_reg]       INT           NULL,
    [end_reg]         INT           NULL,
    [is_split]        BIT           CONSTRAINT [DF_module_info_is_split] DEFAULT ((0)) NULL,
    [split_len]       INT           NULL,
    [is_deleted]      BIT           CONSTRAINT [DF_module_info_is_deleted] DEFAULT ((0)) NULL,
    [created_by]      VARCHAR (25)  NULL,
    [created_date]    DATETIME      CONSTRAINT [DF_module_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]      VARCHAR (25)  NULL,
    [updated_date]    DATETIME      NULL,
    CONSTRAINT [PK_module_info] PRIMARY KEY CLUSTERED ([module_id] ASC)
);

