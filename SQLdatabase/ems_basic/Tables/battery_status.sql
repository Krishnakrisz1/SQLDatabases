CREATE TABLE [exi_mas].[battery_status] (
    [s_no]              INT          IDENTITY (1, 1) NOT NULL,
    [battery_status_id] INT          NOT NULL,
    [battery_status]    VARCHAR (30) NULL,
    [is_deleted]        BIT          CONSTRAINT [DF_battery_status_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_battery_status] PRIMARY KEY CLUSTERED ([battery_status_id] ASC)
);

