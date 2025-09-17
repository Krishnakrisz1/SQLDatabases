CREATE TABLE [mas].[site_fuel_tank_measurement_info] (
    [s_no]               INT          IDENTITY (1, 1) NOT NULL,
    [length]             INT          NULL,
    [width]              INT          NULL,
    [height]             INT          NULL,
    [ref_site_id]        INT          NOT NULL,
    [is_deleted]         BIT          CONSTRAINT [DF_site_fuel_tank_measurement_info_is_delete] DEFAULT ((0)) NULL,
    [created_by]         VARCHAR (20) NULL,
    [created_date]       DATETIME     CONSTRAINT [DF_site_fuel_tank_measurement_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]         VARCHAR (20) NULL,
    [updated_date]       DATETIME     NULL,
    [ref_fuel_tank_type] INT          NULL,
    [site_code]          VARCHAR (50) NULL
);

