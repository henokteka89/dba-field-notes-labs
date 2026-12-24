-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Run in the same session just before a step, to record time and log writes.

SET NOCOUNT ON;
SELECT SYSDATETIME() t, num_of_bytes_written b INTO #pre FROM sys.dm_io_virtual_file_stats(DB_ID(), 2);
SELECT wait_type, waiting_tasks_count c, wait_time_ms ms INTO #w FROM sys.dm_exec_session_wait_stats WHERE session_id = @@SPID;
GO
