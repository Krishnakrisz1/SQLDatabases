CREATE TABLE [trans].[modbus_device_noise_data_log] (
    [s_no]       INT            IDENTITY (1, 1) NOT NULL,
    [site_code]  VARCHAR (64)   NULL,
    [data_json]  NVARCHAR (MAX) NULL,
    [created_on] DATETIME       CONSTRAINT [DF_modbus_device_noise_created_on] DEFAULT (getdate()) NULL
);

