ALTER ROLE [db_ddladmin] ADD MEMBER [QARead];


GO
ALTER ROLE [db_backupoperator] ADD MEMBER [QARead];


GO
ALTER ROLE [db_datareader] ADD MEMBER [QARead];


GO
ALTER ROLE [db_datawriter] ADD MEMBER [QARead];

