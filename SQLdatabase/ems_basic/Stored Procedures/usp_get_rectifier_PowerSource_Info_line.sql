-- Exec [exi_trans].[usp_get_rectifier_PowerSource_Info_line] 405,12

--select * from exi_trans.exi_ps_input_info
CREATE Procedure [exi_trans].[usp_get_rectifier_PowerSource_Info_line]
(
	@controller_id int = 0,
	@user_id int = 0
)
As
DECLARE @received_on DATE = '';
Begin
BEGIN TRY
		BEGIN TRANSACTION
SELECT top 1  @received_on = received_on
FROM exi_trans.exi_ps_input_info AS tpsi WITH (NOLOCK)
JOIN exi_mas.grid_phase_type AS mgph WITH (NOLOCK) ON mgph.phase_type_id = tpsi.ac_phase_type
WHERE tpsi.ref_controller_id = @controller_id and tpsi.ac_phase_type ! = 'noSuchObje' 
order by tpsi.received_on desc;

IF @received_on >= DATEADD(HOUR, -24, GETDATE())
BEGIN
    SELECT 
        mgph.phase_type,
        tpsi.grid_neutral_curr,
        tpsi.phase1_volt, tpsi.phase2_volt, tpsi.phase3_volt,
        tpsi.phase1_curr, tpsi.phase2_curr, tpsi.phase3_curr,
        tpsi.phase1_freq, tpsi.phase2_freq, tpsi.phase3_freq,
        tpsi.received_on
    FROM exi_trans.exi_ps_input_info AS tpsi WITH (NOLOCK)
    LEFT JOIN exi_mas.grid_phase_type AS mgph WITH (NOLOCK) 
            ON mgph.phase_type_id = 
                CASE 
                    WHEN ISNUMERIC(CAST(tpsi.ac_phase_type AS VARCHAR)) = 1 THEN CAST(tpsi.ac_phase_type AS INT)
                    ELSE 1
                END
    WHERE tpsi.ref_controller_id = @controller_id AND tpsi.received_on >= DATEADD(HOUR, -36, GETDATE()) AND tpsi.phase1_volt ! = 'noSuchObje'
    ORDER BY tpsi.received_on DESC;
END
Else 
Begin
 SELECT TOP 1000
        mgph.phase_type,
        tpsi.grid_neutral_curr,
        tpsi.phase1_volt, tpsi.phase2_volt, tpsi.phase3_volt,
        tpsi.phase1_curr, tpsi.phase2_curr, tpsi.phase3_curr,
        tpsi.phase1_freq, tpsi.phase2_freq, tpsi.phase3_freq,
        tpsi.received_on
    FROM exi_trans.exi_ps_input_info AS tpsi WITH (NOLOCK)
    LEFT JOIN exi_mas.grid_phase_type AS mgph WITH (NOLOCK) 
            ON mgph.phase_type_id = 
                CASE 
                    WHEN ISNUMERIC(CAST(tpsi.ac_phase_type AS VARCHAR)) = 1 THEN CAST(tpsi.ac_phase_type AS INT)
                    ELSE 1
                END
    WHERE tpsi.ref_controller_id = @controller_id AND tpsi.phase1_volt ! = 'noSuchObje'
    ORDER BY tpsi.received_on DESC;
End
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




