CREATE TABLE [mas].[user_role] (
    [s_no]             INT           IDENTITY (1, 1) NOT NULL,
    [role_id]          INT           NOT NULL,
    [role_name]        VARCHAR (30)  NULL,
    [is_deleted]       BIT           CONSTRAINT [DF_user_role_is_deleted] DEFAULT ((0)) NULL,
    [created_by]       VARCHAR (25)  NULL,
    [created_date]     DATETIME      CONSTRAINT [DF_user_role_created_date] DEFAULT (getdate()) NULL,
    [updated_by]       VARCHAR (25)  NULL,
    [updated_date]     DATETIME      NULL,
    [role_description] VARCHAR (256) NULL,
    [is_priority]      INT           NULL,
    CONSTRAINT [PK_user_role] PRIMARY KEY CLUSTERED ([role_id] ASC)
);

