 -- Exec [mas].[usp_get-mst_user_role_list] 0,1,'',0,1,0 
CREATE Procedure [mas].[usp_get-mst_user_role_list]      
(  
--Declare     
 @user_id int = 0,      
 @is_activestatus int = 0,   -- 0= All, 1 = Active, 2 = InActive       
 @searchtext varchar(256)='',      
 @pagenumber int = 0,          
 @viewrecords int = 10,
 @role_id int = 0     
)      
As      
Begin 

If(@pagenumber > 0)      
       set @pagenumber = @pagenumber - 1; 
		
 SELECT *, MIN(row_no) OVER() AS minvalue, MAX(row_no) OVER() AS maxvalue FROM(
 Select Row_Number() Over(Order by mri.role_id)  as row_no,      
mri.s_no, mri.role_id, mri.role_name, mri.role_description, mri.is_deleted,
case when isnull(mri.is_deleted,0) = 0 then 'Active' else 'Inactive' end as role_status,
mri.updated_by as modify_by, mri.created_date as modify_on,
COUNT(mri.role_id) OVER() AS totalcount
 from [mas].[user_role] as mri with(nolock)
 Where (Isnull(@is_activestatus,0) = 0 Or mri.is_deleted =  case when @is_activestatus = 1 then 0 when @is_activestatus = 2 then 1 end)  
 AND ((IsNuLL(@role_id,0)) = 0 OR mri.role_id = @role_id) and mri.is_deleted = 0
 -- And(ISNULL(@searchtext,'') = '' Or msi.site_short_name like '%' + @searchtext +'%')      
  --Order by msi.is_deleted         
  --OFFSET @pagenumber * @viewrecords ROWS         
  --FETCH NEXT @viewrecords ROWS ONLY 
  ) As FinalData ORDER BY 
    modify_on DESC; 

End


--select * from [mas].[user_role]
