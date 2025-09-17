CREATE TABLE [mas].[alert_severity] (
    [s_no]              INT          IDENTITY (1, 1) NOT NULL,
    [alert_severity_id] INT          NOT NULL,
    [alert_severity]    VARCHAR (30) NULL,
    [is_deleted]        BIT          CONSTRAINT [DF_alert_severity_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_alert_severity] PRIMARY KEY CLUSTERED ([alert_severity_id] ASC)
);

