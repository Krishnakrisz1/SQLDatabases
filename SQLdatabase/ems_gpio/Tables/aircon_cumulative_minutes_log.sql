CREATE TABLE [mas].[aircon_cumulative_minutes_log] (
    [s_no]               BIGINT       IDENTITY (1, 1) NOT NULL,
    [site_code]          VARCHAR (20) NULL,
    [ref_aircon_id]      INT          NOT NULL,
    [cabin_id]           INT          NULL,
    [cumulative_minutes] INT          NULL,
    [site_id]            INT          NOT NULL,
    [received_on]        DATETIME     CONSTRAINT [DF__aircon_cu__recei__72910220] DEFAULT (getdate()) NULL,
    CONSTRAINT [PK__aircon_c__2F36BC5B190A6A53] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

