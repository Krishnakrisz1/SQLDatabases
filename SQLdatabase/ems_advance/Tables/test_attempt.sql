CREATE TABLE [trans].[test_attempt] (
    [s_no]                        INT            IDENTITY (1, 1) NOT NULL,
    [ref_site_elmt_ctrlr_type_id] INT            NOT NULL,
    [site_id]                     INT            NOT NULL,
    [site_code]                   VARCHAR (64)   NULL,
    [is_status]                   BIT            NULL,
    [is_mode_of_operate]          INT            NULL,
    [relay_hexa_val]              VARCHAR (64)   NOT NULL,
    [is_deleted]                  BIT            NULL,
    [created_by]                  INT            NULL,
    [created_date]                DATETIME       NULL,
    [updated_by]                  INT            NULL,
    [updated_date]                DATETIME       NULL,
    [last_update_dt_utc]          DATETIME       NULL,
    [mod_column_id]               INT            NULL,
    [attempt]                     INT            CONSTRAINT [DF_test_attempt_attempt] DEFAULT ((0)) NULL,
    [jsonstr]                     NVARCHAR (MAX) NULL
);

