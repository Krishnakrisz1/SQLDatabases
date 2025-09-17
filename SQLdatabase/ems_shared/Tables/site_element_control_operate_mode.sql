CREATE TABLE [mas].[site_element_control_operate_mode] (
    [s_no]                        INT          IDENTITY (1, 1) NOT NULL,
    [ref_site_elmt_ctrlr_type_id] INT          NOT NULL,
    [site_id]                     INT          NOT NULL,
    [site_code]                   VARCHAR (64) NULL,
    [operate_mode_id]             INT          NOT NULL,
    [mod_column_id]               INT          NULL,
    [is_deleted]                  BIT          CONSTRAINT [DF_site_element_ctrl_opt_mod_is_deleted] DEFAULT ((0)) NULL,
    [created_by]                  INT          NULL,
    [created_date]                DATETIME     NULL,
    [updated_by]                  INT          NULL,
    [updated_date]                DATETIME     NULL,
    CONSTRAINT [PK_site_elmt_ctrl_opt_mod_ld] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

