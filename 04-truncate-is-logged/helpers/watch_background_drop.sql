-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Polls for 45 seconds for the background task that frees the pages. Used with script 05.

SET NOCOUNT ON; USE TruncateLab;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
CREATE TABLE #r (at datetime2(3), session_id int, command nvarchar(60), status nvarchar(60), wait_type nvarchar(120), database_id int);
DECLARE @end datetime2=DATEADD(second,45,SYSDATETIME());
WHILE SYSDATETIME()<@end
BEGIN
  INSERT #r SELECT SYSDATETIME(),session_id,command,status,wait_type,database_id FROM sys.dm_exec_requests WHERE command LIKE '%DEFERRED%' OR (command LIKE '%TASK MANAGER%' AND database_id=DB_ID());
  WAITFOR DELAY '00:00:00.010';
END
SELECT command,status,wait_type,database_id,DB_NAME(database_id) db,COUNT(*) samples,MIN(at) first_seen,MAX(at) last_seen FROM #r GROUP BY command,status,wait_type,database_id;
