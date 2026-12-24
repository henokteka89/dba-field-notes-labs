-- Lab for the article "Our backup took twice as long after we moved to a bigger Azure VM"
-- https://henokdbainsights.wordpress.com/2026/12/23/backup-slower-after-azure-vm-resize/
-- Reads the database and throws the backup away, to test read speed without the storage target.
-- Change YourDatabase. COPY_ONLY matters here, because without it this would become the base for your differentials.

BACKUP DATABASE [YourDatabase]
TO DISK = 'NUL'
WITH COPY_ONLY, COMPRESSION, STATS = 5;
