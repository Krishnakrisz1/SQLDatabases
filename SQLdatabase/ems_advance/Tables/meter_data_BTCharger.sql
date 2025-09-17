CREATE TABLE [trans].[meter_data_BTCharger] (
    [s_no]                         INT             IDENTITY (1, 1) NOT NULL,
    [ref_columns]                  VARCHAR (30)    NOT NULL,
    [ref_gateway]                  INT             NULL,
    [ref_gateway_code]             VARCHAR (10)    NULL,
    [module_id]                    INT             NULL,
    [module_status]                INT             NULL,
    [Battery_Voltage]              DECIMAL (18, 2) NULL,
    [Charging_Status]              INT             NULL,
    [Mains_Failure]                BIT             NULL,
    [Charging_Failure]             BIT             NULL,
    [Battery_Undervoltage_Warning] BIT             NULL,
    [received_on]                  DATETIME        NULL,
    [logged_on]                    DATETIME        CONSTRAINT [DF_meter_data_BTCharger_logged_on] DEFAULT (getdate()) NULL,
    [site_id]                      INT             NULL,
    [site_code]                    VARCHAR (64)    NULL,
    [received_on_utc]              DATETIME        NULL,
    CONSTRAINT [PK_meter_data_BTCharger] PRIMARY KEY CLUSTERED ([ref_columns] ASC)
);

