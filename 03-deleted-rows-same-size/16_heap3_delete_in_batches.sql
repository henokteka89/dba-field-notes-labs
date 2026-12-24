-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Deletes every row, 2,000 at a time.
-- Then run: helpers/measure.sql

USE DeleteSpaceLab;
GO

SET NOCOUNT ON;
DECLARE @rows int = 1, @batch int = 0, @total bigint = 0, @start datetime2 = SYSDATETIME(), @mark datetime2 = SYSDATETIME(), @m varchar(200);
WHILE @rows > 0 AND DATEDIFF(second, @start, SYSDATETIME()) < 1200   -- 20 minute cap
BEGIN
  DELETE TOP (2000) dbo.CommentsHeap3;
  SET @rows = @@ROWCOUNT; SET @total += @rows; SET @batch += 1;
  IF @batch % 50 = 0
  BEGIN
    SET @m = CONCAT('batch ', @batch, ', rows deleted ', @total, ', last 50 batches took ', DATEDIFF(ms, @mark, SYSDATETIME()), ' ms');
    RAISERROR(@m,0,1) WITH NOWAIT; SET @mark = SYSDATETIME();
  END
END
SELECT @total AS rows_deleted, @batch AS batches, DATEDIFF(ms, @start, SYSDATETIME()) AS loop_ms, CASE WHEN @rows > 0 THEN 'CAPPED' ELSE 'finished' END AS outcome;
SELECT row_lock_count, page_lock_count, index_lock_promotion_attempt_count, index_lock_promotion_count FROM sys.dm_db_index_operational_stats(DB_ID(), OBJECT_ID('dbo.CommentsHeap3'), 0, NULL);
