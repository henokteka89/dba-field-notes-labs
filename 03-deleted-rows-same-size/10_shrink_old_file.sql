-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Shrinks the original file, which is almost empty now.
-- Then run: helpers/measure.sql

USE DeleteSpaceLab;
GO

DBCC SHRINKFILE (DeleteSpaceLab_data, 64);
