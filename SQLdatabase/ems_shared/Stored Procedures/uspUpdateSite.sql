CREATE PROCEDURE uspUpdateSite
    @siteCode VARCHAR(50),
    @siteName VARCHAR(100),
    @address VARCHAR(200),
    @latitude DECIMAL(18, 15),
    @longitude DECIMAL(18, 15),
    @region VARCHAR(50),
    @zone VARCHAR(50),
    @cluster VARCHAR(50),
    @timeZone VARCHAR(50),
    @status BIT
AS
BEGIN
    UPDATE Sites
    SET SiteName = @siteName,
        Address = @address,
        Latitude = @latitude,
        Longitude = @longitude,
        Region = @region,
        Zone = @zone,
        Cluster = @cluster,
        TimeZone = @timeZone,
        Status = @status
    WHERE SiteCode = @siteCode
END