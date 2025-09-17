CREATE TABLE [mas].[sensor_info] (
    [s_no]            INT          IDENTITY (1, 1) NOT NULL,
    [sensor_id]       INT          NOT NULL,
    [sensor_name]     VARCHAR (30) NULL,
    [sensor_default]  INT          CONSTRAINT [DF__sensor_in__senso__14270015] DEFAULT ((0)) NOT NULL,
    [ref_sensor_type] INT          NOT NULL,
    [param_val]       VARCHAR (50) NULL,
    [is_active]       BIT          CONSTRAINT [DF_sensor_info_is_active] DEFAULT ((0)) NULL,
    [ref_alert]       INT          NOT NULL,
    [is_deleted]      BIT          CONSTRAINT [DF_sensor_info_is_deleted] DEFAULT ((0)) NULL,
    [created_by]      VARCHAR (25) NULL,
    [created_date]    DATETIME     CONSTRAINT [DF_sensor_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]      VARCHAR (25) NULL,
    [updated_date]    DATETIME     NULL,
    CONSTRAINT [PK_sensor_info] PRIMARY KEY CLUSTERED ([sensor_id] ASC)
);

