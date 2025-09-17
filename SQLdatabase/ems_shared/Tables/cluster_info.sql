CREATE TABLE [mas].[cluster_info] (
    [cluster_id]   INT          IDENTITY (1, 1) NOT NULL,
    [cluster_code] VARCHAR (10) NULL,
    [cluster_name] VARCHAR (30) NULL,
    [ref_region]   INT          NULL,
    [ref_zone]     INT          NULL,
    [is_deleted]   BIT          CONSTRAINT [DF_tblCluster_IsDelete] DEFAULT ((0)) NULL,
    [created_by]   VARCHAR (20) NULL,
    [created_date] DATETIME     CONSTRAINT [DF_tblCluster_CreatedDate] DEFAULT (getdate()) NULL,
    [updated_by]   VARCHAR (20) NULL,
    [updated_date] DATETIME     NULL,
    CONSTRAINT [PK_cluster_info] PRIMARY KEY CLUSTERED ([cluster_id] ASC),
    CONSTRAINT [FK_cluster_info_region_info] FOREIGN KEY ([ref_region]) REFERENCES [mas].[region_info] ([region_id]),
    CONSTRAINT [FK_cluster_info_zone_info] FOREIGN KEY ([ref_zone]) REFERENCES [mas].[zone_info] ([zone_id])
);

