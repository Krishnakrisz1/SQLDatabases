CREATE TABLE [exi_mas].[grid_phase_type] (
    [s_no]          INT          IDENTITY (1, 1) NOT NULL,
    [phase_type_id] INT          NOT NULL,
    [phase_type]    VARCHAR (30) NULL,
    [is_deleted]    BIT          CONSTRAINT [DF_grid_phase_type_is_deleted] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_grid_phase_type] PRIMARY KEY CLUSTERED ([phase_type_id] ASC)
);

