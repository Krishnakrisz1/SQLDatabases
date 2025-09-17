CREATE TABLE [mas].[site_fuel_tank_type] (
    [s_no]                     INT          IDENTITY (1, 1) NOT NULL,
    [site_fuel_tank_type_id]   INT          NOT NULL,
    [site_fuel_tank_type_name] VARCHAR (64) NULL,
    [is_deleted]               BIT          CONSTRAINT [DF_site_fuel_tank_type_is_deleted] DEFAULT ((0)) NULL,
    [created_by]               INT          NULL,
    [created_date]             DATETIME     NULL,
    [updated_by]               INT          NULL,
    [updated_date]             DATETIME     NULL,
    CONSTRAINT [PK_site_fuel_tank_type_id] PRIMARY KEY CLUSTERED ([site_fuel_tank_type_id] ASC)
);

