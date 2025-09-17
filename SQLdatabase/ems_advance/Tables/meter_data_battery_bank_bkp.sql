CREATE TABLE [trans].[meter_data_battery_bank_bkp] (
    [s_no]        INT            IDENTITY (1, 1) NOT NULL,
    [site_id]     INT            NULL,
    [site_code]   VARCHAR (64)   NULL,
    [key_name]    VARCHAR (64)   NULL,
    [value_data]  NVARCHAR (MAX) NULL,
    [received_on] DATETIME       NULL,
    [logged_on]   DATETIME       CONSTRAINT [DF_meter_data_battery_bank_bkp_logged_on] DEFAULT (getdate()) NULL,
    CONSTRAINT [PK_meter_data_battery_bank_bkp] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

