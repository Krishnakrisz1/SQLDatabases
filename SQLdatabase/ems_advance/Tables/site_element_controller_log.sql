CREATE TABLE [trans].[site_element_controller_log] (
    [s_no]                        INT          IDENTITY (1, 1) NOT NULL,
    [ref_site_elmt_ctrlr_type_id] INT          NOT NULL,
    [site_id]                     INT          NOT NULL,
    [site_code]                   VARCHAR (64) NULL,
    [is_status]                   BIT          CONSTRAINT [DF_site_element_ctrlr_log_is_status] DEFAULT ((0)) NULL,
    [is_mode_of_operate]          INT          CONSTRAINT [DF_site_elmt_ctrlr_log_is_mode_of_opt] DEFAULT ((0)) NULL,
    [relay_hexa_cmd]              VARCHAR (64) NOT NULL,
    [is_deleted]                  BIT          CONSTRAINT [DF_site_element_ctrlr_log_is_deleted] DEFAULT ((0)) NULL,
    [created_by]                  INT          NULL,
    [created_date]                DATETIME     NULL,
    [last_update_dt_utc]          DATETIME     NULL,
    [mod_column_id]               INT          NULL,
    [elemnt_ctrl_type]            VARCHAR (10) NULL,
    CONSTRAINT [PK_site_elmt_ctrlr_log_ld] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

