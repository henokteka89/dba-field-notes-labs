-- Lab for the article "Change SQL Agent job ownership to sa"
-- https://henokdbainsights.wordpress.com/2024/08/29/change-sql-agent-job-ownership-to-sa/
-- Creates the JobOwnerLab database, a login with a random password and a job owned by that login.

SET NOCOUNT ON; SET XACT_ABORT ON;
CREATE DATABASE JobOwnerLab;
GO
USE JobOwnerLab;
CREATE TABLE dbo.WhoRan(run_at datetime2 DEFAULT SYSDATETIME(), login_name sysname, orig_login sysname, is_sysadmin int);
DECLARE @s nvarchar(max) = N'CREATE LOGIN JobOwnerLab_user WITH PASSWORD = N''aA1!' + CONVERT(nvarchar(80), CRYPT_GEN_RANDOM(32), 2) + N''', DEFAULT_DATABASE = JobOwnerLab;';
EXEC (@s);
CREATE USER JobOwnerLab_user FOR LOGIN JobOwnerLab_user;
GRANT INSERT ON dbo.WhoRan TO JobOwnerLab_user;
GO
DECLARE @cmd nvarchar(max) = N'INSERT dbo.WhoRan(login_name,orig_login,is_sysadmin) SELECT SUSER_SNAME(), ORIGINAL_LOGIN(), IS_SRVROLEMEMBER(''sysadmin'')';
EXEC msdb.dbo.sp_add_job @job_name=N'JobOwnerLab_App', @owner_login_name=N'JobOwnerLab_user';
EXEC msdb.dbo.sp_add_jobstep @job_name=N'JobOwnerLab_App', @step_name=N'who am i', @subsystem=N'TSQL', @database_name=N'JobOwnerLab', @command=@cmd;
EXEC msdb.dbo.sp_add_jobserver @job_name=N'JobOwnerLab_App', @server_name=N'(local)';
SELECT name, SUSER_SNAME(owner_sid) owner, IS_SRVROLEMEMBER('sysadmin',SUSER_SNAME(owner_sid)) owner_is_sysadmin FROM msdb.dbo.sysjobs WHERE name LIKE N'JobOwnerLab[_]%';
SELECT COUNT(*) AS msdb_users_for_login FROM msdb.sys.database_principals WHERE sid = SUSER_SID(N'JobOwnerLab_user');
