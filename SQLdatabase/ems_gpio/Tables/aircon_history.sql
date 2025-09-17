CREATE TABLE [mas].[aircon_history] (
    [s_no]                     INT          IDENTITY (1, 1) NOT NULL,
    [time]                     INT          NULL,
    [temperature]              INT          NULL,
    [aircon_1]                 VARCHAR (20) NULL,
    [aircon_2]                 VARCHAR (20) NULL,
    [aircon_3]                 VARCHAR (20) NULL,
    [aircon_4]                 VARCHAR (20) NULL,
    [aircon_1_cyclic_time]     INT          NULL,
    [aircon_2_cyclic_time]     INT          NULL,
    [aircon_3_cyclic_time]     INT          NULL,
    [aircon_4_cyclic_time]     INT          NULL,
    [aircon_1_running_minutes] INT          NULL,
    [aircon_2_running_minutes] INT          NULL,
    [aircon_3_running_minutes] INT          NULL,
    [aircon_4_running_minutes] INT          NULL,
    [aircon_1_cumulative_time] INT          NULL,
    [aircon_2_cumulative_time] INT          NULL,
    [aircon_3_cumulative_time] INT          NULL,
    [aircon_4_cumulative_time] INT          NULL,
    [received_on]              DATETIME     NULL,
    CONSTRAINT [PK__aircon_h__2F36BC5BF104F381] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

