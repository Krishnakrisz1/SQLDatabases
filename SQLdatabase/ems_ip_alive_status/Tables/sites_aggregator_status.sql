CREATE TABLE [trans].[sites_aggregator_status] (
    [s_no]              INT          IDENTITY (1, 1) NOT NULL,
    [site_id]           INT          NOT NULL,
    [site_name]         VARCHAR (20) NULL,
    [site_code]         VARCHAR (10) NOT NULL,
    [aggregator_ip]     VARCHAR (15) NOT NULL,
    [aggregator_status] BIT          NOT NULL,
    [bytes_sent]        INT          NOT NULL,
    [rtt_ms]            INT          NOT NULL,
    [ttl]               INT          NOT NULL,
    [pinged_on]         DATETIME     CONSTRAINT [DF__Sites_Agg__Pinge__4AB81AF0] DEFAULT (getdate()) NOT NULL,
    CONSTRAINT [PK__Sites_Ag__A3DD670AA4291080] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

