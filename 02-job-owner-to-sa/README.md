# SQL Agent job owner to sa

Scripts for [Change SQL Agent job ownership to sa](https://henokdbainsights.wordpress.com/2024/08/29/change-sql-agent-job-ownership-to-sa/).

Tested on SQL Server 2022 Developer. Use a test server with SQL Server Agent running, and connect as a sysadmin. Everything the lab creates starts with `JobOwnerLab`.

| Script | What it does |
|---|---|
| `01_list_all_jobs_before.sql` | Lists every job with its owner. Save the output so you can compare at the end. |
| `02_find_jobs_not_owned_by_sa.sql` | Finds jobs not owned by sa. Read only, safe on your own server. |
| `03_create_lab_job.sql` | Creates the JobOwnerLab database, a login with a random password and a job owned by that login. |
| `04_run_lab_job.sql` | Starts the job and shows which login the step ran as. Run with: sqlcmd -E -S YourServer -v JOB="JobOwnerLab_App" -i 04_run_lab_job.sql |
| `05_try_to_drop_a_job_owner.sql` | Creates a second job and tries to drop its owner. Error 15170 is expected, because the login owns a job. |
| `06_force_a_missing_owner.sql` | Forces the second job to have an owner that no longer exists. Then run script 04 again with JOB="JobOwnerLab_Orphan" to see it fail. Lab only. This updates msdb.dbo.sysjobs directly, which you should never do in production. |
| `07_compare_filters.sql` | Compares a common LIKE filter with the one in the article. The LIKE filter misses the job with the missing owner. |
| `08_change_owner_list_only.sql` | Lists what would change, lab jobs only. |
| `09_change_owner.sql` | Changes the lab jobs to sa and prints the undo commands. Then run script 04 again for both jobs. |
| `10_undo.sql` | Puts the old owner back on the first lab job. The original used the job_id printed by script 09. This copy uses the job name so it works on your server. |
| `11_find_missing_owner_failures.sql` | Finds jobs that failed in the last 7 days because the owner could not be checked. Read only. |
| `12_change_owner_your_server.sql` | The script from the article, for all jobs. It only lists them until you set @WhatIf = 0. Put the owners you want to leave alone in @KeepOwner first. The optional email part was not tested. |
| `99_cleanup.sql` | Removes the lab jobs, login and database. This cannot be undone. Then run script 01 again and compare with the first output. |

Before you give a job to sa, read its steps. T-SQL steps then run with sysadmin rights, and so does any procedure they call.

The SQL is what ran in the test, except script 10 as noted there. I renamed the files and added the headers, and didn't run the numbered copies again.
