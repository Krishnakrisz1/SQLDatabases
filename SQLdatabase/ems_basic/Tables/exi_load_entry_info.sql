CREATE TABLE [exi_trans].[exi_load_entry_info] (
    [s_no]              INT          IDENTITY (1, 1) NOT NULL,
    [load_sno]          INT          NULL,
    [load_idx]          VARCHAR (20) NULL,
    [load_status]       VARCHAR (20) NULL,
    [load_volt]         VARCHAR (20) NULL,
    [load_curr]         VARCHAR (20) NULL,
    [load_operator]     VARCHAR (20) NULL,
    [load_lvd_volt_thd] VARCHAR (20) NULL,
    [load_lvd_volt_hys] VARCHAR (20) NULL,
    [load_kwh]          VARCHAR (20) NULL,
    [site_id]           INT          NULL,
    [site_code]         VARCHAR (64) NULL,
    [received_on_utc]   DATETIME     NULL,
    CONSTRAINT [PK_exi_load_entry_info] PRIMARY KEY CLUSTERED ([s_no] ASC),
    CONSTRAINT [FK_exi_load_entry_info_exi_load_info] FOREIGN KEY ([load_sno]) REFERENCES [exi_trans].[exi_load_info] ([s_no])
);

