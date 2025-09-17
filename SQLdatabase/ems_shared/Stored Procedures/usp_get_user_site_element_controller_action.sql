
--exec[mas].[usp_get_user_site_element_controller_action]17,3,1,2

CREATE PROCEDURE [mas].[usp_get_user_site_element_controller_action]    
(
@site_id  int = 0,
@divice_id  int = 0,
@action_id int =0,
@mode_id int =0
)
AS    
BEGIN
  
 if(@action_id =1)--on
 update [dbo].[device_actionstatus]  set action='ON' where site_id=@site_id and divice_id=@divice_id
if(@action_id =2) --of
 update [dbo].[device_actionstatus]  set action='OFF' where site_id=@site_id and divice_id=@divice_id
if(@mode_id=1)---auto
  update [dbo].[device_actionstatus]  set mode=1 where site_id=@site_id and divice_id=@divice_id
if(@mode_id=2)--manula
  update [dbo].[device_actionstatus]  set mode=2 where site_id=@site_id and divice_id=@divice_id
END
select site_id,divice,divice_id,mode,action from [dbo].[device_actionstatus]
where @site_id=site_id

--select* from  [dbo].[device_actionstatus]

--ALTER TABLE [dbo].[device_actionstatus]
--ADD mode int;


--update [dbo].[device_actionstatus] set mode=1 where divice='DC'





