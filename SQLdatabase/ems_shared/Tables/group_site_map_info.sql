CREATE TABLE [mas].[group_site_map_info] (
    [s_no]                INT          IDENTITY (1, 1) NOT NULL,
    [gs_map_id]           INT          NOT NULL,
    [ref_func_group]      INT          NULL,
    [ref_func_sub_group]  INT          NULL,
    [ref_user]            INT          NULL,
    [ref_user_as_manager] INT          NULL,
    [ref_site]            INT          NULL,
    [is_deleted]          BIT          CONSTRAINT [DF_group_site_map_info_is_deleted] DEFAULT ((0)) NULL,
    [created_by]          VARCHAR (25) NULL,
    [created_date]        DATETIME     CONSTRAINT [DF_group_site_map_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]          VARCHAR (25) NULL,
    [updated_date]        DATETIME     NULL,
    CONSTRAINT [PK_group_site_map_info] PRIMARY KEY CLUSTERED ([gs_map_id] ASC)
);

