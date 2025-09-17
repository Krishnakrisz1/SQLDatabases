CREATE TABLE [mas].[zone_info] (
    [zone_id]      INT          IDENTITY (1, 1) NOT NULL,
    [zone_code]    VARCHAR (10) NULL,
    [zone_name]    VARCHAR (30) NULL,
    [ref_region]   INT          NOT NULL,
    [is_deleted]   BIT          CONSTRAINT [DF_zone_info_is_delete] DEFAULT ((0)) NOT NULL,
    [created_by]   VARCHAR (20) NULL,
    [created_date] DATETIME     CONSTRAINT [DF_zone_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]   VARCHAR (20) NULL,
    [updated_date] DATETIME     NULL,
    CONSTRAINT [PK_zone_info] PRIMARY KEY CLUSTERED ([zone_id] ASC),
    CONSTRAINT [FK_zone_info_region_info] FOREIGN KEY ([ref_region]) REFERENCES [mas].[region_info] ([region_id])
);

