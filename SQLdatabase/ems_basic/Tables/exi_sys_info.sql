CREATE TABLE [exi_trans].[exi_sys_info] (
    [s_no]                 INT          IDENTITY (1, 1) NOT NULL,
    [ref_gateway]          INT          NULL,
    [ref_gateway_code]     VARCHAR (10) NULL,
    [ref_controller_id]    INT          NULL,
    [controller_code]      VARCHAR (15) NULL,
    [sys_model]            VARCHAR (20) NULL,
    [sys_code]             VARCHAR (20) NULL,
    [sys_sw_version]       VARCHAR (20) NULL,
    [sys_base_version]     VARCHAR (20) NULL,
    [sys_boot_version]     VARCHAR (20) NULL,
    [sys_config_version]   VARCHAR (20) NULL,
    [sys_controller_reset] VARCHAR (2)  NULL,
    [sys_date]             VARCHAR (30) NULL,
    [sys_time]             VARCHAR (20) NULL,
    [received_on]          DATETIME     NULL,
    [logged_on]            DATETIME     CONSTRAINT [DF_exi_sys_info_logged_on] DEFAULT (getdate()) NULL,
    [site_id]              INT          NULL,
    [site_code]            VARCHAR (64) NULL,
    [received_on_utc]      DATETIME     NULL
);

