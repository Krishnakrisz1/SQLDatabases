-- Exec [mas].[usp_site_element_control_auto_schedule]
CREATE Procedure [mas].[usp_site_element_control_auto_schedule]
As
Begin

	DECLARE @tblTmpSiteElmnt VARCHAR(50);
	Select @tblTmpSiteElmnt='tblTmpSiteElmntCtrl' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT)) 
	
	DROP TABLE IF EXISTS #@tblTmpSiteElmnt;
	
	-- For Test
	/*
	-- On
	Update mas.site_element_control_scheduler set start_datetime = DATEADD(MINUTE,151,getdate()) ,
	end_datetime = DATEADD(MINUTE,153,getdate()) 
	where s_no = 1

	-- Off
	Update mas.site_element_control_scheduler set end_datetime = DATEADD(MINUTE,151,getdate()) ,
	start_datetime = DATEADD(MINUTE,153,getdate()) 
	where s_no = 2 

	*/

    Declare @UtcOffset varchar(10) = '+08:00', @curtdatetime datetime;
	DECLARE @hourMinutesFormat VARCHAR(10) = 'HH:mm';
	Select @curtdatetime = [mas].[fn_UtcToStdDatetime](GETUTCDATE(),@utcoffset);
	--Select @curtdatetime

	Select  ROW_NUMBER() Over(Order by mseco.s_no) as row_no, Cast(start_datetime as time) as starttime, CAST(end_datetime as time) as endtime,
	Case when FORMAT(start_datetime, @hourMinutesFormat) = FORMAT(@curtdatetime, @hourMinutesFormat) then 1 else 0 end as is_status,
    mseco.site_id, mseco.site_code, mseco.ref_site_elmt_ctrlr_type_id, mseco.operate_mode_id, mseco.mod_column_id
	Into #@tblTmpSiteElmnt
	from mas.site_element_control_scheduler as msecs 
	Inner join mas.site_element_control_operate_mode as mseco 
	on msecs.ref_site_elmt_ctrlr_type_id = mseco.ref_site_elmt_ctrlr_type_id
	and mseco.mod_column_id = msecs.mod_column_id
	Where msecs.is_deleted = 0 and mseco.is_deleted = 0 and mseco.operate_mode_id = 1 -- automatic only
	And (Isnull(start_datetime,'') != '' Or  Isnull(end_datetime,'') != '')
	And (FORMAT(start_datetime, @hourMinutesFormat) = FORMAT(@curtdatetime, @hourMinutesFormat)
	OR FORMAT(end_datetime, @hourMinutesFormat) = FORMAT(@curtdatetime, @hourMinutesFormat));
	
	-- Select * From #@tblTmpSiteElmnt;

	If((Select Count(*) From #@tblTmpSiteElmnt) > 0)
	Begin

	Declare @strLoop int = 1, @tblCnt int = 0;	

	Select @tblCnt = Isnull(Count(*),0) From #@tblTmpSiteElmnt;

		While(@strLoop <= @tblCnt)
		Begin 

		Declare @site_id  int = 0,  
		 @site_elmt_ctrlr_type_id int = 0,  
		 @is_status bit = 0,  
		 @is_mode_of_operate int = 0,  
		 @mod_column_id int = 0,  
		 @user_id int = -1 -- for Data update by system.  

		 Select 
		 @site_id = site_id,
		 @site_elmt_ctrlr_type_id = ref_site_elmt_ctrlr_type_id,
		 @is_status = is_status,
		 @is_mode_of_operate = operate_mode_id,
		 @mod_column_id = mod_column_id
		 from #@tblTmpSiteElmnt Where row_no = @strLoop;

		 EXEC [mas].[usp_update_element_control] @site_id,@site_elmt_ctrlr_type_id,@is_status,@is_mode_of_operate,@mod_column_id,@user_id;

		 Set @strLoop = @strLoop + 1;
		End

	End

	Drop Table #@tblTmpSiteElmnt; 

End




