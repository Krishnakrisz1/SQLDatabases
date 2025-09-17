CREATE TABLE [trans].[sites_router_status] (
    [s_no]          INT          IDENTITY (1, 1) NOT NULL,
    [site_id]       INT          NOT NULL,
    [site_name]     VARCHAR (20) NULL,
    [site_code]     VARCHAR (10) NOT NULL,
    [router_ip]     VARCHAR (15) NOT NULL,
    [router_status] BIT          NOT NULL,
    [bytes_sent]    INT          NOT NULL,
    [rtt_ms]        INT          NOT NULL,
    [ttl]           INT          NOT NULL,
    [pinged_on]     DATETIME     CONSTRAINT [DF__Sites_Rou__Pinge__534D60F1] DEFAULT (getdate()) NOT NULL,
    CONSTRAINT [PK__Sites_Ro__A3DD670A140AEECE] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

