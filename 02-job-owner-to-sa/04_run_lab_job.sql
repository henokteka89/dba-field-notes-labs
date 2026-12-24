-- Lab for the article "Change SQL Agent job ownership to sa"
-- https://henokdbainsights.wordpress.com/2024/08/29/change-sql-agent-job-ownership-to-sa/
-- Starts the job and shows which login the step ran as.
-- Run with: sqlcmd -E -S YourServer -v JOB="JobOwnerLab_App" -i 04_run_lab_job.sql

SET NOCOUNT ON;
DECLARE @job sysname = N'$(JOB)', @last int, @i int = 0;
IF @job NOT LIKE N'JobOwnerLab[_]%' BEGIN RAISERROR('lab jobs only',16,1); RETURN; END;
SELECT @last = ISNULL(MAX(instance_id),0) FROM msdb.dbo.sysjobhistory;
EXEC msdb.dbo.sp_start_job @job_name = @job;
WHILE @i < 30 AND NOT EXISTS (SELECT 1 FROM msdb.dbo.sysjobhistory h JOIN msdb.dbo.sysjobs j ON j.job_id=h.job_id WHERE j.name=@job AND h.step_id=0 AND h.instance_id>@last)
BEGIN WAITFOR DELAY '00:00:01'; SET @i += 1; END;
SELECT @i AS waited_seconds;
SELECT j.name, h.step_id, h.run_status, h.sql_message_id, h.message FROM msdb.dbo.sysjobhistory h JOIN msdb.dbo.sysjobs j ON j.job_id=h.job_id WHERE j.name=@job AND h.instance_id>@last ORDER BY h.instance_id;
SELECT * FROM JobOwnerLab.dbo.WhoRan ORDER BY run_at;
