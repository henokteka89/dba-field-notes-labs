-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Loads dbo.Comments_Truncate again before the blocking tests.

SET NOCOUNT ON; USE TruncateLab;
IF NOT EXISTS (SELECT 1 FROM dbo.Comments_Truncate)
INSERT dbo.Comments_Truncate WITH (TABLOCK) (Id,CreationDate,PostId,Score,[Text],UserId)
SELECT Id,CreationDate,PostId,Score,[Text],UserId FROM StackOverflow2010.dbo.Comments ORDER BY Id;
SELECT COUNT_BIG(*) rows_loaded FROM dbo.Comments_Truncate;
