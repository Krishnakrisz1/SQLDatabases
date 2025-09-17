CREATE TABLE [exi_trans].[exi_solar_entry_info] (
    [s_no]            INT          IDENTITY (1, 1) NOT NULL,
    [solar_sno]       INT          NULL,
    [rec_index]       VARCHAR (10) NULL,
    [rec_serial_no]   VARCHAR (20) NULL,
    [rec_status]      VARCHAR (20) NULL,
    [rec_input_volt]  VARCHAR (20) NULL,
    [rec_input_curr]  VARCHAR (20) NULL,
    [rec_input_power] VARCHAR (20) NULL,
    [rec_kwh]         VARCHAR (20) NULL,
    [rec_run_time]    VARCHAR (20) NULL,
    [rec_output_volt] VARCHAR (20) NULL,
    [rec_output_curr] VARCHAR (20) NULL,
    [rec_temp_rise]   VARCHAR (20) NULL,
    [site_id]         INT          NULL,
    [site_code]       VARCHAR (64) NULL,
    [received_on_utc] DATETIME     NULL,
    CONSTRAINT [PK_exi_solar_entry_info] PRIMARY KEY CLUSTERED ([s_no] ASC),
    CONSTRAINT [FK_exi_solar_entry_info_exi_solar_info] FOREIGN KEY ([solar_sno]) REFERENCES [exi_trans].[exi_solar_info] ([s_no])
);

