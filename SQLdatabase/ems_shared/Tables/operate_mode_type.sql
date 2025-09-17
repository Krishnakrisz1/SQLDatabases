CREATE TABLE [mas].[operate_mode_type] (
    [s_no]               INT           IDENTITY (1, 1) NOT NULL,
    [operate_mode_id]    INT           NOT NULL,
    [operate_mode_name]  VARCHAR (128) NOT NULL,
    [operate_short_name] VARCHAR (64)  NULL,
    [is_deleted]         BIT           CONSTRAINT [DF_opt_mod_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_opt_mod_ld] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

