CREATE TABLE [mas].[rectifier_type] (
    [s_no]              INT            IDENTITY (1, 1) NOT NULL,
    [rectifier_type_id] INT            NOT NULL,
    [rectifier_type]    VARCHAR (50)   NULL,
    [is_deleted]        BIT            NULL,
    [oid_json]          NVARCHAR (MAX) NULL,
    PRIMARY KEY CLUSTERED ([rectifier_type_id] ASC)
);

