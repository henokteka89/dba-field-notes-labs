-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Run in the same session just after a step, to show duration, log MB written and waits.

GO
SET NOCOUNT ON;
SELECT 'STEP' k, DATEDIFF_BIG(ms, p.t, SYSDATETIME()) elapsed_ms, CAST((v.num_of_bytes_written - p.b)/1048576.0 AS decimal(12,1)) log_mb_written
FROM #pre p CROSS JOIN sys.dm_io_virtual_file_stats(DB_ID(), 2) v;
PRINT '-- waits in this session during the step';
SELECT TOP (10) s.wait_type, s.waiting_tasks_count - ISNULL(w.c,0) waits, s.wait_time_ms - ISNULL(w.ms,0) wait_ms
FROM sys.dm_exec_session_wait_stats s LEFT JOIN #w w ON w.wait_type = s.wait_type
WHERE s.session_id = @@SPID AND s.waiting_tasks_count > ISNULL(w.c,0) ORDER BY 3 DESC;
GO
