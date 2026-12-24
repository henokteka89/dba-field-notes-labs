-- Lab for the article "Change SQL Agent job ownership to sa"
-- https://henokdbainsights.wordpress.com/2024/08/29/change-sql-agent-job-ownership-to-sa/
-- Puts the old owner back on the first lab job.
-- The original used the job_id printed by script 09. This copy uses the job name so it works on your server.

SET NOCOUNT ON;
EXEC msdb.dbo.sp_update_job @job_name = N'JobOwnerLab_App', @owner_login_name = N'JobOwnerLab_user';
GO
SELECT name, SUSER_SNAME(owner_sid) owner FROM msdb.dbo.sysjobs WHERE name LIKE N'JobOwnerLab[_]%';
