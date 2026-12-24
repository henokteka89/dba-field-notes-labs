-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- TRUNCATE of the same 3.9 million rows, then ROLLBACK. Shows the log used, the locks and a checksum before and after.

SET NOCOUNT ON; USE TruncateLab;
GO
-- TRUNCATE in a transaction, measure, ROLLBACK (FULL)
DECLARE @t0 datetime2(7),@t1 datetime2(7),@t2 datetime2(7),@before bigint,@intran bigint,@after bigint,
        @rec bigint,@used bigint,@resv bigint,@w0 bigint,@w1 bigint,@s0 int,@s1 int,@c0 int,@c1 int;
SELECT @before=COUNT_BIG(*),@c0=CHECKSUM_AGG(BINARY_CHECKSUM(*)) FROM dbo.Comments_Truncate;
SELECT @w0=num_of_bytes_written,@s0=size_on_disk_bytes/1048576 FROM sys.dm_io_virtual_file_stats(DB_ID(),2);
BEGIN TRAN;
  SET @t0=SYSDATETIME();
  TRUNCATE TABLE dbo.Comments_Truncate;
  SET @t1=SYSDATETIME();
  SELECT @rec=dt.database_transaction_log_record_count, @used=dt.database_transaction_log_bytes_used, @resv=dt.database_transaction_log_bytes_reserved
  FROM sys.dm_tran_database_transactions dt JOIN sys.dm_tran_current_transaction ct ON ct.transaction_id=dt.transaction_id
  WHERE dt.database_id=DB_ID();
  SELECT @intran=COUNT_BIG(*) FROM dbo.Comments_Truncate;
  SELECT @intran AS rows_inside_transaction;
  SELECT resource_type, request_mode, COUNT(*) lock_count, MAX(CASE WHEN resource_type='OBJECT' THEN OBJECT_NAME(resource_associated_entity_id) END) object_name
  FROM sys.dm_tran_locks WHERE request_session_id=@@SPID AND resource_database_id=DB_ID()
  GROUP BY resource_type, request_mode ORDER BY resource_type, request_mode;
  SET @t2=SYSDATETIME();
ROLLBACK;
DECLARE @t3 datetime2(7)=SYSDATETIME();
SELECT @w1=num_of_bytes_written,@s1=size_on_disk_bytes/1048576 FROM sys.dm_io_virtual_file_stats(DB_ID(),2);
SELECT @after=COUNT_BIG(*),@c1=CHECKSUM_AGG(BINARY_CHECKSUM(*)) FROM dbo.Comments_Truncate;
INSERT dbo.LabResults(Test,Operation,RecoveryModel,RowsBefore,RowsInTran,RowsAfter,LogRecords,LogBytesUsed,LogBytesReserved,DurationMs,RollbackMs,LogFileBytesWritten,LogSizeMBBefore,LogSizeMBAfter)
VALUES('T2_FULL','TRUNCATE + ROLLBACK','FULL',@before,@intran,@after,@rec,@used,@resv,DATEDIFF(ms,@t0,@t1),DATEDIFF(ms,@t2,@t3),@w1-@w0,@s0,@s1);
SELECT DATEDIFF(mcs,@t0,@t1) truncate_us, DATEDIFF(mcs,@t2,@t3) rollback_us;
SELECT @c0 checksum_before,@c1 checksum_after,CASE WHEN @c0=@c1 THEN 'SAME' ELSE 'DIFFERENT' END compare;
SELECT * FROM dbo.LabResults WHERE Test='T2_FULL';
GO
