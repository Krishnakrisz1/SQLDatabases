CREATE PROCEDURE [mas].[usp_get_company_list]
(    
    
    @is_active_status int,  -- 0 = All,  1 = Active, 2 = Inactive 
	@searchtext varchar(256)='',      
	@pagenumber int,          
	@viewrecords int 		
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT s_no,company_id, short_name, company_name, company_address, contact_number, landline_number, country_code,logo_path, is_deleted
	from [mas].[company_info] with(nolock) 
where (ISNULL(@is_active_status,0) = 0 Or is_deleted = case when isnull(@is_active_status,0) = 2 then 1 else 0 end)	   
END;

--Exec [mas].[usp_get_company_list]1,1,1,''
