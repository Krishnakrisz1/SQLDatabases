CREATE TABLE [mas].[header_menu_info] (
    [s_no]             INT           IDENTITY (1, 1) NOT NULL,
    [header_menu_id]   INT           NOT NULL,
    [header_menu]      VARCHAR (30)  NULL,
    [header_menu_desc] VARCHAR (100) NULL,
    [is_deleted]       BIT           CONSTRAINT [DF_header_menu_info_is_deleted] DEFAULT ((0)) NULL,
    [Redirect_URL]     VARCHAR (256) NULL,
    [fy_icon]          VARCHAR (256) NULL,
    [menu_image]       VARCHAR (256) NULL,
    CONSTRAINT [PK_header_menu_info] PRIMARY KEY CLUSTERED ([header_menu_id] ASC)
);

