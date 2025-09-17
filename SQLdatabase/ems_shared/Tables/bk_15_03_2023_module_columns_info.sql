CREATE TABLE [dbo].[bk_15_03_2023_module_columns_info] (
    [s_no]             INT          IDENTITY (1, 1) NOT NULL,
    [mod_column_id]    INT          NOT NULL,
    [ref_module]       INT          NOT NULL,
    [col_data_type]    VARCHAR (20) NULL,
    [col_data_len]     INT          NULL,
    [col_name]         VARCHAR (30) NOT NULL,
    [col_min]          INT          NULL,
    [col_max]          INT          NULL,
    [col_default]      INT          NULL,
    [col_position]     INT          NULL,
    [col_resolution]   VARCHAR (5)  NULL,
    [col_element]      INT          NULL,
    [is_active]        INT          NULL,
    [is_runhour]       INT          NULL,
    [col_type]         VARCHAR (2)  NULL,
    [col_display_name] VARCHAR (30) NULL,
    [is_temperature]   INT          NULL,
    [col_uom]          VARCHAR (10) NULL,
    [is_display]       BIT          NULL,
    [is_deleted]       BIT          NULL
);

