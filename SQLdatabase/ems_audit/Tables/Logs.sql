CREATE TABLE [dbo].[Logs] (
    [Id]             INT            IDENTITY (1, 1) NOT NULL,
    [Level]          NVARCHAR (MAX) NOT NULL,
    [CallSite]       NVARCHAR (MAX) NOT NULL,
    [Type]           NVARCHAR (MAX) NOT NULL,
    [Message]        NVARCHAR (MAX) NOT NULL,
    [StackTrace]     NVARCHAR (MAX) NOT NULL,
    [InnerException] NVARCHAR (MAX) NOT NULL,
    [AddtionalInfo]  NVARCHAR (MAX) NOT NULL,
    [LoggedOnDate]   DATETIME       CONSTRAINT [DF_Logs_Timestamp] DEFAULT (getdate()) NOT NULL,
    CONSTRAINT [PK_Logs] PRIMARY KEY CLUSTERED ([Id] ASC)
);

