CREATE TABLE [mas].[country_time_zone_info] (
    [country_time_zone_id]   INT            IDENTITY (1, 1) NOT NULL,
    [country_time_zone_name] NVARCHAR (256) NOT NULL,
    [utc_offset]             NVARCHAR (16)  NOT NULL,
    [is_deleted]             BIT            CONSTRAINT [DF_country_time_zone_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_country_time_zone_id] PRIMARY KEY CLUSTERED ([country_time_zone_id] ASC)
);

