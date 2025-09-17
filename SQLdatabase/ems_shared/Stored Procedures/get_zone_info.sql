CREATE PROCEDURE get_zone_info
  @p_zone_code VARCHAR(10)
AS
BEGIN
  SELECT zone_code, zone_name
  FROM mas.zone_info
  WHERE zone_code = @p_zone_code;
END;
