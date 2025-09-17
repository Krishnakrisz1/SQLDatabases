CREATE TABLE [mas].[asset_type] (
    [s_no]            INT          IDENTITY (1, 1) NOT NULL,
    [asset_type_code] VARCHAR (10) NOT NULL,
    [asset_type]      VARCHAR (30) NULL,
    [is_control_req]  BIT          CONSTRAINT [DF_asset_type_is_control_req] DEFAULT ((0)) NULL,
    [is_deleted]      BIT          CONSTRAINT [DF_asset_type_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_asset_type] PRIMARY KEY CLUSTERED ([asset_type_code] ASC)
);

