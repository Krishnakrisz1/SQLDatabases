CREATE TYPE [exi_trans].[tvp_exi_sys_traps_info] AS TABLE (
    [SiteCode]      VARCHAR (30)  NULL,
    [AlarmId]       VARCHAR (10)  NULL,
    [AlarmDesc]     VARCHAR (150) NULL,
    [AlarmStatus]   VARCHAR (10)  NULL,
    [AlarmSeverity] VARCHAR (10)  NULL,
    [AlarmDatetime] VARCHAR (30)  NULL);

