-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Deletes every even Id in batches of 100,000.
-- Then run: helpers/wait_for_ghost_cleanup.sql, helpers/measure.sql, helpers/read_cost.sql

USE DeleteSpaceLab;
GO

SET NOCOUNT ON;
DECLARE @from int = 0, @to int, @deleted bigint = 0;
WHILE 1 = 1
BEGIN
  SELECT @to = MAX(Id) FROM (SELECT TOP (100000) Id FROM dbo.Comments WHERE Id > @from AND Id % 2 = 0 ORDER BY Id) x;
  IF @to IS NULL BREAK;
  DELETE dbo.Comments WHERE Id > @from AND Id <= @to AND Id % 2 = 0;
  SET @deleted += @@ROWCOUNT; SET @from = @to;
END
SELECT @deleted AS rows_deleted;
