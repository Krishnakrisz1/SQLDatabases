-- select * from mas.site_info
-- Exec [mas].[usp_get_user_site_access_permission_list] 78,78,0,'',1,10 
CREATE Procedure [mas].[usp_get_user_site_access_permission_list](
	 @req_user_id int = 0,
	 @user_id int = 0,      
	 @is_activestatus int = 0,   -- 0= All, 1 = Active, 2 = InActive       
	 @searchtext varchar(256)='',      
	 @pagenumber int = 0,          
	 @viewrecords int = 10      
)
As
Begin

If(@pagenumber > 0)      
       set @pagenumber = @pagenumber - 1; 
		
 SELECT *, MIN(row_no) OVER() AS minvalue, MAX(row_no) OVER() AS maxvalue FROM(
 Select Row_Number() Over(Order by msg.gs_map_id)  as row_no,  
	msg.s_no,msg.gs_map_id,msg.ref_func_group,msg.ref_func_sub_group,
	msg.ref_user,msg.ref_user_as_manager,msg.ref_site,msg.is_deleted,
	case when isnull(msg.is_deleted,0) = 0 then 'Active' else 'Inactive' end as site_status,
	'' as modify_by, getdate() as modify_on,
	COUNT(msg.gs_map_id) OVER() AS totalcount,msi.site_short_name,msi.site_name,
	msi.ref_company_id,msi.ref_gateway_type
	from [mas].[group_site_map_info] as msg with(nolock)  
	LEFT JOIN [mas].[site_info] as msi  with(nolock) on msg.ref_site =  msi.site_id    	
	WHERE (Isnull(@is_activestatus,0) = 0 Or msg.is_deleted =  case when @is_activestatus = 1 then 0 when @is_activestatus = 2 then 1 end)        
	AND msg.ref_user = @req_user_id  	
	--Order by msi.is_deleted         
	--OFFSET @pagenumber * @viewrecords ROWS         
	--FETCH NEXT @viewrecords ROWS ONLY 
  ) As FinalData

End



