CREATE TABLE [mas].[alert_info] (
    [s_no]               INT             IDENTITY (1, 1) NOT NULL,
    [alert_id]           INT             NOT NULL,
    [alert_code]         VARCHAR (10)    NULL,
    [ref_alert_severity] INT             NOT NULL,
    [alert_desc]         VARCHAR (250)   NULL,
    [ref_device]         INT             NULL,
    [gateway_type_list]  VARCHAR (15)    NULL,
    [battery_type_id]    INT             NULL,
    [alert_set_val]      DECIMAL (10, 2) NULL,
    [alert_clear_val]    DECIMAL (10, 2) NULL,
    [is_active]          BIT             CONSTRAINT [DF_alert_info_is_active] DEFAULT ((0)) NULL,
    [is_deleted]         BIT             CONSTRAINT [DF_alert_info_is_deleted] DEFAULT ((0)) NULL,
    [created_by]         VARCHAR (25)    NULL,
    [created_date]       DATETIME        CONSTRAINT [DF_alert_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]         VARCHAR (25)    NULL,
    [updated_date]       DATETIME        NULL,
    [from_device]        INT             NULL,
    CONSTRAINT [PK_alert_info] PRIMARY KEY CLUSTERED ([alert_id] ASC)
);

