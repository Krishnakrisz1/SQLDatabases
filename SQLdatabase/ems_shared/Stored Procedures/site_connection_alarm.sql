
-- EXEC [ems_shared].[mas].[site_connection_alarm]
CREATE PROCEDURE [mas].[site_connection_alarm]
AS
BEGIN
	BEGIN TRY
		BEGIN TRANSACTION
			DECLARE @tblTmpSiteHealthAll VARCHAR(255);
			DROP TABLE IF EXISTS #tblTmpSiteHealthAll;

		Select msi.site_id ,msi.site_short_name,msi.site_name,msi.ref_gateway_type, msi.ref_gateway, msdm.received_on, msdm.received_on_utc, 0 as diff_minutes,  
		[mas].[fn_UtcToStdDatetime](msdm.received_on_utc,msi.country_utc_offset) as stddatetime, [mas].[fn_UtcToStdDatetime](GETUTCDATE(),msi.country_utc_offset) as countrydatetime,  
		0 As [site_health_status_id], 0 as site_active_status_id,msdm.site_power_device_id         
		  Into #tblTmpSiteHealthAll        
		 from [mas].[site_info] as msi with(nolock)            
		  Left outer join [mas].[site_device_mapping] as msdm with(nolock) ON msdm.site_id  = msi.site_id             
		  Where msi.is_deleted=0  and msdm.site_device_id = 6 and msdm.is_deleted = 0 and msdm.received_on is not null;
  

		   Update tmp set tmp.diff_minutes = DateDiff(MINUTE,tmp.stddatetime,tmp.countrydatetime)  
		 from #tblTmpSiteHealthAll as tmp with(nolock)  
		 Where tmp.received_on_utc Is Not Null; 



		 Update tmp Set tmp.site_health_status_id = (  
		  Select top 1 Isnull(matched_site_device_health_id,0) from (SELECT       
		  CASE   
		   WHEN site_down_minuts_min <= tmp.diff_minutes AND (site_down_minuts_max >= tmp.diff_minutes OR Isnull(site_down_minuts_max,0) = 0) THEN site_device_health_id  
				ELSE NULL  END AS matched_site_device_health_id  
		  FROM [mas].[site_device_health_status]) as Final Where matched_site_device_health_id IS NOT NULL)  
		 from #tblTmpSiteHealthAll as tmp with(nolock)  
		 Where received_on_utc Is Not Null; 
 
		 Update tmp set [site_health_status_id] = 4, site_active_status_id = Case when site_health_status_id = 4 Then 1 else 1 end -- 4 = Down , 1 = Inactive Status  
		 from #tblTmpSiteHealthAll as tmp with(nolock)  
		 Where tmp.received_on_utc Is Null Or site_health_status_id = 4;
 
		 select site_short_name,site_name,
		 CASE WHEN site_health_status_id = 4 THEN 'Down' 			  
			  ELSE 'Good' 
			  END AS site_status from #tblTmpSiteHealthAll;

		Declare @site_down_minuts_min INT;
		select @site_down_minuts_min = site_down_minuts_min from [mas].[site_device_health_status]
		where site_device_health_id = 4

		

 			INSERT INTO ems_basic.exi_trans.exi_sys_traps_info 
			([ref_gateway], [ref_gateway_code], [site_id_name], 
			 [alarm_id], [alarm_desc], [alarm_status], [alarm_severity], [alarm_datetime], 
			 [is_resolved], [received_on],  [logged_on], [site_id], 
			 [site_code], [received_on_utc], alert_type)
		SELECT 
			tmpsh.ref_gateway, tmpsh.site_short_name, tmpsh.site_name, 
			tai.alert_id, tai.alert_desc, 1, tai.ref_alert_severity, CONVERT(VARCHAR(19), GETDATE(), 103) + '-' + CONVERT(VARCHAR(8), GETDATE(), 8), 0, 
			DATEADD(MINUTE, @site_down_minuts_min, tmpsh.received_on), GETDATE(), tmpsh.site_id, tmpsh.site_short_name, 
			DATEADD(MINUTE, @site_down_minuts_min, tmpsh.received_on_utc), 'Reactive'
		FROM 
			#tblTmpSiteHealthAll AS tmpsh WITH (NOLOCK)
			LEFT JOIN [mas].[alert_info] AS tai WITH (NOLOCK) 
				ON tai.alert_id = 67 
				AND tai.is_deleted = 0 and  tmpsh.site_health_status_id = 4 AND is_active = 0
		WHERE 
			tmpsh.site_health_status_id = 4 
			AND NOT EXISTS (
				SELECT 1 
				FROM ems_basic.exi_trans.exi_sys_traps_info AS exi
				WHERE exi.site_id = tmpsh.site_id 
				AND exi.alarm_id = 67 
				AND exi.is_resolved = 0
			);


		UPDATE ems_basic.exi_trans.exi_sys_traps_info
		SET is_resolved = 1 ,alarm_status = 0,updated_on = GETDATE(),received_time_resolved = GETDATE(),received_on_utc = GETUTCDATE()
		FROM #tblTmpSiteHealthAll AS tmpsh with (nolock)
		WHERE ems_basic.exi_trans.exi_sys_traps_info.site_id = tmpsh.site_id
		AND tmpsh.site_health_status_id <> 4 
		AND ems_basic.exi_trans.exi_sys_traps_info.alarm_id = 67
		AND ems_basic.exi_trans.exi_sys_traps_info.is_resolved = 0;

		COMMIT TRANSACTION
	END TRY
	BEGIN CATCH
        IF (XACT_STATE() <> 0)
            BEGIN
                ROLLBACK TRANSACTION
            END
		declare @MsgId int, @Msg varchar(255);
        SET @MsgId= -1 --ERROR_NUMBER()
		SET @Msg=ERROR_MESSAGE()	
		SELECT @MsgId [MsgId],@Msg [Msg]
     END CATCH      

END

 