-- Lab for the article "Our backup took twice as long after we moved to a bigger Azure VM"
-- https://henokdbainsights.wordpress.com/2026/12/23/backup-slower-after-azure-vm-resize/
-- Backup to 64 files, buffer count not set.
-- I rebuilt this one for the repo and have not run this version. Change D:\Backup to your own folder first.

DECLARE @files int = 64, @disks nvarchar(max), @sql nvarchar(max);

SELECT @disks = STRING_AGG(CAST(N'DISK = ''D:\Backup\so_64_' + CAST(n AS nvarchar(3)) + N'.bak''' AS nvarchar(max)), N', ')
FROM   (SELECT TOP (@files) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
        FROM   sys.all_objects) AS x;

SET @sql = N'BACKUP DATABASE StackOverflow2010 TO ' + @disks + N' WITH COPY_ONLY, COMPRESSION, INIT;';
EXEC sys.sp_executesql @sql;
