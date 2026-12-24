-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Commits a TRUNCATE on the big table and reads the log right after, then at 5, 15 and 60 seconds. Takes log backup 03.
-- Start helpers/watch_background_drop.sql in a second session first.

SET NOCOUNT ON; USE TruncateLab;
GO
BACKUP LOG TruncateLab TO DISK='B:\test\truncate-lab\backup\TruncateLab_log03.trn' WITH CHECKSUM;
CHECKPOINT;
WAITFOR DELAY '00:00:15';
GO
CREATE TABLE #log (phase varchar(12), lsn nvarchar(46), xid nvarchar(28), xname nvarchar(66), spid int, op nvarchar(62), ctx nvarchar(62), au nvarchar(774), len int, bt nvarchar(48), et nvarchar(48));
DECLARE @start nvarchar(46), @tc datetime2(7), @t0 datetime2(7), @rec bigint,@used bigint,@resv bigint,@w0 bigint,@w1 bigint;
SELECT @start=MAX([Current LSN]) FROM sys.fn_dblog(NULL,NULL);
SELECT @w0=num_of_bytes_written FROM sys.dm_io_virtual_file_stats(DB_ID(),2);
SELECT @start start_lsn, COUNT(*) active_log_records_before FROM sys.fn_dblog(NULL,NULL);
SET @t0=SYSDATETIME();
BEGIN TRAN TruncBig;
TRUNCATE TABLE dbo.Comments_Truncate;
SELECT @rec=dt.database_transaction_log_record_count,@used=dt.database_transaction_log_bytes_used,@resv=dt.database_transaction_log_bytes_reserved
FROM sys.dm_tran_database_transactions dt JOIN sys.dm_tran_current_transaction ct ON ct.transaction_id=dt.transaction_id WHERE dt.database_id=DB_ID();
COMMIT;
SET @tc=SYSDATETIME();
-- immediately after commit
SELECT * INTO #dropped0 FROM sys.allocation_units WHERE type=0;
DECLARE @a0 datetime2(7)=SYSDATETIME();
SELECT session_id,command,status,wait_type,database_id INTO #req FROM sys.dm_exec_requests WHERE command LIKE '%DEFERRED%' OR command LIKE '%TASK MANAGER%' OR command LIKE '%GHOST%';
INSERT #log SELECT 'immediate',[Current LSN],[Transaction ID],[Transaction Name],SPID,Operation,Context,AllocUnitName,[Log Record Length],[Begin Time],[End Time] FROM sys.fn_dblog(NULL,NULL) WHERE [Current LSN]>@start;
DECLARE @p0 datetime2(7)=SYSDATETIME();
WAITFOR DELAY '00:00:05';
SELECT * INTO #dropped5 FROM sys.allocation_units WHERE type=0;
INSERT #log SELECT '5s',[Current LSN],[Transaction ID],[Transaction Name],SPID,Operation,Context,AllocUnitName,[Log Record Length],[Begin Time],[End Time] FROM sys.fn_dblog(NULL,NULL) WHERE [Current LSN]>@start;
DECLARE @p5 datetime2(7)=SYSDATETIME();
WAITFOR DELAY '00:00:10';
INSERT #log SELECT '15s',[Current LSN],[Transaction ID],[Transaction Name],SPID,Operation,Context,AllocUnitName,[Log Record Length],[Begin Time],[End Time] FROM sys.fn_dblog(NULL,NULL) WHERE [Current LSN]>@start;
DECLARE @p15 datetime2(7)=SYSDATETIME();
WAITFOR DELAY '00:00:45';
INSERT #log SELECT '60s',[Current LSN],[Transaction ID],[Transaction Name],SPID,Operation,Context,AllocUnitName,[Log Record Length],[Begin Time],[End Time] FROM sys.fn_dblog(NULL,NULL) WHERE [Current LSN]>@start;
DECLARE @p60 datetime2(7)=SYSDATETIME();
SELECT @w1=num_of_bytes_written FROM sys.dm_io_virtual_file_stats(DB_ID(),2);
SELECT @rec tran_log_records,@used tran_bytes_used,@resv tran_bytes_reserved,DATEDIFF(mcs,@t0,@tc) truncate_plus_commit_us,@w1-@w0 log_file_bytes_written_60s,@tc commit_time;
SELECT DATEDIFF(ms,@tc,@a0) dropped_read_ms, DATEDIFF(ms,@tc,@p0) immediate_done_ms, DATEDIFF(ms,@tc,@p5) p5_done_ms, DATEDIFF(ms,@tc,@p15) p15_done_ms, DATEDIFF(ms,@tc,@p60) p60_done_ms;
PRINT '--- DROPPED allocation units right after commit'; SELECT allocation_unit_id,type_desc,container_id,total_pages,used_pages,data_pages FROM #dropped0;
PRINT '--- DROPPED allocation units after 5 s'; SELECT allocation_unit_id,type_desc,total_pages FROM #dropped5;
PRINT '--- system requests right after commit'; SELECT * FROM #req;
PRINT '--- totals per phase'; SELECT phase,COUNT(*) records,SUM(CAST(len AS bigint)) bytes,COUNT(DISTINCT xid) transactions FROM #log GROUP BY phase ORDER BY MIN(CASE phase WHEN 'immediate' THEN 0 WHEN '5s' THEN 5 WHEN '15s' THEN 15 ELSE 60 END);
PRINT '--- per transaction name and phase';
;WITH n AS (SELECT phase,xid,MAX(xname) xname,COUNT(*) records,SUM(CAST(len AS bigint)) bytes FROM #log GROUP BY phase,xid)
SELECT phase,xname,COUNT(*) transactions,SUM(records) records,SUM(bytes) bytes,MIN(records) min_rec,MAX(records) max_rec FROM n GROUP BY phase,xname ORDER BY MIN(CASE phase WHEN 'immediate' THEN 0 WHEN '5s' THEN 5 WHEN '15s' THEN 15 ELSE 60 END),records DESC;
PRINT '--- 60 s: transaction name, operation, context';
;WITH n AS (SELECT xid,MAX(xname) xname FROM #log WHERE phase='60s' GROUP BY xid)
SELECT n.xname,l.op,l.ctx,l.au,COUNT(*) records,SUM(CAST(l.len AS bigint)) bytes FROM #log l JOIN n ON n.xid=l.xid WHERE phase='60s' GROUP BY n.xname,l.op,l.ctx,l.au ORDER BY n.xname,records DESC;
PRINT '--- 60 s: every transaction (first 40)';
SELECT TOP(40) xid,MAX(xname) xname,MAX(spid) spid,MIN(lsn) first_lsn,MAX(lsn) last_lsn,MAX(bt) begin_time,MAX(et) end_time,COUNT(*) records,SUM(CAST(len AS bigint)) bytes FROM #log WHERE phase='60s' GROUP BY xid ORDER BY MIN(lsn);
PRINT '--- 60 s: TruncBig records in order';
SELECT lsn,op,ctx,au,len FROM #log WHERE phase='60s' AND xid=(SELECT MAX(xid) FROM #log WHERE phase='60s' AND xname='TruncBig') ORDER BY lsn;
EXEC sp_spaceused 'dbo.Comments_Truncate';
GO
