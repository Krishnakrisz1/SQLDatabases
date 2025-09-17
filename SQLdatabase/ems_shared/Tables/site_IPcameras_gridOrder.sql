CREATE TABLE [mas].[site_IPcameras_gridOrder] (
    [s_no]         INT      IDENTITY (1, 1) NOT NULL,
    [ref_user]     INT      NOT NULL,
    [ref_site]     INT      NOT NULL,
    [ref_camera]   INT      NOT NULL,
    [camera_order] INT      NOT NULL,
    [created_by]   INT      NOT NULL,
    [created_date] DATETIME CONSTRAINT [DF_site_IPcameras_gridOrder_created_date] DEFAULT (getdate()) NOT NULL,
    [updated_by]   INT      NULL,
    [updated_date] DATETIME NULL
);

