CREATE TYPE [trans].[tv_instant_alert] AS TABLE (
    [gateway_serial_no] VARCHAR (10) NULL,
    [device_id]         INT          NULL,
    [device_name]       VARCHAR (10) NULL,
    [param_id]          INT          NULL,
    [param_name]        VARCHAR (10) NULL,
    [alert_position]    INT          NULL,
    [prev_val]          INT          NULL,
    [curr_val]          INT          NULL,
    [def_val]           INT          NULL,
    [alert_status]      INT          NULL);

