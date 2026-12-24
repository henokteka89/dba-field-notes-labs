-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Counts the empty heap and shows the reads.

USE DeleteSpaceLab;
GO

SET STATISTICS IO ON;
SELECT COUNT_BIG(*) AS row_count FROM dbo.CommentsHeap3;
SET STATISTICS IO OFF;
GO
