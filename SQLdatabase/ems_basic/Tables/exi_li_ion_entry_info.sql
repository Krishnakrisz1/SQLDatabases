CREATE TABLE [exi_trans].[exi_li_ion_entry_info] (
    [s_no]            INT          IDENTITY (1, 1) NOT NULL,
    [ref_li_ion]      INT          NULL,
    [li_index]        VARCHAR (10) NULL,
    [li_status]       VARCHAR (10) NULL,
    [li_volt]         VARCHAR (20) NULL,
    [li_curr]         VARCHAR (20) NULL,
    [li_temp]         VARCHAR (20) NULL,
    [li_module_soc]   VARCHAR (20) NULL,
    [li_module_soh]   VARCHAR (20) NULL,
    [controller_id]   INT          NULL,
    [controller_code] VARCHAR (20) NULL,
    [site_id]         INT          NULL,
    [site_code]       VARCHAR (64) NULL,
    [received_on]     DATETIME     NULL,
    [received_on_utc] DATETIME     NULL,
    CONSTRAINT [PK_exi_li_ion_entry_info] PRIMARY KEY CLUSTERED ([s_no] ASC),
    CONSTRAINT [FK_exi_li_ion_entry_info_exi_li_ion] FOREIGN KEY ([ref_li_ion]) REFERENCES [exi_trans].[exi_li_ion_info] ([s_no])
);

