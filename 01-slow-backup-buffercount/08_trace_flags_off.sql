-- Lab for the article "Our backup took twice as long after we moved to a bigger Azure VM"
-- https://henokdbainsights.wordpress.com/2026/12/23/backup-slower-after-azure-vm-resize/
-- Turns the trace flags off. Do not leave them on.

DBCC TRACEOFF (3605, 3213, -1);
