-- Lab for the article "Our backup took twice as long after we moved to a bigger Azure VM"
-- https://henokdbainsights.wordpress.com/2026/12/23/backup-slower-after-azure-vm-resize/
-- Turns on the trace flags that write the backup settings to the error log.
-- Test server only. Microsoft says to use 3213 with guidance from their support.

DBCC TRACEON (3605, 3213, -1);
