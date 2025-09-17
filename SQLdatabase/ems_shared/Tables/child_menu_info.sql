CREATE TABLE [mas].[child_menu_info] (
    [s_no]               INT           IDENTITY (1, 1) NOT NULL,
    [ref_header_menu_id] INT           NOT NULL,
    [child_menu_id]      INT           NOT NULL,
    [child_menu]         VARCHAR (30)  NULL,
    [child_menu_desc]    VARCHAR (100) NULL,
    [is_deleted]         BIT           CONSTRAINT [DF_child_menu_info_is_deleted] DEFAULT ((0)) NULL,
    [redirect_url]       VARCHAR (250) NULL,
    [fy_icon]            VARCHAR (250) NULL,
    [menu_image]         VARCHAR (250) NULL,
    CONSTRAINT [PK_child_menu_info] PRIMARY KEY CLUSTERED ([child_menu_id] ASC)
);

