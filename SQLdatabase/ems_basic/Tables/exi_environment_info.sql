CREATE TABLE [exi_trans].[exi_environment_info] (
    [s_no]               INT          IDENTITY (1, 1) NOT NULL,
    [ref_gateway]        INT          NULL,
    [ref_gateway_code]   VARCHAR (10) NULL,
    [ref_controller_id]  INT          NULL,
    [controller_code]    VARCHAR (15) NULL,
    [rack_temp1]         VARCHAR (20) NULL,
    [rack_temp2]         VARCHAR (20) NULL,
    [active_fan_count]   VARCHAR (20) NULL,
    [fan_start_temp]     VARCHAR (20) NULL,
    [fan_start_temp_hys] VARCHAR (20) NULL,
    [received_on]        DATETIME     NULL,
    [logged_on]          DATETIME     CONSTRAINT [DF_exi_environment_info_logged_on] DEFAULT (getdate()) NULL,
    [site_id]            INT          NULL,
    [site_code]          VARCHAR (64) NULL,
    [received_on_utc]    DATETIME     NULL,
    CONSTRAINT [PK_exi_environment_info] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

