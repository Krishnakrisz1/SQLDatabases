CREATE TABLE [trans].[sites_aggregator_alive_signal] (
    [s_no]         INT          IDENTITY (1, 1) NOT NULL,
    [site_id]      INT          NOT NULL,
    [site_name]    VARCHAR (20) NULL,
    [site_code]    VARCHAR (10) NOT NULL,
    [device_id]    VARCHAR (15) NOT NULL,
    [hash_key]     VARCHAR (50) NOT NULL,
    [alive_status] BIT          CONSTRAINT [DF__Sites_Agg__Alive__0A9D95DB] DEFAULT ((1)) NOT NULL,
    [received_on]  DATETIME     CONSTRAINT [DF__Sites_Agg__Recei__0B91BA14] DEFAULT (getdate()) NOT NULL,
    [logged_on]    DATETIME     CONSTRAINT [DF__Sites_Agg__Logge__0C85DE4D] DEFAULT (getdate()) NOT NULL,
    CONSTRAINT [PK__Sites_Ag__A3DD670AC7AB7706] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

