-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Session B: TRUNCATE with a 5 second LOCK_TIMEOUT. It fails with error 1222.

SET NOCOUNT ON; USE TruncateLab;
SET LOCK_TIMEOUT 5000;
DECLARE @t datetime2(7)=SYSDATETIME();
SELECT 'B' s,@@SPID spid,@t started;
SELECT @t t INTO #t;
GO
TRUNCATE TABLE dbo.Comments_Truncate;
GO
SELECT 'B' s,DATEDIFF(ms,t,SYSDATETIME()) elapsed_ms,(SELECT COUNT_BIG(*) FROM dbo.Comments_Truncate WITH (NOLOCK)) rows_still_there FROM #t;
