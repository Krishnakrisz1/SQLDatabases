CREATE TYPE [mas].[typ_aircon_bulk_site] AS TABLE (
    [ref_site_id]         INT             NULL,
    [site_name]           VARCHAR (100)   NULL,
    [ref_aircon_id]       INT             NULL,
    [aircon_working_type] VARCHAR (30)    NULL,
    [aircon_on_temp]      DECIMAL (18, 2) NULL,
    [aircon_off_temp]     DECIMAL (18, 2) NULL,
    [delta_on_temp]       DECIMAL (18, 2) NULL,
    [delta_off_temp]      DECIMAL (18, 2) NULL,
    [total_running_mins]  INT             NULL);

