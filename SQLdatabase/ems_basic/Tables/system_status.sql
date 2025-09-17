CREATE TABLE [exi_mas].[system_status] (
    [s_no]             INT          IDENTITY (1, 1) NOT NULL,
    [system_status_id] INT          NOT NULL,
    [system_status]    VARCHAR (30) NULL,
    [is_deleted]       BIT          CONSTRAINT [DF_system_status_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_system_status] PRIMARY KEY CLUSTERED ([system_status_id] ASC)
);

