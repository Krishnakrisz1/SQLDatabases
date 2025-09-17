CREATE TABLE [exi_mas].[load_lvd_status] (
    [s_no]          INT          IDENTITY (1, 1) NOT NULL,
    [lvd_status_id] INT          NOT NULL,
    [lvd_status]    VARCHAR (30) NULL,
    [is_deleted]    BIT          CONSTRAINT [DF_load_lvd_status_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_load_lvd_status] PRIMARY KEY CLUSTERED ([lvd_status_id] ASC)
);

