-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Creates TruncateLab in FULL recovery, loads two identical copies of dbo.Comments and a 1,000 row table, and takes a full and a log backup.
-- Change the D:, L: and B: paths first. The B: backup folder must exist.

SET NOCOUNT ON; SET XACT_ABORT ON;
IF DB_ID('TruncateLab') IS NOT NULL OR DB_ID('TruncateLab_Restore') IS NOT NULL
BEGIN RAISERROR('Lab database already exists - stopping.',16,1); SET NOEXEC ON; END
GO
CREATE DATABASE TruncateLab
ON PRIMARY (NAME=TruncateLab,     FILENAME='D:\SQLData\TruncateLab.mdf',      SIZE=2048MB, FILEGROWTH=256MB)
LOG ON     (NAME=TruncateLab_log, FILENAME='L:\SQL LOG\TruncateLab_log.ldf', SIZE=2048MB, FILEGROWTH=256MB);
GO
ALTER DATABASE TruncateLab SET RECOVERY FULL;
ALTER DATABASE TruncateLab SET READ_COMMITTED_SNAPSHOT OFF;
ALTER DATABASE TruncateLab SET ALLOW_SNAPSHOT_ISOLATION OFF;
GO
USE TruncateLab;
GO
CREATE TABLE dbo.Comments_Delete
( Id int NOT NULL CONSTRAINT PK_Comments_Delete PRIMARY KEY CLUSTERED,
  CreationDate datetime NOT NULL, PostId int NOT NULL, Score int NULL,
  [Text] nvarchar(700) NOT NULL, UserId int NULL );
CREATE TABLE dbo.Comments_Truncate
( Id int NOT NULL CONSTRAINT PK_Comments_Truncate PRIMARY KEY CLUSTERED,
  CreationDate datetime NOT NULL, PostId int NOT NULL, Score int NULL,
  [Text] nvarchar(700) NOT NULL, UserId int NULL );
CREATE TABLE dbo.Comments_Small
( Id int NOT NULL CONSTRAINT PK_Comments_Small PRIMARY KEY CLUSTERED,
  CreationDate datetime NOT NULL, PostId int NOT NULL, Score int NULL,
  [Text] nvarchar(700) NOT NULL, UserId int NULL );
GO
INSERT dbo.Comments_Delete WITH (TABLOCK) (Id,CreationDate,PostId,Score,[Text],UserId)
SELECT Id,CreationDate,PostId,Score,[Text],UserId FROM StackOverflow2010.dbo.Comments ORDER BY Id;
CHECKPOINT;
GO
INSERT dbo.Comments_Truncate WITH (TABLOCK) (Id,CreationDate,PostId,Score,[Text],UserId)
SELECT Id,CreationDate,PostId,Score,[Text],UserId FROM StackOverflow2010.dbo.Comments ORDER BY Id;
CHECKPOINT;
GO
INSERT dbo.Comments_Small WITH (TABLOCK) (Id,CreationDate,PostId,Score,[Text],UserId)
SELECT TOP (1000) Id,CreationDate,PostId,Score,[Text],UserId FROM StackOverflow2010.dbo.Comments ORDER BY Id;
GO
CREATE NONCLUSTERED INDEX IX_PostId ON dbo.Comments_Delete(PostId);
CREATE NONCLUSTERED INDEX IX_PostId ON dbo.Comments_Truncate(PostId);
CREATE NONCLUSTERED INDEX IX_PostId ON dbo.Comments_Small(PostId);
-- Holds measurements; always written AFTER the measured transaction has ended.
CREATE TABLE dbo.LabResults
( ResultId int IDENTITY PRIMARY KEY, Test varchar(20), Operation varchar(60), RecoveryModel varchar(12),
  RowsBefore bigint, RowsInTran bigint, RowsAfter bigint, LogRecords bigint, LogBytesUsed bigint, LogBytesReserved bigint,
  DurationMs int, RollbackMs int, LogFileBytesWritten bigint, LogSizeMBBefore int, LogSizeMBAfter int,
  LoggedAt datetime2(3) DEFAULT SYSDATETIME() );
GO
BACKUP DATABASE TruncateLab TO DISK='B:\test\truncate-lab\backup\TruncateLab_full.bak' WITH CHECKSUM, STATS=50;
GO
BACKUP LOG TruncateLab TO DISK='B:\test\truncate-lab\backup\TruncateLab_log01.trn' WITH CHECKSUM;
GO
SELECT 'Comments_Delete' tbl, COUNT_BIG(*) row_count FROM dbo.Comments_Delete
UNION ALL SELECT 'Comments_Truncate', COUNT_BIG(*) FROM dbo.Comments_Truncate
UNION ALL SELECT 'Comments_Small', COUNT_BIG(*) FROM dbo.Comments_Small;
EXEC sp_spaceused 'dbo.Comments_Delete'; EXEC sp_spaceused 'dbo.Comments_Truncate'; EXEC sp_spaceused 'dbo.Comments_Small';
SELECT OBJECT_NAME(p.object_id) tbl, i.name idx, au.type_desc, au.total_pages, au.used_pages, au.data_pages, au.total_pages/8.0 extents
FROM sys.partitions p JOIN sys.indexes i ON i.object_id=p.object_id AND i.index_id=p.index_id
JOIN sys.allocation_units au ON au.container_id=p.hobt_id AND au.type IN (1,3)
WHERE p.object_id IN (OBJECT_ID('dbo.Comments_Delete'),OBJECT_ID('dbo.Comments_Truncate'),OBJECT_ID('dbo.Comments_Small'))
ORDER BY tbl,p.index_id;
SELECT name, recovery_model_desc, is_read_committed_snapshot_on rcsi, snapshot_isolation_state_desc, is_accelerated_database_recovery_on adr, target_recovery_time_in_seconds trt, compatibility_level FROM sys.databases WHERE name='TruncateLab';
SELECT name, physical_name, size/128 size_mb, growth/128 growth_mb FROM sys.database_files;
GO
