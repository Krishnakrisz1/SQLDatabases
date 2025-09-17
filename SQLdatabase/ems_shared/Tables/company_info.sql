CREATE TABLE [mas].[company_info] (
    [s_no]            INT            IDENTITY (1, 1) NOT NULL,
    [company_id]      INT            NOT NULL,
    [short_name]      VARCHAR (10)   NULL,
    [company_name]    VARCHAR (100)  NULL,
    [country_code]    VARCHAR (10)   NULL,
    [company_address] VARCHAR (350)  NULL,
    [logo_path]       VARCHAR (1000) NULL,
    [is_deleted]      BIT            CONSTRAINT [DF_company_info_is_deleted] DEFAULT ((0)) NULL,
    [created_by]      VARCHAR (20)   NULL,
    [created_date]    DATETIME       CONSTRAINT [DF_company_info_created_date] DEFAULT (getdate()) NULL,
    [updated_by]      VARCHAR (20)   NULL,
    [updated_date]    DATETIME       NULL,
    [landline_number] VARCHAR (16)   NULL,
    [contact_number]  VARCHAR (10)   NULL,
    CONSTRAINT [PK_company_info] PRIMARY KEY CLUSTERED ([company_id] ASC)
);

