CREATE TABLE [mas].[region_info] (
    [region_id]    INT          IDENTITY (1, 1) NOT NULL,
    [region_code]  VARCHAR (10) NULL,
    [region_name]  VARCHAR (30) NULL,
    [is_deleted]   BIT          CONSTRAINT [DF_region_info_is_deleted] DEFAULT ((0)) NULL,
    [created_by]   VARCHAR (25) NULL,
    [created_date] DATETIME     CONSTRAINT [DF_region_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]   VARCHAR (25) NULL,
    [updated_date] DATETIME     NULL,
    CONSTRAINT [PK_region_info] PRIMARY KEY CLUSTERED ([region_id] ASC)
);

