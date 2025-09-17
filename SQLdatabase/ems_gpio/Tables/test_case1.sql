CREATE TABLE [mas].[test_case1] (
    [s_no]        INT          IDENTITY (1, 1) NOT NULL,
    [temperature] INT          NOT NULL,
    [time]        INT          NOT NULL,
    [aircon1]     VARCHAR (10) CONSTRAINT [DF_test_case1_aircon1] DEFAULT ('OFF') NOT NULL,
    [aircon2]     VARCHAR (10) CONSTRAINT [DF_test_case1_aircon2] DEFAULT ('OFF') NOT NULL,
    [aircon3]     VARCHAR (10) CONSTRAINT [DF_test_case1_aircon3] DEFAULT ('OFF') NOT NULL,
    [aircon4]     VARCHAR (10) CONSTRAINT [DF_test_case1_aircon4] DEFAULT ('OFF') NOT NULL,
    [is_deleted]  BIT          CONSTRAINT [DF_test_case1_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK__test_cas__2F36BC5BBDDA5A0F] PRIMARY KEY CLUSTERED ([s_no] ASC)
);

