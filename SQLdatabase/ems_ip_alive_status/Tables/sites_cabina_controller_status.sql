CREATE TABLE [trans].[sites_cabina_controller_status] (
    [s_no]                     INT          IDENTITY (1, 1) NOT NULL,
    [site_id]                  INT          NOT NULL,
    [site_name]                VARCHAR (20) NULL,
    [site_code]                VARCHAR (10) NOT NULL,
    [cabina_controller_ip]     VARCHAR (15) NOT NULL,
    [cabina_controller_status] BIT          NOT NULL,
    [bytes_sent]               INT          NOT NULL,
    [rtt_ms]                   INT          NOT NULL,
    [ttl]                      INT          NOT NULL,
    [pinged_on]                DATETIME     CONSTRAINT [DF__Sites_Cab__Pinge__4D94879B] DEFAULT (getdate()) NOT NULL,
    CONSTRAINT [PK__Sites_Ca__A3DD670A94A23C6B] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

