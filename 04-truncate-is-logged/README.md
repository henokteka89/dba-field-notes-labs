# TRUNCATE is logged

Scripts for [TRUNCATE isn't logged, right? I looked inside the log](https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/).

Tested on SQL Server 2022 Developer (16.0.4335.5) with the StackOverflow2010 sample database as the source (3,875,183 rows in dbo.Comments). StackOverflow2010 is only read.

Use a test server. You need about 30 GB free, because the full DELETE grows the log file to about 9.5 GB and there is a restored copy too. Change the file and backup paths in scripts 01, 03, 05 and 08.

Run the scripts in number order. The order matters: 01, 03, 05 and 08 take log backups that build one chain, and 08 restores all of them. Script 12 switches to SIMPLE, which breaks that chain.

| Script | What it does |
|---|---|
| `01_create_and_load.sql` | Creates TruncateLab in FULL recovery, loads two identical copies of dbo.Comments and a 1,000 row table, and takes a full and a log backup. Change the D:, L: and B: paths first. The B: backup folder must exist. |
| `02_delete_and_rollback_full.sql` | DELETE of all 3.9 million rows in one transaction, then ROLLBACK. The log file grows to about 9.5 GB. |
| `03_read_the_log_small_table.sql` | Reads the log records of a TRUNCATE and of a DELETE on 1,000 rows with fn_dblog. Takes log backup 02. |
| `04_truncate_and_rollback_full.sql` | TRUNCATE of the same 3.9 million rows, then ROLLBACK. Shows the log used, the locks and a checksum before and after. |
| `05_truncate_and_commit_big_table.sql` | Commits a TRUNCATE on the big table and reads the log right after, then at 5, 15 and 60 seconds. Takes log backup 03. Start helpers/watch_background_drop.sql in a second session first. |
| `06_reload_table.sql` | Loads dbo.Comments_Truncate again if it is empty. |
| `07_time_100_truncates.sql` | Times 100 rounds of TRUNCATE plus ROLLBACK, because one is too fast to measure. |
| `08_restore_to_just_before_truncate.sql` | Commits a TRUNCATE, finds it in the log and restores a copy to just before it with STOPBEFOREMARK. Takes log backups 04 and 05. Change the paths first. Needs log backups 01 to 03 from the scripts before it. |
| `09_reload_table.sql` | Loads dbo.Comments_Truncate again before the blocking tests. |
| `10a_session_A_hold_truncate.sql` | Session A: keeps a TRUNCATE open for 20 seconds, then rolls back. Start 10b in another session right after it, then helpers/show_blocking.sql in a third. |
| `10b_session_B_nolock_count.sql` | Session B: a NOLOCK count that has to wait for session A. |
| `11a_session_A_long_nolock_query.sql` | Session A: a long NOLOCK query. Start 11b in another session right after it, then helpers/show_blocking.sql in a third. |
| `11b_session_B_truncate_with_timeout.sql` | Session B: TRUNCATE with a 5 second LOCK_TIMEOUT. It fails with error 1222. |
| `12_switch_to_simple.sql` | Switches TruncateLab to SIMPLE recovery. This breaks the log backup chain, so it comes after the restore test. |
| `13_delete_and_rollback_simple.sql` | Same as script 02, in SIMPLE recovery. |
| `14_truncate_and_rollback_simple.sql` | Same as script 04, in SIMPLE recovery. |
| `15_identity_fk_trigger_permissions.sql` | Identity reset, foreign key, delete trigger and permissions on small tables. Two TRUNCATE errors are expected: 4712 and 1088. |
| `16_find_a_truncate_in_the_log.sql` | Truncates a small table on its own and inside BEGIN TRAN, then finds both in the log. |
| `helpers/watch_background_drop.sql` | Polls for 45 seconds for the background task that frees the pages. Used with script 05. |
| `helpers/show_blocking.sql` | Shows who waits for whom. Used with scripts 10 and 11. Replace the object id with yours. Get it with SELECT OBJECT_ID('dbo.Comments_Truncate') before you start the test. It only lists sqlcmd sessions, so change that filter if you use SSMS. |
| `99_cleanup.sql` | Drops both TRUNCATE lab databases. This cannot be undone. The backup files stay on disk, so delete those yourself. |

The SQL is what ran in the test. Only the file names and the header comments changed. I didn't run the numbered copies again.

## What I got

| Test, 3,875,183 rows, FULL recovery | Log records | Log used | Time |
|---|---|---|---|
| DELETE | 8,275,159 | 2,434,069,828 bytes | 170.5 s, then 79.4 s to roll back |
| TRUNCATE | 25 | 2,640 bytes | under 1 ms |

After the TRUNCATE commits, a background task frees the pages. That wrote another 65,728 log records (5,083,368 bytes) in about a quarter of a second.

Your numbers will differ a little, and the times will differ a lot.
