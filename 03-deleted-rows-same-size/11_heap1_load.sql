-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Loads 1,000,000 rows into a heap.
-- Then run: helpers/measure.sql

USE DeleteSpaceLab;
GO

SELECT TOP (1000000) Id, CreationDate, PostId, Score, [Text], UserId INTO dbo.CommentsHeap FROM StackOverflow2010.dbo.Comments ORDER BY Id;
