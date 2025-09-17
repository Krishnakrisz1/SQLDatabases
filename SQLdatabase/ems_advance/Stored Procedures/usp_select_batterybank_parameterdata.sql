
-- Exec [trans].[usp_select_batterybank_parameterdata] 31,7
CREATE PROCEDURE [trans].[usp_select_batterybank_parameterdata]
(
  @site_id  int = 0,
  @module_id int = 0
)
As
Begin
IF (@site_id IS NOT NULL AND @module_id IS NOT NULL)
BEGIN
    IF (@module_id = 7)
    BEGIN
      DECLARE @tblTmpMasterdata VARCHAR(50), @tblTmpTransdata  VARCHAR(50),@tblTmpTransColdata  VARCHAR(50),@tblTmpUnPvtColdata  VARCHAR(50);
	
	Declare @ref_gateway int =0;
	Select  @ref_gateway=ref_gateway from [ems_shared].[mas].[site_info] where site_id=@site_id;

    Select @tblTmpMasterdata='tblTmpParamdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))  
	Select @tblTmpTransdata='tblTmpTransdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))  	
	Select @tblTmpUnPvtColdata='tblTmpUnPvtColdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))


		--==================== EB Power Source Input Parameter  ==============================

	 Select ROW_NUMBER() Over(ORDER BY @module_id) as row_no,col_name,col_display_name,col_uom,is_display,col_data_type,col_data_len
	 into #@tblTmpMasterdata
	 From (
		--select  case WHEN col_name = 'current' THEN '[current]' ELSE  col_name  END As col_name,
		select  col_name,
		col_display_name,col_uom,is_display,col_data_type,col_data_len 
		
		from  [ems_shared].[mas].[module_columns_info] with(nolock) 
		where ref_module=@module_id and col_type='T' and is_display=1
		union all
		Select 'received_on'as col_name,'Received On','',1,'varchar','50'
				
		) As FinalData 

		--- ===================  Transaction Data =============================

		Select top 1 * into #@tblTmpTransdata from [trans].[meter_data_bb] with(nolock) Where ref_gateway = @ref_gateway Order by received_on Desc
	
	

Declare @SetQuery nvarchar(max) ='',@SetUnpivot nvarchar(1024)=' From #@tblTmpTransdata) Trans UNPIVOT (trans_col_value for trans_col_name IN(' ,
@CntRow int = 0, @LopVal int  = 1, @TransConCatColName nvarchar(max)='', @GetConCatColName nvarchar(max)='';

Select @CntRow = COUNT(*) From #@tblTmpMasterdata

Create Table #@tblTmpUnPvtColdata
(
  RowId int identity(1,1),
  trans_col_name varchar(256),
  trans_col_value varchar(50)
)
--select * from #@tblTmpMasterdata;

Select @SetQuery = ' Insert Into #@tblTmpUnPvtColdata(trans_col_name,trans_col_value) 
Select trans_col_name, Convert(varchar(50),trans_col_value) From (Select ';


While(@LopVal <=  @CntRow)
Begin
    
	Declare @Col_Name varchar(256) ='', @Col_Value varchar(50)='',@col_data_type varchar(50)='',@col_data_len varchar(50);

	Select @Col_Name = [col_name], @col_data_type = [col_data_type], @col_data_len = Convert(varchar,col_data_len) From #@tblTmpMasterdata Where row_no = @LopVal;	

    Select @TransConCatColName +=  'CAST(ISNULL(' + @Col_Name + ',0) As ' + @col_data_type +'('+ @col_data_len +')) As '+ @Col_Name + Case When @Col_Name = 'received_on' Then '' Else ',' End;

	Set @GetConCatColName += @Col_Name + Case When @Col_Name = 'received_on' Then '' Else ',' End ;

	Set @LopVal = @LopVal + 1;

End
 
Set @SetQuery = @SetQuery + @TransConCatColName + @SetUnpivot + @GetConCatColName;

Set @SetQuery = @SetQuery + ')) As unpvt'; 


--Print @SetQuery

EXEC (@SetQuery)

-- Select * from #@tblTmpUnPvtColdata;

Select mst.row_no,mst.col_name,	mst.col_display_name, 
Case When lower(mst.col_name) = 'received_on' Then Convert(varchar(20),CAST(upvt.trans_col_value As datetime),120)
Else upvt.trans_col_value End As col_value,
mst.col_uom,upvt.trans_col_name,
 CAST(1 AS bit) AS status,
		 'Success' AS message
from #@tblTmpMasterdata as mst with(nolock)
Inner Join #@tblTmpUnPvtColdata as upvt with(nolock) 
On mst.[col_name] = upvt.trans_col_name

 Select * from #@tblTmpMasterdata;

Drop Table #@tblTmpMasterdata;
Drop Table #@tblTmpTransdata;
Drop Table #@tblTmpUnPvtColdata;
       END
    ELSE
		BEGIN
			SELECT CAST(0 AS bit) AS status ,'Invalid Input Parameters' AS message;
		END
END
ELSE
		BEGIN
			SELECT CAST(0 AS bit) AS status ,'Invalid Input Parameters' AS message;
		END



End
