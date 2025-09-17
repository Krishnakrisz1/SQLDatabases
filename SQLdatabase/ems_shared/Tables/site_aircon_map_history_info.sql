CREATE TABLE [mas].[site_aircon_map_history_info] (
    [s_no]                INT            IDENTITY (1, 1) NOT NULL,
    [aircon_name]         NVARCHAR (255) NULL,
    [aircon_type]         VARCHAR (20)   NULL,
    [ref_aircon_id]       INT            NULL,
    [ref_site_id]         INT            NULL,
    [site_name]           VARCHAR (255)  NULL,
    [aircon_status]       INT            NULL,
    [currnt_ruuning_mode] VARCHAR (20)   NULL,
    [aircon_temperature]  VARCHAR (20)   NULL,
    [start_datetime]      DATETIME       NULL,
    [end_datetime]        DATETIME       NULL,
    [running_duration]    INT            NULL,
    [created_date]        DATETIME       NULL,
    [created_by]          VARCHAR (255)  NULL,
    [updated_date]        DATETIME       NULL,
    [updated_by]          VARCHAR (255)  NULL,
    [received_on]         DATETIME       NULL,
    [auto_manual_mode]    VARCHAR (20)   NULL,
    [cabin_type]          VARCHAR (10)   NULL
);

