-- Exec [mas].[usp_call_job_schedulers]
CREATE Proc [mas].[usp_call_job_schedulers]
as
begin
  
  --===== AC, DC and ELCB  Automatic On/Off  Procedure
    Exec [mas].[usp_site_element_control_auto_schedule];

end