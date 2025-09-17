CREATE TABLE [dbo].[temperature_config] (
    [s_no]        INT            IDENTITY (1, 1) NOT NULL,
    [temperature] DECIMAL (5, 2) NOT NULL,
    [site_id]     INT            NOT NULL,
    [is_deleted]  BIT            DEFAULT ((0)) NOT NULL,
    PRIMARY KEY CLUSTERED ([s_no] ASC)
);

