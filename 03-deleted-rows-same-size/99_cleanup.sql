-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Drops both lab databases. This cannot be undone. This script was not part of the test run.

USE master;
GO
DROP DATABASE IF EXISTS DeleteSpaceLab;
DROP DATABASE IF EXISTS DeleteSpaceLab2;
