-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Loads the same rows into a second heap.
-- Then run: helpers/measure.sql

USE DeleteSpaceLab;
GO

SELECT TOP (1000000) Id, CreationDate, PostId, Score, [Text], UserId INTO dbo.CommentsHeap2 FROM StackOverflow2010.dbo.Comments ORDER BY Id;
