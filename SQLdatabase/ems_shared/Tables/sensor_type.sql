CREATE TABLE [mas].[sensor_type] (
    [s_no]           INT          IDENTITY (1, 1) NOT NULL,
    [sensor_type_id] INT          NOT NULL,
    [sensor_type]    VARCHAR (30) NULL,
    [is_deleted]     BIT          CONSTRAINT [DF_sensor_type_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_sensor_type] PRIMARY KEY CLUSTERED ([sensor_type_id] ASC)
);

