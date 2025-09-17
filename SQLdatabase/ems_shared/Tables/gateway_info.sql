CREATE TABLE [mas].[gateway_info] (
    [s_no]              INT          IDENTITY (1, 1) NOT NULL,
    [gateway_id]        INT          NOT NULL,
    [gateway_serial_no] VARCHAR (10) NOT NULL,
    [ref_gateway_type]  INT          NULL,
    [is_boot_first]     BIT          CONSTRAINT [DF_gateway_info_is_boot_first] DEFAULT ((1)) NULL,
    [is_activated]      BIT          CONSTRAINT [DF_gateway_info_is_activated] DEFAULT ((0)) NULL,
    [sw_version]        VARCHAR (10) NULL,
    [issued_on]         DATETIME     NULL,
    [activated_on]      DATETIME     NULL,
    [is_deleted]        BIT          CONSTRAINT [DF_gateway_info_is_deleted] DEFAULT ((0)) NULL,
    [created_by]        VARCHAR (25) NULL,
    [created_date]      DATETIME     CONSTRAINT [DF_gateway_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]        VARCHAR (25) NULL,
    [updated_date]      DATETIME     NULL,
    CONSTRAINT [PK_gateway_info] PRIMARY KEY CLUSTERED ([gateway_id] ASC),
    CONSTRAINT [IX_gateway_info] UNIQUE NONCLUSTERED ([gateway_serial_no] ASC)
);

