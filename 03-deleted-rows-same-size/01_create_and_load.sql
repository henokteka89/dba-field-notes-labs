-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Creates DeleteSpaceLab and copies dbo.Comments from StackOverflow2010. Change the file paths first.
-- Then run: helpers/measure.sql, helpers/read_cost.sql

SET NOCOUNT ON;
IF DB_ID('DeleteSpaceLab') IS NOT NULL BEGIN RAISERROR('DeleteSpaceLab already exists - stopping',16,1); SET NOEXEC ON; END
GO
CREATE DATABASE DeleteSpaceLab
ON PRIMARY (NAME = DeleteSpaceLab_data, FILENAME = 'D:\SQLData\DeleteSpaceLab.mdf', SIZE = 512MB, FILEGROWTH = 256MB)
LOG ON (NAME = DeleteSpaceLab_log, FILENAME = 'L:\SQL LOG\DeleteSpaceLab_log.ldf', SIZE = 1GB, FILEGROWTH = 256MB);
ALTER DATABASE DeleteSpaceLab SET RECOVERY SIMPLE;
GO
USE DeleteSpaceLab;
GO
CREATE TABLE dbo.Comments
( Id int NOT NULL CONSTRAINT PK_Comments PRIMARY KEY CLUSTERED,
  CreationDate datetime NOT NULL, PostId int NOT NULL, Score int NULL,
  [Text] nvarchar(700) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, UserId int NULL );
INSERT dbo.Comments WITH (TABLOCK) (Id, CreationDate, PostId, Score, [Text], UserId)
SELECT Id, CreationDate, PostId, Score, [Text], UserId FROM StackOverflow2010.dbo.Comments ORDER BY Id;
CREATE NONCLUSTERED INDEX IX_Comments_PostId ON dbo.Comments (PostId);
SELECT COUNT_BIG(*) AS rows_copied FROM dbo.Comments;
SELECT name, recovery_model_desc, is_read_committed_snapshot_on, is_accelerated_database_recovery_on FROM sys.databases WHERE name = 'DeleteSpaceLab';
GO
