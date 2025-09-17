--  exec [mas].[usp_dark_theme_updt] 1,0
CREATE Procedure [mas].[usp_dark_theme_updt](
@user_id int = 0,
@is_dark_theme bit = '')
As
Begin

DECLARE @MsgId INT, @Msg VARCHAR(250)

update [ems_shared].[mas].[user_info]
  set is_dark_theme = @is_dark_theme
  where s_no = @user_id;

			SET @MsgId = 1
			SET @Msg = 'Dark Theme Updated Successfully.'


			  SELECT 
        @MsgId AS MsgId,
        @Msg AS Msg,
        CASE 
            WHEN @MsgId > 0 THEN CAST(1 AS BIT) 
            ELSE CAST(0 AS BIT) 
        END AS status,
        CASE 
            WHEN @MsgId > 0 THEN 'Success' 
            ELSE 'Failure' 
        END AS message;
end