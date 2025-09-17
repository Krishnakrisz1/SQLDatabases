CREATE TABLE [exi_mas].[trap_status] (
    [s_no]           INT          IDENTITY (1, 1) NOT NULL,
    [trap_status_id] INT          NOT NULL,
    [trap_status]    VARCHAR (30) NULL,
    [is_deleted]     BIT          CONSTRAINT [DF_trap_status_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_trap_status] PRIMARY KEY CLUSTERED ([trap_status_id] ASC)
);

