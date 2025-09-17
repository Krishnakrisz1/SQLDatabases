CREATE TABLE [mas].[site_cabin_battery_info] (
    [s_no]            INT          IDENTITY (1, 1) NOT NULL,
    [site_id]         INT          NOT NULL,
    [site_code]       VARCHAR (30) NULL,
    [site_name]       VARCHAR (30) NULL,
    [controller_id]   INT          NULL,
    [cabin_id]        INT          NULL,
    [cabin_type]      VARCHAR (30) NULL,
    [battery_type_id] INT          NOT NULL,
    [battery_type]    VARCHAR (30) NULL,
    [battery_brand]   VARCHAR (30) NULL,
    [battery_model]   VARCHAR (30) NULL,
    [is_deleted]      BIT          CONSTRAINT [DF_site_controller_info_is_deleted] DEFAULT ((0)) NULL,
    [created_by]      VARCHAR (20) NULL,
    [created_date]    DATETIME     CONSTRAINT [DF_site_controller_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]      VARCHAR (20) NULL,
    [updated_date]    DATETIME     NULL,
    CONSTRAINT [PK_site_cabin_battery_info] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

