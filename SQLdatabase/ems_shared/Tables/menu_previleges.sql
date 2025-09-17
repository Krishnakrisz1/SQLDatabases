CREATE TABLE [mas].[menu_previleges] (
    [s_no]            INT          IDENTITY (1, 1) NOT NULL,
    [previlege_id]    INT          NOT NULL,
    [ref_role_id]     INT          NOT NULL,
    [ref_header_menu] INT          NOT NULL,
    [ref_child_menu]  INT          NOT NULL,
    [is_deleted]      BIT          CONSTRAINT [DF_menu_previleges_is_deleted] DEFAULT ((0)) NULL,
    [created_by]      VARCHAR (25) NULL,
    [created_date]    DATETIME     CONSTRAINT [DF_menu_previleges_created_date] DEFAULT (getdate()) NULL,
    [updated_by]      VARCHAR (25) NULL,
    [updated_date]    DATETIME     NULL,
    [is_add]          BIT          NULL,
    [is_edit]         BIT          NULL,
    [is_delete]       BIT          NULL,
    [is_view]         BIT          NULL,
    [is_full_access]  BIT          NULL,
    [is_landingpage]  BIT          NULL,
    [is_file_upload]  BIT          NULL,
    CONSTRAINT [PK_menu_previleges] PRIMARY KEY CLUSTERED ([previlege_id] ASC)
);

