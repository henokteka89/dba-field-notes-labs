-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Deletes the oldest half of the remaining rows by Id.
-- Then run: helpers/wait_for_ghost_cleanup.sql, helpers/measure.sql

USE DeleteSpaceLab;
GO

SET NOCOUNT ON;
DECLARE @half bigint = (SELECT COUNT_BIG(*)/2 FROM dbo.Comments), @cut int, @from int = 0, @to int, @deleted bigint = 0;
SELECT @cut = MAX(Id) FROM (SELECT TOP (@half) Id FROM dbo.Comments ORDER BY Id) x;
WHILE @from < @cut
BEGIN
  SELECT @to = MAX(Id) FROM (SELECT TOP (100000) Id FROM dbo.Comments WHERE Id > @from AND Id <= @cut ORDER BY Id) x;
  IF @to IS NULL BREAK;
  DELETE dbo.Comments WHERE Id > @from AND Id <= @to;
  SET @deleted += @@ROWCOUNT; SET @from = @to;
END
SELECT @cut AS cutoff_id, @deleted AS rows_deleted;
