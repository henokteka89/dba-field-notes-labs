# Slow backup and BUFFERCOUNT

Scripts for [Our backup took twice as long after we moved to a bigger Azure VM](https://henokdbainsights.wordpress.com/2026/12/23/backup-slower-after-azure-vm-resize/).

Tested on SQL Server 2022 with backups to local disk, using the StackOverflow2010 sample database with its data file on one drive. The slow backup in the article was a production backup to Azure blob storage, and this lab doesn't reproduce that. It shows how SQL Server picks the buffer count.

Run 01 to 08 in order. The rest can be run on their own.

| Script | What it does |
|---|---|
| `01_trace_flags_on.sql` | Turns on the trace flags that write the backup settings to the error log. Test server only. Microsoft says to use 3213 with guidance from their support. |
| `02_backup_1_file.sql` | Backup to 1 file, buffer count not set. Change D:\Backup to your own folder first. |
| `03_backup_4_files.sql` | Backup to 4 files, buffer count not set. Change D:\Backup to your own folder first. |
| `04_backup_4_files_buffercount_10.sql` | Backup to 4 files with BUFFERCOUNT = 10. Change D:\Backup to your own folder first. |
| `05_backup_48_files.sql` | Backup to 48 files, buffer count not set. I rebuilt this one for the repo and have not run this version. Change D:\Backup to your own folder first. |
| `06_backup_64_files.sql` | Backup to 64 files, buffer count not set. I rebuilt this one for the repo and have not run this version. Change D:\Backup to your own folder first. |
| `07_read_buffer_count.sql` | Reads the buffer count and transfer size from the error log. |
| `08_trace_flags_off.sql` | Turns the trace flags off. Do not leave them on. |
| `09_backup_history.sql` | Shows time, size, file count and MB per second for past full backups. Read only. Change YourDatabase. |
| `10_backup_waits_now.sql` | Shows what a running backup is waiting on. Run it in a second session during a backup. Read only. |
| `11_backup_to_nul.sql` | Reads the database and throws the backup away, to test read speed without the storage target. Change YourDatabase. COPY_ONLY matters here, because without it this would become the base for your differentials. |
| `12_ola_hallengren_job.sql` | The job step with BufferCount added, for Ola Hallengren's DatabaseBackup. Not run in the lab. Change the database, URL and buffer count. |

## What I got

| Backup | Buffers | Total buffer space |
|---|---|---|
| 1 file | 7 | 21 MB |
| 4 files | 22 | 66 MB |
| 4 files, BUFFERCOUNT = 10 | 10 | 30 MB |
| 48 files | 242 | 726 MB |
| 64 files | 322 | 966 MB |

Every default matches 5 x files + 2 x drives. Delete the `so_*.bak` files when you finish.
