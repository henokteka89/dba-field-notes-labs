-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Rebuilds after the shrink. Watch the file grow back.
-- Then run: helpers/settle.sql, helpers/measure.sql, helpers/page_positions.sql

USE DeleteSpaceLab2;
GO

ALTER INDEX ALL ON dbo.Comments REBUILD;
