-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Session A: a long NOLOCK query.
-- Start 11b in another session right after it, then helpers/show_blocking.sql in a third.

SET NOCOUNT ON; USE TruncateLab;
DECLARE @t datetime2(7)=SYSDATETIME(),@x bigint;
SELECT 'A' s,@@SPID spid,@t started;
SELECT @x=SUM(CAST(CAST(SUBSTRING(HASHBYTES('SHA2_512',c.[Text]+CAST(v.n AS nvarchar(5))),1,3) AS int) AS bigint))
FROM dbo.Comments_Truncate c WITH (NOLOCK) CROSS JOIN (VALUES(1),(2),(3),(4),(5),(6)) v(n);
SELECT 'A' s,DATEDIFF(ms,@t,SYSDATETIME()) elapsed_ms,SYSDATETIME() finished;
