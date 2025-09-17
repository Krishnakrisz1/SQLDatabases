 CREATE PROCEDURE [mas].[usp_menu_previlege]

    @s_no INT,
    @full_access BIT
AS
BEGIN
    -- Update the Full Access column
    UPDATE [ems_shared].[mas].[menu_previlege]
    SET full_access = @full_access
    WHERE s_no = @s_no;

    -- Enable/Disable buttons based on the Full Access value
    IF @full_access = 1
    BEGIN
        -- Enable all buttons in the current row
        UPDATE [ems_shared].[mas].[menu_previlege]
        SET [add] = 1,
            [edit] = 1,
            [delete] = 1,
            [view] = 1
        WHERE s_no = @s_no;
    END
    ELSE
    BEGIN
        -- Disable all buttons in the current row
        UPDATE [ems_shared].[mas].[menu_previlege]
        SET [add] = 0,
            [edit] = 0,
            [delete] = 0,
            [view] = 0
        WHERE s_no = @s_no;
    END
END;
