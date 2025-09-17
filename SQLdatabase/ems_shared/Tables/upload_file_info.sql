CREATE TABLE [mas].[upload_file_info] (
    [s_no]             INT            IDENTITY (1, 1) NOT NULL,
    [attachment_url]   VARCHAR (1024) NULL,
    [attachment_type]  VARCHAR (64)   NULL,
    [upload_file_name] VARCHAR (256)  NOT NULL,
    [content_type]     VARCHAR (128)  NULL,
    [is_deleted]       BIT            NULL,
    [created_by]       INT            NULL,
    [created_date]     DATETIME       NULL,
    PRIMARY KEY CLUSTERED ([s_no] ASC)
);

