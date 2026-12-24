-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Drops the archive table, which leaves free space at the front of the file.
-- Then run: helpers/settle.sql, helpers/measure.sql, helpers/page_positions.sql

USE DeleteSpaceLab2;
GO

DROP TABLE dbo.CommentsArchive;
