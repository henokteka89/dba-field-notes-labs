-- Lab for the article "Change SQL Agent job ownership to sa"
-- https://henokdbainsights.wordpress.com/2024/08/29/change-sql-agent-job-ownership-to-sa/
-- Creates a second job and tries to drop its owner. Error 15170 is expected, because the login owns a job.

SET NOCOUNT ON;
DECLARE @s nvarchar(max) = N'CREATE LOGIN JobOwnerLab_gone WITH PASSWORD = N''aA1!' + CONVERT(nvarchar(80), CRYPT_GEN_RANDOM(32), 2) + N''', DEFAULT_DATABASE = JobOwnerLab;';
EXEC (@s);
GO
USE JobOwnerLab;
CREATE USER JobOwnerLab_gone FOR LOGIN JobOwnerLab_gone;
GRANT INSERT ON dbo.WhoRan TO JobOwnerLab_gone;
GO
DECLARE @cmd nvarchar(max) = N'INSERT dbo.WhoRan(login_name,orig_login,is_sysadmin) SELECT SUSER_SNAME(), ORIGINAL_LOGIN(), IS_SRVROLEMEMBER(''sysadmin'')';
EXEC msdb.dbo.sp_add_job @job_name=N'JobOwnerLab_Orphan', @owner_login_name=N'JobOwnerLab_gone';
EXEC msdb.dbo.sp_add_jobstep @job_name=N'JobOwnerLab_Orphan', @step_name=N'who am i', @subsystem=N'TSQL', @database_name=N'JobOwnerLab', @command=@cmd;
EXEC msdb.dbo.sp_add_jobserver @job_name=N'JobOwnerLab_Orphan', @server_name=N'(local)';
GO
PRINT '--- DROP LOGIN while it owns a job';
DROP LOGIN JobOwnerLab_gone;
GO
SELECT CASE WHEN SUSER_ID(N'JobOwnerLab_gone') IS NULL THEN 'login dropped' ELSE 'login still exists' END AS state;
SELECT name, CONVERT(varchar(100),owner_sid,1) owner_sid, SUSER_SNAME(owner_sid) owner FROM msdb.dbo.sysjobs WHERE name LIKE N'JobOwnerLab[_]%';
