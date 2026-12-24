-- Lab for the article "Our backup took twice as long after we moved to a bigger Azure VM"
-- https://henokdbainsights.wordpress.com/2026/12/23/backup-slower-after-azure-vm-resize/
-- Shows time, size, file count and MB per second for past full backups. Read only.
-- Change YourDatabase.

SELECT TOP (60)
       b.backup_start_date,
       DATEDIFF(MINUTE, b.backup_start_date, b.backup_finish_date) AS minutes,
       (SELECT COUNT(*)
        FROM   msdb.dbo.backupmediafamily AS f
        WHERE  f.media_set_id = b.media_set_id) AS files,
       CAST(b.backup_size / 1073741824.0 AS DECIMAL(10,1)) AS size_gb,
       CAST(b.compressed_backup_size / 1073741824.0 AS DECIMAL(10,1)) AS compressed_gb,
       CAST(b.backup_size / 1048576.0
            / NULLIF(DATEDIFF(SECOND, b.backup_start_date, b.backup_finish_date), 0)
            AS DECIMAL(10,1)) AS mb_per_sec
FROM   msdb.dbo.backupset AS b
WHERE  b.database_name = 'YourDatabase'
  AND  b.type = 'D'
ORDER BY b.backup_start_date DESC;
