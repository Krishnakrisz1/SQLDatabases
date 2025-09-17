

-- Exec [trans].[usp_select_heat_ex_parameterdata] 56,8
CREATE PROCEDURE [trans].[usp_select_heat_ex_parameterdata]
(
--declare
  @site_id  int = 0,
  @module_id int = 0
)
As
Begin

IF (@site_id IS NOT NULL AND @module_id IS NOT NULL)
BEGIN
    IF (@module_id = 8)
    BEGIN
      DECLARE @tblTmpMasterdata VARCHAR(50), @tblTmpTransdata  VARCHAR(50),@tblTmpTransColdata  VARCHAR(50),@tblTmpUnPvtColdata  VARCHAR(50),@received_on VARCHAR(30),@utcdatetime DATETIME,@utcoffset VARCHAR(10) = '+08:00';
	
	Declare @ref_gateway int =0;
	Select  @ref_gateway=ref_gateway from [ems_shared].[mas].[site_info] where site_id=@site_id;

    Select @tblTmpMasterdata='tblTmpParamdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))  
	Select @tblTmpTransdata='tblTmpTransdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))  	
	Select @tblTmpUnPvtColdata='tblTmpUnPvtColdata' +CONVERT(VARCHAR(10),CAST(RAND() * 1000000 AS INT))


		--==================== EB Power Source Input Parameter  ==============================

	 Select ROW_NUMBER() Over(ORDER BY @module_id) as row_no,col_name,col_display_name,col_uom,is_display,col_data_type,col_data_len
	 into #@tblTmpMasterdata
	 From (
		select  col_name,col_display_name,col_uom,is_display,col_data_type,col_data_len 
		
		from  [ems_shared].[mas].[module_columns_info] with(nolock) 
		where ref_module=@module_id and col_type='T' and is_display=1
		union all
		Select 'received_on'as col_name,'Received On','',1,'varchar','50'
				
		) As FinalData 

		--- ===================  Transaction Data =============================

		Select top 1 * into #@tblTmpTransdata from trans.meter_data_heat_ex with(nolock) Where ref_gateway = @ref_gateway Order by received_on Desc
	
	

Declare @SetQuery nvarchar(max) ='',@SetUnpivot nvarchar(1024)=' From #@tblTmpTransdata) Trans UNPIVOT (trans_col_value for trans_col_name IN(' ,
@CntRow int = 0, @LopVal int  = 1, @TransConCatColName nvarchar(max)='', @GetConCatColName nvarchar(max)='';

Select @CntRow = COUNT(*) From #@tblTmpMasterdata

Create Table #@tblTmpUnPvtColdata
(
  RowId int identity(1,1),
  trans_col_name varchar(256),
  trans_col_value varchar(50)
)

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
mst.col_uom,upvt.trans_col_name
from #@tblTmpMasterdata as mst with(nolock)
Inner Join #@tblTmpUnPvtColdata as upvt with(nolock) 
On mst.[col_name] = upvt.trans_col_name

/*				 
IF EXISTS ( Select 'X' 
from #@tblTmpMasterdata as msttrap with(nolock)
Inner Join #@tblTmpUnPvtColdata as upvttrap with(nolock) 
On msttrap.[col_name] = upvttrap.trans_col_name
where  msttrap.[col_name] = 'm_rtn_air_humid' and cast (upvttrap.trans_col_value as decimal(18,2)) > 0.0 )
BEGIN

print 'OPEN';


IF NOT EXISTS (select 'X' from [ems_basic].[exi_trans].[exi_sys_traps_info] where site_id = 14 and alarm_status = 1 and alarm_id = 631)
BEGIN
 INSERT INTO [ems_basic].[exi_trans].[exi_sys_traps_info]
                        (ref_gateway_code, ref_gateway, site_code, site_id_name, alarm_id, alarm_desc, alarm_status, site_id, alarm_severity, alarm_datetime, received_on)
                    VALUES
                        ('IN-1019567', 14, 'IN-1019567', 'Exicom 7', 631, 'High Temperature', 1, 14, 1, FORMAT(CAST(getdate() AS DATETIME), 'dd/MM/yy-HH:mm:ss'), getdate());
print 'inserted successfully'
END

END

IF EXISTS (Select 'X' 
from #@tblTmpMasterdata as msttrap with(nolock)
Inner Join #@tblTmpUnPvtColdata as upvttrap with(nolock) 
On msttrap.[col_name] = upvttrap.trans_col_name
where  msttrap.[col_name] = 'm_rtn_air_humid' and cast (upvttrap.trans_col_value as decimal(18,2)) <= 0.0)
BEGIN
print 'Close';


IF EXISTS (select 'X' from [ems_basic].[exi_trans].[exi_sys_traps_info] where site_id = 14 and alarm_status = 1 and alarm_id = 631)
BEGIN
print 'inside close';

select @received_on = received_on from [ems_basic].[exi_trans].[exi_sys_traps_info] where site_id = 14 and alarm_status = 1  and alarm_id = 631

UPDATE [ems_basic].[exi_trans].[exi_sys_traps_info]
        SET
            alarm_status = 0,
            is_resolved = 1,
            resolved_on = FORMAT(CAST(@received_on AS DATETIME), 'dd/MM/yy-HH:mm:ss'),
            updated_on = GETDATE(),
           -- received_on_utc = @utcdatetime,
            received_time_resolved = @received_on 
WHERE
            site_id = 14 AND alarm_id = '631' and alarm_status = 1;
    

END

END

*/


Drop Table #@tblTmpMasterdata;
Drop Table #@tblTmpTransdata;
Drop Table #@tblTmpUnPvtColdata;
    END
END


END




--select * from [ems_basic].[exi_trans].[exi_sys_traps_info] where alarm_desc = 'High Temperature' and site_id = 14 and alarm_status = 1 and alarm_id = 631


