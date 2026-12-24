-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Logical reads for a full count through the clustered index.

SET STATISTICS IO ON;
SELECT COUNT_BIG(*) AS row_count FROM dbo.Comments WITH (INDEX(1));
SET STATISTICS IO OFF;
GO
