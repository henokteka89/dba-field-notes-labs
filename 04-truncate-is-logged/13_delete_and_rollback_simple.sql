-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Same as script 02, in SIMPLE recovery.

SET NOCOUNT ON; USE TruncateLab;
GO
-- DELETE every row in one transaction, measure, ROLLBACK (SIMPLE)
DECLARE @t0 datetime2(7),@t1 datetime2(7),@t2 datetime2(7),@before bigint,@intran bigint,@after bigint,
        @rec bigint,@used bigint,@resv bigint,@w0 bigint,@w1 bigint,@s0 int,@s1 int,@del bigint;
SELECT @before=COUNT_BIG(*) FROM dbo.Comments_Delete;
SELECT @w0=num_of_bytes_written,@s0=size_on_disk_bytes/1048576 FROM sys.dm_io_virtual_file_stats(DB_ID(),2);
BEGIN TRAN;
  SET @t0=SYSDATETIME();
  DELETE FROM dbo.Comments_Delete;
  SET @del=ROWCOUNT_BIG(); SET @t1=SYSDATETIME();
  SELECT @rec=dt.database_transaction_log_record_count, @used=dt.database_transaction_log_bytes_used, @resv=dt.database_transaction_log_bytes_reserved
  FROM sys.dm_tran_database_transactions dt JOIN sys.dm_tran_current_transaction ct ON ct.transaction_id=dt.transaction_id
  WHERE dt.database_id=DB_ID();
  SELECT @intran=COUNT_BIG(*) FROM dbo.Comments_Delete;
  SET @t2=SYSDATETIME();
ROLLBACK;
DECLARE @t3 datetime2(7)=SYSDATETIME();
SELECT @w1=num_of_bytes_written,@s1=size_on_disk_bytes/1048576 FROM sys.dm_io_virtual_file_stats(DB_ID(),2);
SELECT @after=COUNT_BIG(*) FROM dbo.Comments_Delete;
INSERT dbo.LabResults(Test,Operation,RecoveryModel,RowsBefore,RowsInTran,RowsAfter,LogRecords,LogBytesUsed,LogBytesReserved,DurationMs,RollbackMs,LogFileBytesWritten,LogSizeMBBefore,LogSizeMBAfter)
VALUES('T1_SIMPLE','DELETE + ROLLBACK','SIMPLE',@before,@intran,@after,@rec,@used,@resv,DATEDIFF(ms,@t0,@t1),DATEDIFF(ms,@t2,@t3),@w1-@w0,@s0,@s1);
SELECT @del rows_deleted; SELECT * FROM dbo.LabResults WHERE Test='T1_SIMPLE';
GO
