-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Polls until the ghost records are gone, for up to 5 minutes.

SET NOCOUNT ON;
DECLARE @s datetime2 = SYSDATETIME(), @g bigint = 1, @m varchar(200);
WHILE 1 = 1
BEGIN
  SELECT @g = SUM(ghost_record_count) FROM sys.dm_db_index_physical_stats(DB_ID(), OBJECT_ID('dbo.Comments'), NULL, NULL, 'DETAILED');
  SET @m = CONCAT('ghost poll: +', DATEDIFF(second, @s, SYSDATETIME()), ' s, ghost_record_count = ', @g); RAISERROR(@m,0,1) WITH NOWAIT;
  IF @g = 0 OR DATEDIFF(second, @s, SYSDATETIME()) >= 300 BREAK;
  WAITFOR DELAY '00:00:05';
END
GO
