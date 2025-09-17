CREATE TABLE [trans].[meter_data_fuel] (
    [s_no]                INT             IDENTITY (1, 1) NOT NULL,
    [ref_columns]         VARCHAR (30)    NOT NULL,
    [ref_gateway]         INT             NULL,
    [ref_gateway_code]    VARCHAR (10)    NULL,
    [moule_id]            INT             NULL,
    [module_status]       INT             NULL,
    [m_fuel]              DECIMAL (18, 2) NULL,
    [m_vibration]         DECIMAL (18, 1) NULL,
    [m_cabin]             DECIMAL (18, 1) CONSTRAINT [DF_meter_data_fuel_m_cabin] DEFAULT ((0)) NULL,
    [m_humidity]          DECIMAL (18, 1) CONSTRAINT [DF_meter_data_fuel_m_humidity] DEFAULT ((0)) NULL,
    [received_on]         DATETIME        NULL,
    [logged_on]           DATETIME        CONSTRAINT [DF_meter_data_fuel_logged_on] DEFAULT (getdate()) NULL,
    [site_id]             INT             NULL,
    [site_code]           VARCHAR (64)    NULL,
    [received_on_utc]     DATETIME        NULL,
    [device_addres]       VARCHAR (64)    NULL,
    [comunication_status] VARCHAR (64)    NULL,
    CONSTRAINT [PK_meter_data_fuel] PRIMARY KEY CLUSTERED ([ref_columns] ASC)
);

