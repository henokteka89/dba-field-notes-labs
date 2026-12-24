-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Times 100 rounds of TRUNCATE plus ROLLBACK, because one is too fast to measure.

-- Extra: one TRUNCATE is below the clock's resolution, so time 100 of TRUNCATE + ROLLBACK (run on the reloaded full table)
SET NOCOUNT ON; USE TruncateLab;
SELECT COUNT_BIG(*) rows_before FROM dbo.Comments_Truncate;
DECLARE @i int=0,@t datetime2(7)=SYSDATETIME();
WHILE @i<100 BEGIN BEGIN TRAN; TRUNCATE TABLE dbo.Comments_Truncate; ROLLBACK; SET @i+=1; END
SELECT DATEDIFF(mcs,@t,SYSDATETIME())/100.0 avg_us_per_truncate_plus_rollback;
SELECT COUNT_BIG(*) rows_after FROM dbo.Comments_Truncate;
