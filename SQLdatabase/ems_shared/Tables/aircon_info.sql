CREATE TABLE [mas].[aircon_info] (
    [s_no]        INT          IDENTITY (1, 1) NOT NULL,
    [aircon_id]   VARCHAR (2)  NOT NULL,
    [aircon_name] VARCHAR (20) NULL,
    [is_deleted]  BIT          NULL,
    PRIMARY KEY CLUSTERED ([aircon_id] ASC)
);

