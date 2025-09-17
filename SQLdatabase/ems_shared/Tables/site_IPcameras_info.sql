CREATE TABLE [mas].[site_IPcameras_info] (
    [s_no]            INT           IDENTITY (1, 1) NOT NULL,
    [ip_address]      VARCHAR (45)  NOT NULL,
    [location]        INT           NULL,
    [AOV]             VARCHAR (100) NOT NULL,
    [ref_site_id]     INT           NOT NULL,
    [is_deleted]      BIT           CONSTRAINT [DF_site_IPcameras_info_is_delete] DEFAULT ((0)) NULL,
    [created_by]      VARCHAR (20)  NULL,
    [created_date]    DATETIME      CONSTRAINT [DF_site_IPcameras_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]      VARCHAR (20)  NULL,
    [updated_date]    DATETIME      NULL,
    [ref_site_cam_id] INT           NULL
);

