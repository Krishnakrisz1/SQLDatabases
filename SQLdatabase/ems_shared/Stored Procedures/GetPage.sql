CREATE PROCEDURE GetPage
    @pageNumber INT,
    @pageSize INT,
    @filter VARCHAR(100) = NULL,
    @orderBy VARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @offset INT = (@pageNumber - 1) * @pageSize;

    DECLARE @query NVARCHAR(MAX) = N'
        SELECT *
        FROM MyTable';

    IF (@filter IS NOT NULL) BEGIN
        SET @query += ' WHERE ' + @filter;
    END

    IF (@orderBy IS NOT NULL) BEGIN
        SET @query += ' ORDER BY ' + @orderBy;
    END

    SET @query += ' OFFSET @offset ROWS FETCH NEXT @pageSize ROWS ONLY';

    EXEC sp_executesql @query,
        N'@offset INT, @pageSize INT',
        @offset = @offset,
        @pageSize = @pageSize;
END