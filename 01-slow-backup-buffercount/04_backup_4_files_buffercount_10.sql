-- Lab for the article "Our backup took twice as long after we moved to a bigger Azure VM"
-- https://henokdbainsights.wordpress.com/2026/12/23/backup-slower-after-azure-vm-resize/
-- Backup to 4 files with BUFFERCOUNT = 10.
-- Change D:\Backup to your own folder first.

BACKUP DATABASE StackOverflow2010
TO DISK = 'D:\Backup\so_4a.bak',
   DISK = 'D:\Backup\so_4b.bak',
   DISK = 'D:\Backup\so_4c.bak',
   DISK = 'D:\Backup\so_4d.bak'
WITH COPY_ONLY, COMPRESSION, INIT, BUFFERCOUNT = 10;
