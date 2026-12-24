-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Reads the log records of a TRUNCATE and of a DELETE on 1,000 rows with fn_dblog. Takes log backup 02.

SET NOCOUNT ON; USE TruncateLab;
GO
BACKUP LOG TruncateLab TO DISK='B:\test\truncate-lab\backup\TruncateLab_log02.trn' WITH CHECKSUM;
CHECKPOINT;
GO
PRINT '=== TRUNCATE of 1,000 rows ===';
BEGIN TRAN TruncSmall;
TRUNCATE TABLE dbo.Comments_Small;
SELECT dt.database_transaction_log_record_count recs, dt.database_transaction_log_bytes_used used, dt.database_transaction_log_bytes_reserved reserved
FROM sys.dm_tran_database_transactions dt JOIN sys.dm_tran_current_transaction ct ON ct.transaction_id=dt.transaction_id WHERE dt.database_id=DB_ID();
SELECT * INTO #trunc FROM sys.fn_dblog(NULL,NULL)
WHERE [Transaction ID]=(SELECT MAX([Transaction ID]) FROM sys.fn_dblog(NULL,NULL) WHERE [Transaction Name]='TruncSmall');
SELECT Operation, Context, AllocUnitName, COUNT(*) records, SUM([Log Record Length]) bytes
FROM #trunc GROUP BY Operation, Context, AllocUnitName ORDER BY records DESC, Operation;
SELECT COUNT(*) total_records, SUM([Log Record Length]) total_bytes FROM #trunc;
SELECT TOP (40) [Current LSN], Operation, Context, AllocUnitName, [Page ID], [Lock Information], [Description] FROM #trunc ORDER BY [Current LSN];
COMMIT;
GO
PRINT '=== reload, then DELETE of the same 1,000 rows ===';
INSERT dbo.Comments_Small WITH (TABLOCK) (Id,CreationDate,PostId,Score,[Text],UserId)
SELECT TOP (1000) Id,CreationDate,PostId,Score,[Text],UserId FROM StackOverflow2010.dbo.Comments ORDER BY Id;
GO
BEGIN TRAN DelSmall;
DELETE FROM dbo.Comments_Small;
SELECT dt.database_transaction_log_record_count recs, dt.database_transaction_log_bytes_used used, dt.database_transaction_log_bytes_reserved reserved
FROM sys.dm_tran_database_transactions dt JOIN sys.dm_tran_current_transaction ct ON ct.transaction_id=dt.transaction_id WHERE dt.database_id=DB_ID();
SELECT * INTO #del FROM sys.fn_dblog(NULL,NULL)
WHERE [Transaction ID]=(SELECT MAX([Transaction ID]) FROM sys.fn_dblog(NULL,NULL) WHERE [Transaction Name]='DelSmall');
SELECT Operation, Context, AllocUnitName, COUNT(*) records, SUM([Log Record Length]) bytes
FROM #del GROUP BY Operation, Context, AllocUnitName ORDER BY records DESC, Operation;
SELECT COUNT(*) total_records, SUM([Log Record Length]) total_bytes FROM #del;
COMMIT;
GO
