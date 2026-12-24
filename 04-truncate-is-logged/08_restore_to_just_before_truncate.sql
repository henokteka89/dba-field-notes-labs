-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Commits a TRUNCATE, finds it in the log and restores a copy to just before it with STOPBEFOREMARK. Takes log backups 04 and 05.
-- Change the paths first. Needs log backups 01 to 03 from the scripts before it.

SET NOCOUNT ON; USE TruncateLab;
GO
BACKUP LOG TruncateLab TO DISK='B:\test\truncate-lab\backup\TruncateLab_log04.trn' WITH CHECKSUM;
GO
INSERT dbo.Comments_Truncate(Id,CreationDate,PostId,Score,[Text],UserId) VALUES (2147483647,'2026-12-23',1,0,N'MARKER ROW - inserted just before the truncate',NULL);
SELECT COUNT_BIG(*) rows_before_truncate, MAX(Id) max_id FROM dbo.Comments_Truncate;
WAITFOR DELAY '00:00:05';
SELECT SYSUTCDATETIME() safe_time_utc, SYSDATETIME() safe_time_local, SYSDATETIMEOFFSET() with_offset;
WAITFOR DELAY '00:00:05';
GO
BEGIN TRAN TruncPITR;
TRUNCATE TABLE dbo.Comments_Truncate;
COMMIT;
SELECT SYSDATETIME() truncate_committed_local;
SELECT COUNT_BIG(*) rows_after_truncate FROM dbo.Comments_Truncate;
WAITFOR DELAY '00:00:03';
GO
DECLARE @lsn nvarchar(46),@sql nvarchar(max);
PRINT '--- fn_dblog, before the log backup';
SELECT [Current LSN],Operation,[Transaction ID],[Transaction Name],[Begin Time],SUSER_SNAME([Transaction SID]) login_name FROM sys.fn_dblog(NULL,NULL) WHERE Operation='LOP_BEGIN_XACT' AND [Transaction Name]='TruncPITR';
SELECT @lsn=[Current LSN] FROM sys.fn_dblog(NULL,NULL) WHERE Operation='LOP_BEGIN_XACT' AND [Transaction Name]='TruncPITR';
BACKUP LOG TruncateLab TO DISK='B:\test\truncate-lab\backup\TruncateLab_log05.trn' WITH CHECKSUM;
PRINT '--- fn_dump_dblog, from the log backup file';
SET @sql=N'SELECT [Current LSN],Operation,[Transaction ID],[Transaction Name],[Begin Time] FROM sys.fn_dump_dblog(NULL,NULL,N''DISK'',1,N''B:\test\truncate-lab\backup\TruncateLab_log05.trn'''+REPLICATE(N',DEFAULT',63)+N') WHERE Operation=''LOP_BEGIN_XACT'' AND [Transaction Name]=''TruncPITR'';';
EXEC(@sql);
SELECT 'lsn:0x'+@lsn stop_mark;
CREATE TABLE ##mark(m nvarchar(60)); INSERT ##mark VALUES('lsn:0x'+@lsn);
GO
PRINT '--- backups in the chain';
SELECT bs.type,bmf.physical_device_name,CAST(bs.backup_size/1048576. AS decimal(12,2)) backup_mb,CAST(bs.compressed_backup_size/1048576. AS decimal(12,2)) compressed_mb,bs.first_lsn,bs.last_lsn,bs.backup_start_date,bs.backup_finish_date
FROM msdb.dbo.backupset bs JOIN msdb.dbo.backupmediafamily bmf ON bmf.media_set_id=bs.media_set_id WHERE bs.database_name='TruncateLab' ORDER BY bs.backup_set_id;
GO
USE master;
GO
SELECT SYSDATETIME() restore_start;
RESTORE DATABASE TruncateLab_Restore FROM DISK='B:\test\truncate-lab\backup\TruncateLab_full.bak'
WITH MOVE 'TruncateLab' TO 'D:\SQLData\TruncateLab_Restore.mdf', MOVE 'TruncateLab_log' TO 'L:\SQL LOG\TruncateLab_Restore_log.ldf', NORECOVERY, CHECKSUM;
RESTORE LOG TruncateLab_Restore FROM DISK='B:\test\truncate-lab\backup\TruncateLab_log01.trn' WITH NORECOVERY;
RESTORE LOG TruncateLab_Restore FROM DISK='B:\test\truncate-lab\backup\TruncateLab_log02.trn' WITH NORECOVERY;
RESTORE LOG TruncateLab_Restore FROM DISK='B:\test\truncate-lab\backup\TruncateLab_log03.trn' WITH NORECOVERY;
RESTORE LOG TruncateLab_Restore FROM DISK='B:\test\truncate-lab\backup\TruncateLab_log04.trn' WITH NORECOVERY;
DECLARE @m nvarchar(60)=(SELECT m FROM ##mark), @s nvarchar(max);
SET @s=N'RESTORE LOG TruncateLab_Restore FROM DISK=''B:\test\truncate-lab\backup\TruncateLab_log05.trn'' WITH STOPBEFOREMARK='''+@m+N''', RECOVERY;';
PRINT @s; EXEC(@s);
SELECT SYSDATETIME() restore_end;
GO
SELECT name,state_desc FROM sys.databases WHERE name LIKE 'TruncateLab%';
SELECT 'TruncateLab' db,COUNT_BIG(*) row_count FROM TruncateLab.dbo.Comments_Truncate UNION ALL SELECT 'TruncateLab_Restore',COUNT_BIG(*) FROM TruncateLab_Restore.dbo.Comments_Truncate;
SELECT Id,CreationDate,PostId,[Text] FROM TruncateLab_Restore.dbo.Comments_Truncate WHERE Id=2147483647;
SELECT CHECKSUM_AGG(BINARY_CHECKSUM(*)) checksum_without_marker FROM TruncateLab_Restore.dbo.Comments_Truncate WHERE Id<2147483647;
GO
