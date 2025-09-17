CREATE TABLE [mas].[edge_control_request_data] (
    [s_no]            INT            IDENTITY (1, 1) NOT NULL,
    [site_id]         INT            NOT NULL,
    [site_code]       VARCHAR (15)   NOT NULL,
    [data_json]       NVARCHAR (MAX) NOT NULL,
    [created_date]    DATETIME       NOT NULL,
    [created_by]      INT            NOT NULL,
    [updated_on]      DATETIME       NULL,
    [published_on]    DATETIME       NULL,
    [is_deleted]      BIT            CONSTRAINT [DF__edge_cont__is_de__5535A963] DEFAULT ((0)) NOT NULL,
    [data_json_valid] AS             (case when isjson([data_json])>(0) then (1) else (0) end),
    [attempt]         INT            CONSTRAINT [DF_edge_control_request_data_attempt] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK__edge_con__2F36BC5B6E8B20DB] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

