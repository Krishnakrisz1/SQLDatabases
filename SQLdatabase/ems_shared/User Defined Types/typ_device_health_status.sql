CREATE TYPE [mas].[typ_device_health_status] AS TABLE (
    [UniqueID]             INT          NULL,
    [Site_Health_Status]   VARCHAR (64) NULL,
    [Site_Down_Minuts_Min] DECIMAL (18) NULL,
    [Site_Down_Minuts_Max] DECIMAL (18) NULL);

