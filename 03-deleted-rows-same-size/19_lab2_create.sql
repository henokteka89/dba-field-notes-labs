-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Creates DeleteSpaceLab2 for the second shrink test. Change the file paths first.

SET NOCOUNT ON;
IF DB_ID('DeleteSpaceLab2') IS NOT NULL BEGIN RAISERROR('DeleteSpaceLab2 already exists - stopping',16,1); SET NOEXEC ON; END
GO
CREATE DATABASE DeleteSpaceLab2
ON PRIMARY (NAME = DeleteSpaceLab2_data, FILENAME = 'D:\SQLData\DeleteSpaceLab2.mdf', SIZE = 512MB, FILEGROWTH = 256MB)
LOG ON (NAME = DeleteSpaceLab2_log, FILENAME = 'L:\SQL LOG\DeleteSpaceLab2_log.ldf', SIZE = 1GB, FILEGROWTH = 256MB);
ALTER DATABASE DeleteSpaceLab2 SET RECOVERY SIMPLE;
GO
