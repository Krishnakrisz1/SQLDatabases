CREATE TABLE [dbo].[tblDeletetableSite] (
    [site_health_status]    VARCHAR (8)   NOT NULL,
    [site_health_status_id] INT           NOT NULL,
    [site_id]               INT           NOT NULL,
    [site_short_name]       VARCHAR (10)  NULL,
    [site_name]             VARCHAR (30)  NULL,
    [site_address]          VARCHAR (350) NULL,
    [SiteStatus]            VARCHAR (8)   NOT NULL,
    [is_sitestatus_id]      INT           NOT NULL,
    [ref_site_mode]         INT           NOT NULL
);

