CREATE TABLE [mas].[gateway_type] (
    [s_no]            INT          IDENTITY (1, 1) NOT NULL,
    [gateway_type_id] VARCHAR (2)  NOT NULL,
    [gateway_type]    VARCHAR (20) NULL,
    [is_deleted]      BIT          CONSTRAINT [DF_gateway_type_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_gateway_type] PRIMARY KEY CLUSTERED ([gateway_type_id] ASC)
);

