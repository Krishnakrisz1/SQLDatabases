
--EXEC [trans].[Execution_gpio_primary_ARStrip] 'IN-1019565','1','1','0','0','2025-04-24 12:29:49.997'

--
CREATE PROCEDURE [trans].[Execution_gpio_primary_ARStrip]
(
    @site_code varchar(10),

	@MIp4 VARCHAR(255),
	@MIp5 VARCHAR(255),
	@Mr5 VARCHAR(255),
	@Mr6 VARCHAR(255),

    @received_on varchar(30)
)
AS
BEGIN
DECLARE @MsgId INT, @Msg VARCHAR(350)
    
    BEGIN TRY
        BEGIN TRAN

        DECLARE @site_id INT, @gateway_id INT, @gateway_code VARCHAR(64) = '',@site_name VARCHAR(64) = '', @utcoffset VARCHAR(10) = '+08:00', @utcdatetime DATETIME, @alert_desc VARCHAR(255), @alarm_severity INT,
		@elmnt_ctrl_type varchar(10) = 'io1';

        SELECT @site_id = site_id, @gateway_id = gateway_id, @gateway_code = gateway_code, @utcoffset = utcoffset
        FROM [ems_shared].[mas].[fn_Get_Gateway_ID](@site_code);

		SELECT @site_name = site_name
        FROM [ems_shared].[mas].[site_info] where @site_code=site_short_name;
	--	select * from [ems_shared].[mas].[site_info] 
        IF ISNULL(@utcoffset, '') = ''
            SET @utcoffset = '+08:00';

        SELECT @utcdatetime = [ems_shared].[mas].[fn_StdToUtcDatetime](@received_on, @utcoffset);

IF @MIp4 IN ( '0','1')
BEGIN
	IF @MIp4 = '0'
		 BEGIN
		   --Exec [ems_shared].[mas].[usp_update_element_control] @site_id,5,1,2,29,1,@elmnt_ctrl_type
			SET @MsgId = 1  
			SET @Msg = 'Successfully Updated_m_r5 ARS Recti ON.' 
		 END
	IF @Mr5 = '1'
		 BEGIN
		 --  Exec [mas].[usp_update_site_remote_control] @site_id,5,0,2,29,1,@elmnt_ctrl_type

			SET @MsgId = 2 
			SET @Msg = 'Successfully Updated_mr5 ARS Recti OFF.' 
		 END 
END

IF @MIp5 IN ('0', '1')
BEGIN
IF @MIp5 = '0'
     BEGIN
       --Exec [ems_shared].[mas].[usp_update_element_control] @site_id,6,1,2,30,1,@elmnt_ctrl_type

	    SET @MsgId = 2 
        SET @Msg = 'Successfully Updated_m_r6 ARS 2 ON.' 
	 END
IF @Mr6 = '1'
     BEGIN
      -- Exec [mas].[usp_update_site_remote_control] @site_id,6,0,2,30,1,@elmnt_ctrl_type 

	    SET @MsgId = 2 
        SET @Msg = 'Successfully Updated_m_r6 ARS 2 OFF.' 
	 END
END
 COMMIT TRAN
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN
        SET @MsgId = ERROR_LINE()
        SET @Msg = ERROR_MESSAGE()
    END CATCH

    SELECT @MsgId AS [MsgId], @Msg AS [Msg]
END
