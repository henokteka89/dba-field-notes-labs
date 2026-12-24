-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Session A: keeps a TRUNCATE open for 20 seconds, then rolls back.
-- Start 10b in another session right after it, then helpers/show_blocking.sql in a third.

SET NOCOUNT ON; USE TruncateLab;
SELECT 'A' s,@@SPID spid,SYSDATETIME() started;
BEGIN TRAN; TRUNCATE TABLE dbo.Comments_Truncate; WAITFOR DELAY '00:00:20'; ROLLBACK;
SELECT 'A' s,SYSDATETIME() rolled_back;
