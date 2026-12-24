-- Lab for the article "Change SQL Agent job ownership to sa"
-- https://henokdbainsights.wordpress.com/2024/08/29/change-sql-agent-job-ownership-to-sa/
-- Removes the lab jobs, login and database. This cannot be undone. Then run script 01 again and compare with the first output.

SET NOCOUNT ON;
EXEC msdb.dbo.sp_delete_job @job_name = N'JobOwnerLab_App';
EXEC msdb.dbo.sp_delete_job @job_name = N'JobOwnerLab_Orphan';
GO
USE master;
ALTER DATABASE JobOwnerLab SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
DROP DATABASE JobOwnerLab;
DROP LOGIN JobOwnerLab_user;
GO
SELECT (SELECT COUNT(*) FROM msdb.dbo.sysjobs WHERE name LIKE N'JobOwnerLab%') lab_jobs,
       (SELECT COUNT(*) FROM sys.server_principals WHERE name LIKE N'JobOwnerLab%') lab_logins,
       (SELECT COUNT(*) FROM sys.databases WHERE name LIKE N'JobOwnerLab%') lab_dbs,
       (SELECT COUNT(*) FROM msdb.dbo.sysjobs) total_jobs,
       (SELECT COUNT(*) FROM msdb.dbo.sysjobs WHERE owner_sid <> 0x01) not_sa;
