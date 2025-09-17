-- =============================================  
-- Author:  <Author,,Name>  
-- Create date: <Create Date,,>  
-- Description: <Description,,>  
-- =============================================  
-- EXEC [mas].[sp_insert_update_site] 0,'SPEC000002','EXICOM-INHOUSE','101.619958','3.006588','Kota kemmuning, Shah Alam, Selongar, Malaysia',3,1,'Admin'  
CREATE PROCEDURE [mas].[sp_insert_update_site]   
(  
@site_id int,  
@customer_code varchar(10),  
@site_name varchar(50),  
@site_long varchar(20),  
@site_lat varchar(20),  
@site_address varchar(150),  
@site_controllers_count int,  
@is_active bit,  
@created_by varchar(30)  
)  
AS  
BEGIN  
 -- SET NOCOUNT ON added to prevent extra result sets from  
 -- interfering with SELECT statements.  
 SET NOCOUNT ON;  
  
 DECLARE @MsgId INT, @Msg VARCHAR(250)  
 BEGIN TRANSACTION  
    BEGIN TRY  
   
     IF (@site_id = 0)  
     BEGIN  
            DECLARE @maxVal INT  
      SELECT @maxVal = ISNULL(max([site_id]),1) from [mas].[tblSite] with (nolock)
        
      DBCC CHECKIDENT('[mas].[tblSite]', RESEED, @maxVal)  
  
      INSERT INTO [mas].[tblSite]  
      (  
      [customer_code],[site_code],[site_name],[site_long],[site_lat],  
      [site_address],[site_controllers_count],[created_by]  
      )  
      VALUES  
      (  
      @customer_code, CONCAT('SPE-',REPLICATE('0',6-LEN(RTRIM(@maxVal))) + RTRIM(@maxVal+1)),  
      @site_name,@site_long,@site_lat,  
      @site_address,@site_controllers_count,@created_by  
      )  
  
      SET @MsgId=1  
         SET @Msg= CONCAT('Site',' => ',CONCAT('[ ',@site_name,' ]'),'  Added Successfully...!')  
     END  
  ELSE  
     BEGIN  
          
       UPDATE [mas].[tblSite]   
    set   
    [site_name]=@site_name,[site_long]=@site_long,  
    [site_lat]=@site_lat,[site_address]=@site_address,  
    [site_controllers_count]=@site_controllers_count,  
    [is_active]=@is_active,[updated_by]=@created_by  
    WHERE [site_id]=@site_id  
  
    SET @MsgId=1  
       SET @Msg= CONCAT('Site',' => ',CONCAT('[ ',@site_name,' ]'),'  Updated Successfully...!')  
     END  
      COMMIT TRANSACTION  
 END TRY  
     BEGIN CATCH  
        IF (XACT_STATE() <> 0)  
            BEGIN  
                ROLLBACK TRANSACTION  
            END  
  
        SET @MsgId=ERROR_NUMBER()  
  SET @Msg=ERROR_MESSAGE()  
  -- SELECT @MsgId [Column1],@Msg [Column2]  
     END CATCH  
  
  SELECT @MsgId [MsgId],@Msg [Msg]  
  
END  
