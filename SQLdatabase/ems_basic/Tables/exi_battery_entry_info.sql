CREATE TABLE [exi_trans].[exi_battery_entry_info] (
    [s_no]                 INT          IDENTITY (1, 1) NOT NULL,
    [ref_batt_sno]         INT          NULL,
    [batt_index]           VARCHAR (10) NULL,
    [batt_volt]            VARCHAR (20) NULL,
    [batt_curr]            VARCHAR (20) NULL,
    [batt_soc]             VARCHAR (20) NULL,
    [batt_test_enable]     VARCHAR (20) NULL,
    [batt_test_start_hr]   VARCHAR (10) NULL,
    [batt_test_start_min]  VARCHAR (10) NULL,
    [batt_test_start_date] VARCHAR (10) NULL,
    [batt_test_period]     VARCHAR (10) NULL,
    [batt_test_status]     VARCHAR (10) NULL,
    [batt_test_volt_res]   VARCHAR (10) NULL,
    [batt_end_dischg_time] VARCHAR (20) NULL,
    [batt_end_dischg_volt] VARCHAR (20) NULL,
    [site_id]              INT          NULL,
    [site_code]            VARCHAR (64) NULL,
    [received_on_utc]      DATETIME     NULL,
    CONSTRAINT [PK_exi_battery_entry_info] PRIMARY KEY CLUSTERED ([s_no] ASC),
    CONSTRAINT [FK_exi_battery_entry_info_exi_battery_info] FOREIGN KEY ([ref_batt_sno]) REFERENCES [exi_trans].[exi_battery_info] ([s_no])
);

