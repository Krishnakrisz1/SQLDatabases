CREATE TABLE [exi_mas].[battery_type] (
    [s_no]            INT          IDENTITY (1, 1) NOT NULL,
    [battery_type_id] INT          NOT NULL,
    [battery_type]    VARCHAR (30) NULL,
    [is_deleted]      BIT          CONSTRAINT [DF_battery_type_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_battery_type] PRIMARY KEY CLUSTERED ([battery_type_id] ASC)
);

