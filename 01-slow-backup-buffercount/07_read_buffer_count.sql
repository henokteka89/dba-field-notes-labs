-- Lab for the article "Our backup took twice as long after we moved to a bigger Azure VM"
-- https://henokdbainsights.wordpress.com/2026/12/23/backup-slower-after-azure-vm-resize/
-- Reads the buffer count and transfer size from the error log.

EXEC sys.xp_readerrorlog 0, 1, N'BufferCount:';
EXEC sys.xp_readerrorlog 0, 1, N'MaxTransferSize';
