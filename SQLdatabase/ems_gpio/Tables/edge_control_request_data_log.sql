CREATE TABLE [mas].[edge_control_request_data_log] (
    [s_no]         INT            IDENTITY (1, 1) NOT NULL,
    [site_id]      INT            NOT NULL,
    [site_code]    VARCHAR (15)   NULL,
    [data_json]    NVARCHAR (MAX) NOT NULL,
    [created_date] DATETIME       NULL,
    [created_by]   INT            NULL,
    [is_deleted]   BIT            NULL,
    CONSTRAINT [PK_edge_control_request_data_log] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

