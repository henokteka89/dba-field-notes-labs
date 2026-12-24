# Deleted rows, same size database

Scripts for [I deleted half the rows and the database didn't get smaller](https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/).

Tested on SQL Server 2022 Developer (16.0.4335.5), SIMPLE recovery, with the StackOverflow2010 sample database as the source. StackOverflow2010 is only read. You need about 8 GB free for the two lab databases and their logs.

Use a test server. Change the file paths in scripts 01, 09 and 19 before you start.

Run the scripts in number order. Each one says which helper to run after it.

| Script | What it does |
|---|---|
| `01_create_and_load.sql` | Creates DeleteSpaceLab and copies dbo.Comments from StackOverflow2010. Change the file paths first. |
| `02_delete_every_other_row.sql` | Deletes every even Id in batches of 100,000. |
| `03_rebuild_indexes.sql` | Rebuilds both indexes. Watch the data file grow. |
| `04_delete_oldest_half.sql` | Deletes the oldest half of the remaining rows by Id. |
| `05_insert_300k_rows.sql` | Inserts 300,000 rows to see if the free space is reused. |
| `06_rebuild_before_shrink.sql` | Rebuilds so fragmentation starts at 0 before the shrink. |
| `07_shrink_file.sql` | Shrinks the data file to used space plus 10%. |
| `08_rebuild_after_shrink.sql` | Rebuilds after the shrink. Watch the file grow back. |
| `09_move_to_new_filegroup.sql` | Moves both indexes to a new filegroup. Change the file path first. |
| `10_shrink_old_file.sql` | Shrinks the original file, which is almost empty now. |
| `11_heap1_load.sql` | Loads 1,000,000 rows into a heap. |
| `12_heap1_one_big_delete.sql` | Deletes every row in one statement, no hint. |
| `13_heap2_load.sql` | Loads the same rows into a second heap. |
| `14_heap2_delete_with_tablock.sql` | Deletes every row in one statement WITH (TABLOCK). |
| `15_heap3_load.sql` | Loads the same rows into a third heap. |
| `16_heap3_delete_in_batches.sql` | Deletes every row, 2,000 at a time. |
| `17_heap3_count_empty.sql` | Counts the empty heap and shows the reads. |
| `18_heap3_rebuild.sql` | Rebuilds the heap to release the empty pages. Run script 17 again afterwards. |
| `19_lab2_create.sql` | Creates DeleteSpaceLab2 for the second shrink test. Change the file paths first. |
| `20_lab2_load.sql` | Loads an archive table first and dbo.Comments after it. |
| `21_lab2_drop_archive.sql` | Drops the archive table, which leaves free space at the front of the file. |
| `22_lab2_shrink_file.sql` | Shrinks the data file to used space plus 10%. |
| `23_lab2_rebuild_indexes.sql` | Rebuilds after the shrink. Watch the file grow back. |
| `24_check_your_own_database.sql` | The two read-only queries from the article. |
| `99_cleanup.sql` | Drops both lab databases. |

`output/` has the raw results from the original run. The script names inside those files are the names used on the day, before they were numbered.

Numbers will differ a little on your server, and run times will differ a lot.
