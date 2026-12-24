-- Lab for the article "Our backup took twice as long after we moved to a bigger Azure VM"
-- https://henokdbainsights.wordpress.com/2026/12/23/backup-slower-after-azure-vm-resize/
-- The job step with BufferCount added, for Ola Hallengren's DatabaseBackup.
-- Not run in the lab. Change the database, URL and buffer count.

EXECUTE dbo.DatabaseBackup
    @Databases       = 'YourDatabase',
    @URL             = 'https://youraccount.blob.core.windows.net/yourcontainer',
    @BackupType      = 'FULL',
    @CopyOnly        = 'Y',       -- needed for a full on a secondary before SQL Server 2025
    @Compress        = 'Y',
    @NumberOfFiles   = 48,
    @MaxTransferSize = 4194304,
    @BlockSize       = 65536,
    @BufferCount     = 100,       -- the only new line
    @LogToTable      = 'Y';
