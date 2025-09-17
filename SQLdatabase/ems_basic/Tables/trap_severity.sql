CREATE TABLE [exi_mas].[trap_severity] (
    [s_no]             INT          IDENTITY (1, 1) NOT NULL,
    [trap_severity_id] INT          NOT NULL,
    [trap_severity]    VARCHAR (30) NULL,
    [is_deleted]       BIT          CONSTRAINT [DF_trap_severity_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_trap_severity] PRIMARY KEY CLUSTERED ([trap_severity_id] ASC)
);

