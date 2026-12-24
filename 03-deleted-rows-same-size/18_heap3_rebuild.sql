-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Rebuilds the heap to release the empty pages. Run script 17 again afterwards.
-- Then run: helpers/settle.sql, helpers/measure.sql

USE DeleteSpaceLab;
GO

ALTER TABLE dbo.CommentsHeap3 REBUILD;
