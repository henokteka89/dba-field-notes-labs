-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Rebuilds so fragmentation starts at 0 before the shrink.
-- Then run: helpers/settle.sql, helpers/measure.sql

USE DeleteSpaceLab;
GO

ALTER INDEX ALL ON dbo.Comments REBUILD;
