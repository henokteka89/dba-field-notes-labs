-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Deletes every row in one statement WITH (TABLOCK).
-- Then run: helpers/measure.sql

USE DeleteSpaceLab;
GO

DELETE dbo.CommentsHeap2 WITH (TABLOCK);
SELECT @@ROWCOUNT AS rows_deleted;
SELECT index_lock_promotion_attempt_count, index_lock_promotion_count FROM sys.dm_db_index_operational_stats(DB_ID(), OBJECT_ID('dbo.CommentsHeap2'), 0, NULL);
