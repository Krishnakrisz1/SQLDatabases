CREATE PROCEDURE [mas].[usp_get_company_details]
(    
	    @company_id int = 0,
        @short_name varchar(256),
        @company_name varchar(256),
        @country_code int,
        @company_address varchar(256),
        @logo_path varchar(256),
		@is_deleted int           
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT company_id, short_name, company_name, country_code,company_address, logo_path as user_name 
	from [mas].[company_info] with(nolock) where company_name= @company_name And country_code = 0
		   And (ISNULL(@is_deleted,0) = 0 Or is_deleted =  case when @is_deleted = 1 then 0 when @is_deleted = 2 then 1 end)	   
END;

--Exec [mas].[usp_get_company_details]
