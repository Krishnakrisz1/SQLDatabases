CREATE TABLE [mas].[site_remote_control_commands] (
    [s_no]                       INT           IDENTITY (1, 1) NOT NULL,
    [site_elmt_ctrlr_type_id]    INT           NOT NULL,
    [site_elmt_ctrlr_title]      VARCHAR (128) NOT NULL,
    [site_elmt_ctrlr_short_name] VARCHAR (64)  NULL,
    [relay_hexa_on]              VARCHAR (64)  NULL,
    [relay_hexa_off]             VARCHAR (64)  NULL,
    [is_deleted]                 BIT           CONSTRAINT [DF_site_rmt_ctrl_cmd_type_is_deleted] DEFAULT ((0)) NULL,
    [created_by]                 INT           NULL,
    [created_date]               DATETIME      NULL,
    [updated_by]                 INT           NULL,
    [updated_date]               DATETIME      NULL,
    [elemnt_ctrl_type]           VARCHAR (5)   NULL,
    CONSTRAINT [PK_site_remote_control_commands] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

