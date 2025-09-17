CREATE TABLE [mas].[group_user_map_info] (
    [s_no]                INT          IDENTITY (1, 1) NOT NULL,
    [gu_map_id]           INT          NOT NULL,
    [ref_func_sub_group]  INT          NULL,
    [ref_cluster]         INT          NULL,
    [ref_user]            INT          NULL,
    [ref_user_as_manager] INT          NULL,
    [is_deleted]          BIT          CONSTRAINT [DF_group_user_map_info_is_deleted] DEFAULT ((0)) NULL,
    [created_by]          VARCHAR (25) NULL,
    [created_date]        DATETIME     CONSTRAINT [DF_group_user_map_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]          VARCHAR (25) NULL,
    [updated_date]        DATETIME     NULL,
    CONSTRAINT [PK_group_user_map_info] PRIMARY KEY CLUSTERED ([gu_map_id] ASC)
);

