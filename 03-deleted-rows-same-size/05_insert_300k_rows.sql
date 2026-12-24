-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Inserts 300,000 rows to see if the free space is reused.
-- Then run: helpers/measure.sql

USE DeleteSpaceLab;
GO

SET NOCOUNT ON;
INSERT dbo.Comments (Id, CreationDate, PostId, Score, [Text], UserId)
SELECT TOP (300000) s.Id, s.CreationDate, s.PostId, s.Score, s.[Text], s.UserId
FROM StackOverflow2010.dbo.Comments s
WHERE NOT EXISTS (SELECT 1 FROM dbo.Comments c WHERE c.Id = s.Id)
ORDER BY s.Id;
SELECT @@ROWCOUNT AS rows_inserted;
