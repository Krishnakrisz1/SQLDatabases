
CREATE PROCEDURE [dbo].[InsertLog]
(
	@level varchar(50),
	@callsite varchar(max),
	@type varchar(max),
	@message varchar(max),
	@stackTrace varchar(max),
	@innerException varchar(max),
	@addtionalInfo varchar(max)
)
AS 
BEGIN
	INSERT INTO [dbo].[Logs]
	(
		[Level],
		[CallSite],
		[Type],
		[Message],
		[StackTrace],
		[InnerException],
		[AddtionalInfo]
	)
	VALUES
	(
		@level,
		@callsite,
		@type,
		@message,
		@stackTrace,
		@innerException,
		@addtionalInfo
	)

END
