CREATE TYPE [mas].[typ_aircon_cabin_config] AS TABLE (
    [ref_site_id]     INT           NULL,
    [site_name]       VARCHAR (100) NULL,
    [ref_cabin_id]    INT           NULL,
    [max_temp]        INT           NULL,
    [min_temp]        INT           NULL,
    [cyclic_optional] VARCHAR (20)  NULL);

