CREATE TYPE [mas].[typ_aircon_map_config] AS TABLE (
    [ref_site_id]                 INT           NULL,
    [site_name]                   VARCHAR (100) NULL,
    [ref_aircon_id]               INT           NULL,
    [aircon_condition]            VARCHAR (30)  NULL,
    [running_duration]            INT           NULL,
    [ref_site_elmt_ctrlr_type_id] INT           NULL,
    [elmnt_ctrl_type]             VARCHAR (10)  NULL);

