CREATE TABLE [mas].[site_devices_ip] (
    [s_no]                 INT          IDENTITY (1, 1) NOT NULL,
    [site_id]              INT          NOT NULL,
    [site_name]            VARCHAR (20) NULL,
    [site_code]            VARCHAR (10) NOT NULL,
    [device_type]          VARCHAR (17) NOT NULL,
    [aggregator_ip]        VARCHAR (15) NOT NULL,
    [cabina_controller_ip] VARCHAR (15) NOT NULL,
    [cabinb_controller_ip] VARCHAR (15) NULL,
    [router_ip]            VARCHAR (15) NOT NULL,
    [poc3_ip]              VARCHAR (15) NOT NULL,
    [created_by]           VARCHAR (20) NOT NULL,
    [created_date]         DATETIME     CONSTRAINT [DF__Site_Devi__Creat__37A5467C] DEFAULT (getdate()) NOT NULL,
    [updated_by]           VARCHAR (20) NULL,
    [updated_date]         DATETIME     NULL,
    [is_deleted]           BIT          CONSTRAINT [DF__Site_Devi__Is_de__38996AB5] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK__Site_Dev__E42223CE05525B68] PRIMARY KEY CLUSTERED ([site_id] ASC)
);

