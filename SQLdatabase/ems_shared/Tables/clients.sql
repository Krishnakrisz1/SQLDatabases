CREATE TABLE [dbo].[clients] (
    [Name]        VARCHAR (100) NULL,
    [Sphere]      VARCHAR (150) NOT NULL,
    [Priority]    VARCHAR (20)  NULL,
    [Location]    VARCHAR (100) NULL,
    [ClusterType] VARCHAR (100) NULL,
    [Actions]     VARCHAR (100) NULL,
    [created_at]  DATETIME      DEFAULT (getdate()) NOT NULL
);

