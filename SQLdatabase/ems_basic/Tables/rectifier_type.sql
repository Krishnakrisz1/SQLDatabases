CREATE TABLE [exi_mas].[rectifier_type] (
    [s_no]              INT          IDENTITY (1, 1) NOT NULL,
    [rectifier_type_id] INT          NOT NULL,
    [rectifier_type]    VARCHAR (30) NULL,
    [is_deleted]        BIT          CONSTRAINT [DF_rectifier_type_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_rectifier_type] PRIMARY KEY CLUSTERED ([rectifier_type_id] ASC)
);

