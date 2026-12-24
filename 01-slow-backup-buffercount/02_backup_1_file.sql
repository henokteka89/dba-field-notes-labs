-- Lab for the article "Our backup took twice as long after we moved to a bigger Azure VM"
-- https://henokdbainsights.wordpress.com/2026/12/23/backup-slower-after-azure-vm-resize/
-- Backup to 1 file, buffer count not set.
-- Change D:\Backup to your own folder first.

BACKUP DATABASE StackOverflow2010
TO DISK = 'D:\Backup\so_1.bak'
WITH COPY_ONLY, COMPRESSION, INIT;
