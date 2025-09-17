CREATE TABLE [mas].[grid_panel_type] (
    [s_no]          INT          IDENTITY (1, 1) NOT NULL,
    [panel_type_id] INT          NOT NULL,
    [panel_type]    VARCHAR (30) NULL,
    [is_deleted]    BIT          CONSTRAINT [DF_grid_panel_type_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_grid_panel_type] PRIMARY KEY CLUSTERED ([panel_type_id] ASC)
);

