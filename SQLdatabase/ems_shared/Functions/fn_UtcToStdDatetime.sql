
-- select [mas].[fn_UtcToStdDatetime]('2023-05-15 00:20:00.000','+08:00')

CREATE FUNCTION [mas].[fn_UtcToStdDatetime]
(	
	@getDateTime datetime='',
	@getUtcOffSet varchar(10)=''
)
RETURNS datetime
AS
Begin

declare @MinSymbol varchar(2)=''	
	
	
	select @MinSymbol=substring(@getUtcOffSet,1,1)
	
	
	if(@MinSymbol='+')
	Begin
		set @getUtcOffSet=replace(@getUtcOffSet,'+','')
	End
	else if(@MinSymbol='-')
	Begin
	  set @getUtcOffSet=replace(@getUtcOffSet,'-','')
	End

   declare @min int
   declare @retDate datetime=''

   if(@getUtcOffSet!=null or @getUtcOffSet!='')
   Begin
	 
	  select @min= (DATEPART(HOUR,@getUtcOffSet)*60)+DATEPART(MINUTE,@getUtcOffSet)

	  declare @Conv varchar(10)=@MinSymbol+@min

	  --select @retDate= DATEADD(MINUTE,cast(@conv as int),@getDateTime);
	  if(@MinSymbol='+')
	  begin
		select @retDate= DATEADD(MINUTE,+@min,@getDateTime);
	  end
	  else if(@MinSymbol='-')
	  Begin
	  select @retDate= DATEADD(MINUTE,-@min,@getDateTime);
	  End
   End

	return @retDate 
End
