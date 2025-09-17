CREATE TYPE [mas].[typ_menu_access_privilege] AS TABLE (
    [UniqueID]       INT NULL,
    [Header_Menu_ID] INT NULL,
    [Child_Menu_ID]  INT NULL,
    [Is_Add]         BIT NULL,
    [Is_Edit]        BIT NULL,
    [Is_Delete]      BIT NULL,
    [Is_View]        BIT NULL,
    [Is_Fileupload]  BIT NULL,
    [Is_Fullaccess]  BIT NULL,
    [Is_LandingPage] BIT NULL);

