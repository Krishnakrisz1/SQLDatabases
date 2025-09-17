-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>

-- select * from [exi_trans].[exi_sys_traps_info]
/*  Exec [exi_trans].[sp_insert_update_exi_sys_trap_info] 'IN-1019563','IN-1019563',N'{
	  "SiteCode": "Scomode 3",
	  "AlarmId": "7",
	  "AlarmDesc": "AOL",
	  "AlarmStatus": "1",
	  "AlarmSeverity": "0",
	  "AlarmDatetime": "19/06/25-14:23:21"
	}',
	'2025-06-19 14:23:30.000'
	*/
-- =============================================
CREATE PROCEDURE [exi_trans].[sp_insert_update_exi_sys_trap_info]
(
@site_code varchar(10),
@controller_code varchar(15),
@trap_Json VARCHAR(MAX),
@received_on varchar(30)
)
AS
BEGIN
DECLARE @SysTraps as [exi_trans].[tvp_exi_sys_traps_info]
DECLARE @MsgId INT,@Msg VARCHAR(350)
BEGIN TRY
   BEGIN TRANSACTION

	  Declare @site_id int, @gateway_id int, @gateway_code varchar(64) = '',@utcoffset varchar(10) = '+08:00', @utcdatetime datetime,@logged_on datetime;
	  SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
	  from [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

	  if(Isnull(@utcoffset,'') = '')
		set @utcoffset = '+08:00';

		Select @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on,@utcoffset)

	  Declare @controller_id int
	  SELECT @controller_id = controller_id from [ems_shared].[mas].[fn_Get_Controller_ID](@site_code,@controller_code);
	  
		INSERT INTO @SysTraps
		SELECT [SiteCode],[AlarmId],[AlarmDesc],[AlarmStatus],[AlarmSeverity],[AlarmDatetime]
		FROM OPENJSON(@trap_Json)
					 WITH ([SiteCode] varchar(30),[AlarmId] varchar(10),[AlarmDesc] varchar(150),
					 [AlarmStatus] varchar(10),[AlarmSeverity] varchar(10),[AlarmDatetime] varchar(30))
	   /*
	    MERGE [exi_trans].[exi_sys_traps_info] S
		USING
		(
		 SELECT [SiteCode],[AlarmId],[AlarmDesc],
		 [AlarmStatus],[AlarmSeverity],[AlarmDatetime]
		 FROM @SysTraps
		 ) as D
		 ON(S.[ref_gateway_code]=@gateway_code AND S.[controller_code]=@controller_code AND S.[site_id_name]=D.[SiteCode] AND S.[alarm_id]=D.[AlarmId] AND S.[is_resolved]=0)
		 WHEN MATCHED AND D.[AlarmStatus]='0' THEN
		 UPDATE SET S.[alarm_status]=D.[AlarmStatus],S.[is_resolved]=1,
		 S.[resolved_on]=D.[AlarmDatetime],S.[updated_on]=getdate(),S.[received_time_resolved]=@received_on, [alert_type] = 'Trap'
		 WHEN NOT MATCHED AND D.[AlarmStatus]='1' THEN
		 INSERT ([ref_gateway_code],[controller_code],[site_id_name],[alarm_id],[alarm_desc],[alarm_status],[alarm_severity],[alarm_datetime],[received_on],[alert_type])
		 VALUES(@gateway_code,@controller_code,D.[SiteCode],D.[AlarmId],D.[AlarmDesc],
		 D.[AlarmStatus],D.[AlarmSeverity],D.[AlarmDatetime],@received_on, 'Trap');*/

		 /* NEW Code - Start */
		UPDATE S
			SET 
				S.[alarm_status] = T.[AlarmStatus],
				S.[is_resolved] = 1,
				S.[resolved_on] = T.[AlarmDatetime],
				S.[updated_on] = GETDATE(),
				S.[received_time_resolved] = @received_on,
				S.[alert_type] = 'Trap'
			FROM [exi_trans].[exi_sys_traps_info] S WITH (ROWLOCK)
			LEFT JOIN [ems_shared].[exi_mas].[site_controller_info] sci on sci.controller_code = @controller_code
			JOIN @SysTraps T
				ON S.[ref_gateway_code] = @gateway_code
				AND S.[controller_code] = @controller_code
				AND S.[site_id_name] = T.[SiteCode]
				AND S.[alarm_id] = T.[AlarmId]
				AND S.[is_resolved] = 0

			WHERE T.[AlarmStatus] = '0' and S.cabin_type = sci.cabin_type;
			DECLARE @UpdateCount INT = @@ROWCOUNT;

		INSERT INTO [exi_trans].[exi_sys_traps_info]
			([ref_gateway_code], [controller_code], [site_id_name], [alarm_id], [alarm_desc],
			 [alarm_status], [alarm_severity], [alarm_datetime], [received_on], [cabin_type], [alert_type])
		SELECT DISTINCT
			@gateway_code, @controller_code, T.[SiteCode], T.[AlarmId], T.[AlarmDesc],
			T.[AlarmStatus], A.[ref_alert_severity], T.[AlarmDatetime], @received_on, sci.cabin_type, 'Trap'
		FROM @SysTraps T
		INNER JOIN [ems_shared].[mas].[alert_info] A  WITH(NOLOCK) ON A.[alert_id] = T.[AlarmId] AND A.[from_device] = 1
		LEFT JOIN [ems_shared].[exi_mas].[site_controller_info] sci WITH(NOLOCK) ON sci.controller_code = @controller_code
		WHERE T.[AlarmStatus] = '1'
		AND NOT EXISTS (
			SELECT 1
			FROM [exi_trans].[exi_sys_traps_info] S WITH (NOLOCK)
			WHERE S.[ref_gateway_code] = @gateway_code
			  AND S.[controller_code] = @controller_code
			  AND S.[site_id_name] = T.[SiteCode]
			  AND S.[alarm_id] = T.[AlarmId]
			  AND S.[is_resolved] = 0
		);
         DECLARE @InsertCount INT = @@ROWCOUNT;
		/* NEW Code - End */
		
		 --UPDATE GATEWAY REF ID  
		  update [exi_trans].[exi_sys_traps_info] set [ref_gateway]= @gateway_id,site_code = @site_code, 
		  site_id = @site_id, received_on_utc = @utcdatetime
		  where [ref_gateway] is null and [ref_gateway_code]= @gateway_code
		
		  --UPDATE CONTROLLER ID  
		  Update [exi_trans].[exi_sys_traps_info]  set [ref_controller_id] = @controller_id  
		  where [ref_controller_id] is null and [controller_code]= @controller_code    
		  
		    IF @@ROWCOUNT > 0
				BEGIN
				 SELECT @logged_on = MAX(logged_on) FROM  [ems_basic].[exi_trans].[exi_sys_traps_info] WITH(NOLOCK) WHERE site_code = @site_code;
				 -- Exec [ems_shared].[mas].[usp_site_device_mapping_cred_opt] @site_code,@controller_code,3,@logged_on

				-- SET @MsgId = 1
				--SET @Msg = 'Successfully Inserted'
				END; 

				IF @InsertCount > 0
				BEGIN
					SET @MsgId = 1;
					SET @Msg = 'Successfully Inserted';
				END
				ELSE IF @UpdateCount > 0
				BEGIN
					SET @MsgId = 1;
					SET @Msg = 'Successfully Updated';
				END
				ELSE IF (@InsertCount = 0 OR @UpdateCount = 0)
				BEGIN
					SET @MsgId = 1;
					SET @Msg = 'No Insertions/Updates have been made.';
				END
				ELSE
				BEGIN
					SET @MsgId = 1;
					SET @Msg = 'Alarms not mapped';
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





