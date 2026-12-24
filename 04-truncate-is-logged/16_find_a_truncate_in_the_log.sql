-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Truncates a small table on its own and inside BEGIN TRAN, then finds both in the log.

SET NOCOUNT ON; USE TruncateLab;
GO
CREATE TABLE dbo.G_Name(Id int NOT NULL CONSTRAINT PK_G_Name PRIMARY KEY CLUSTERED);
INSERT dbo.G_Name SELECT TOP(100) ROW_NUMBER() OVER(ORDER BY (SELECT 1)) FROM sys.all_objects;
GO
TRUNCATE TABLE dbo.G_Name;
GO
INSERT dbo.G_Name SELECT TOP(100) ROW_NUMBER() OVER(ORDER BY (SELECT 1)) FROM sys.all_objects;
GO
BEGIN TRAN;
TRUNCATE TABLE dbo.G_Name;
COMMIT;
GO
SELECT DB_ID() dbid, OBJECT_ID('dbo.G_Name') objid;
SELECT b.[Current LSN], b.[Transaction Name], b.[Begin Time],
       SUSER_SNAME(b.[Transaction SID]) AS login_name,
       l.[Lock Information]
FROM   sys.fn_dblog(NULL, NULL) AS b
JOIN   sys.fn_dblog(NULL, NULL) AS l
       ON  l.[Transaction ID] = b.[Transaction ID]
       AND l.Operation = 'LOP_LOCK_XACT'
WHERE  b.Operation = 'LOP_BEGIN_XACT'
  AND  l.[Lock Information] LIKE '%SCH_M OBJECT: ' + CAST(DB_ID() AS varchar(10)) + ':' + CAST(OBJECT_ID('dbo.G_Name') AS varchar(20)) + ':%';
GO
PRINT '--- diagnostic: all lock/begin records for transactions touching the object';
SELECT [Current LSN],[Transaction ID],Operation,[Transaction Name],[Lock Information],[Description] FROM sys.fn_dblog(NULL,NULL)
WHERE [Transaction ID] IN (SELECT [Transaction ID] FROM sys.fn_dblog(NULL,NULL) WHERE [Lock Information] LIKE '%'+CAST(OBJECT_ID('dbo.G_Name') AS varchar(20))+'%' OR [Description] LIKE '%'+CAST(OBJECT_ID('dbo.G_Name') AS varchar(20))+'%')
AND Operation IN ('LOP_BEGIN_XACT','LOP_LOCK_XACT','LOP_COMMIT_XACT') ORDER BY [Current LSN];
GO
