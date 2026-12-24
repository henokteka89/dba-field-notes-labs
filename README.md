# DBA Field Notes labs

The scripts behind the articles on [DBA Field Notes](https://henokdbainsights.wordpress.com/). One folder per lab, and the scripts are numbered in the order to run them.

| Folder | Article |
|---|---|
| [01-slow-backup-buffercount](01-slow-backup-buffercount) | [Our backup took twice as long after we moved to a bigger Azure VM](https://henokdbainsights.wordpress.com/2026/12/23/backup-slower-after-azure-vm-resize/) |
| [02-job-owner-to-sa](02-job-owner-to-sa) | [Change SQL Agent job ownership to sa](https://henokdbainsights.wordpress.com/2024/08/29/change-sql-agent-job-ownership-to-sa/) |
| [03-deleted-rows-same-size](03-deleted-rows-same-size) | [I deleted half the rows and the database didn't get smaller](https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/) |
| [04-truncate-is-logged](04-truncate-is-logged) | [TRUNCATE isn't logged, right? I looked inside the log](https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/) |

Run these on a test server, never in production. Labs 01, 03 and 04 use the StackOverflow2010 sample database as the source. File paths are from my own PC, so each README says which scripts to change.
