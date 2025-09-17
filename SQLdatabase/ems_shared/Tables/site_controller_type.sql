CREATE TABLE [mas].[site_controller_type] (
    [s_no]               INT          IDENTITY (1, 1) NOT NULL,
    [controller_type_id] INT          NOT NULL,
    [controller_type]    VARCHAR (20) NULL,
    [is_deleted]         BIT          CONSTRAINT [DF_controller_type_is_deleted] DEFAULT ((0)) NULL,
    [cabin_type]         VARCHAR (20) NULL,
    CONSTRAINT [PK_controller_type] PRIMARY KEY CLUSTERED ([controller_type_id] ASC)
);

