-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Session B: a NOLOCK count that has to wait for session A.

SET NOCOUNT ON; USE TruncateLab;
SELECT 'B' s,@@SPID spid,SYSDATETIME() started; SELECT SYSDATETIME() t INTO #t;
GO
SELECT COUNT_BIG(*) row_count FROM dbo.Comments_Truncate WITH (NOLOCK);
GO
SELECT 'B' s,DATEDIFF(ms,t,SYSDATETIME()) elapsed_ms,SYSDATETIME() finished FROM #t;
