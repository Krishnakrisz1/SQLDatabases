CREATE TABLE [trans].[sites_poc3_status] (
    [s_no]        INT          IDENTITY (1, 1) NOT NULL,
    [site_id]     INT          NOT NULL,
    [site_name]   VARCHAR (20) NULL,
    [site_code]   VARCHAR (10) NOT NULL,
    [poc3_ip]     VARCHAR (15) NOT NULL,
    [poc3_status] BIT          NOT NULL,
    [bytes_sent]  INT          NOT NULL,
    [rtt_ms]      INT          NOT NULL,
    [ttl]         INT          NOT NULL,
    [pinged_on]   DATETIME     CONSTRAINT [DF__Sites_POC__Pinge__5629CD9C] DEFAULT (getdate()) NOT NULL,
    CONSTRAINT [PK__Sites_PO__A3DD670A79126065] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

