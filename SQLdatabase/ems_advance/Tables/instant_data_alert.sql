CREATE TABLE [trans].[instant_data_alert] (
    [alert_id]          INT          IDENTITY (1, 1) NOT NULL,
    [ref_gateway]       INT          NULL,
    [ref_gateway_code]  VARCHAR (10) NULL,
    [ref_module_id]     INT          NULL,
    [ref_coulmn_id]     INT          NOT NULL,
    [alert_param]       VARCHAR (25) NULL,
    [alert_val]         INT          NULL,
    [alert_prev_val]    INT          NULL,
    [alert_def_val]     INT          NULL,
    [alert_status]      INT          NULL,
    [alert_count]       INT          NULL,
    [alert_raised_on]   DATETIME     NULL,
    [is_resolved]       BIT          CONSTRAINT [DF_instant_data_alert_is_resolved] DEFAULT ((0)) NULL,
    [alert_resolved_on] DATETIME     NULL,
    [alert_duration]    INT          NULL,
    [site_id]           INT          NULL,
    [site_code]         VARCHAR (64) NULL,
    [received_on_utc]   DATETIME     NULL,
    CONSTRAINT [PK_instant_data_alert_1] PRIMARY KEY CLUSTERED ([alert_id] ASC)
);

