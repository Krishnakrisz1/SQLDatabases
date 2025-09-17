CREATE TABLE [mas].[user_menu_previleges] (
    [s_no]            INT      IDENTITY (1, 1) NOT NULL,
    [previlege_id]    INT      NULL,
    [ref_user_id]     INT      NULL,
    [ref_header_menu] INT      NULL,
    [ref_child_menu]  INT      NULL,
    [is_deleted]      BIT      NULL,
    [created_by]      INT      NULL,
    [created_date]    DATETIME NULL,
    [updated_by]      INT      NULL,
    [updated_date]    DATETIME NULL,
    [is_add]          BIT      NULL,
    [is_edit]         BIT      NULL,
    [is_delete]       BIT      NULL,
    [is_view]         BIT      NULL,
    [is_full_access]  BIT      NULL,
    [is_landingpage]  BIT      NULL,
    [is_file_upload]  BIT      NULL
);

