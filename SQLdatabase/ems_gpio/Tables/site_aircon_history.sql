CREATE TABLE [mas].[site_aircon_history] (
    [s_no]            INT          IDENTITY (1, 1) NOT NULL,
    [ref_site_id]     INT          NULL,
    [site_code]       NCHAR (20)   NULL,
    [site_name]       VARCHAR (50) NULL,
    [cabin_id]        INT          NULL,
    [ref_aircon_id]   INT          NULL,
    [aircon_status]   VARCHAR (10) NULL,
    [running_minutes] INT          NULL,
    [on_time]         DATETIME     NULL,
    [off_time]        DATETIME     NULL,
    [elmnt_ctrl_type] VARCHAR (10) NULL,
    [created_date]    DATETIME     NULL,
    [aircon_mode]     VARCHAR (10) NULL,
    [logged_on]       DATETIME     NULL,
    [received_on]     DATETIME     NULL,
    CONSTRAINT [PK_aircon_history_sno] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

