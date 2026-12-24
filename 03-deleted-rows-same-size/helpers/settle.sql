-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Run after a rebuild and before measuring.

-- large index rebuilds free the old pages in the background (deferred drop), so let that finish before measuring
CHECKPOINT;
WAITFOR DELAY '00:00:10';
GO
