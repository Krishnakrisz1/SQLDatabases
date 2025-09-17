CREATE TABLE [exi_mas].[load_status] (
    [s_no]           INT          IDENTITY (1, 1) NOT NULL,
    [load_status_id] INT          NOT NULL,
    [load_status]    VARCHAR (30) NULL,
    [is_deleted]     BIT          CONSTRAINT [DF_load_status_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_load_status] PRIMARY KEY CLUSTERED ([load_status_id] ASC)
);

