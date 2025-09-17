CREATE TABLE [dbo].[operate_mode] (
    [ref_site_elmt_ctlr_type_id] INT          NULL,
    [site_id]                    INT          NULL,
    [site_code]                  VARCHAR (10) NULL,
    [operate_mode_id]            INT          NULL,
    [mod_column_id]              INT          NULL,
    [is_deleted]                 BIT          NULL,
    [created_by]                 VARCHAR (20) NULL,
    [created_date]               DATETIME     NULL
);

