CREATE TABLE [exi_mas].[rectifier_status] (
    [s_no]                INT          IDENTITY (1, 1) NOT NULL,
    [rectifier_status_id] INT          NOT NULL,
    [rectifier_status]    VARCHAR (30) NULL,
    [is_deleted]          BIT          CONSTRAINT [DF_rectifier_status_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_rectifier_status] PRIMARY KEY CLUSTERED ([rectifier_status_id] ASC)
);

