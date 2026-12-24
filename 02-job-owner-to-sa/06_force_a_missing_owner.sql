-- Lab for the article "Change SQL Agent job ownership to sa"
-- https://henokdbainsights.wordpress.com/2024/08/29/change-sql-agent-job-ownership-to-sa/
-- Forces the second job to have an owner that no longer exists. Then run script 04 again with JOB="JobOwnerLab_Orphan" to see it fail.
-- Lab only. This updates msdb.dbo.sysjobs directly, which you should never do in production.

SET NOCOUNT ON; SET XACT_ABORT ON;
DECLARE @gone varbinary(85) = SUSER_SID(N'JobOwnerLab_gone'), @jid uniqueidentifier;
SELECT @jid = job_id FROM msdb.dbo.sysjobs WHERE name = N'JobOwnerLab_Orphan';
IF @gone IS NULL OR @jid IS NULL BEGIN RAISERROR('missing lab object',16,1); RETURN; END;
UPDATE msdb.dbo.sysjobs SET owner_sid = SUSER_SID(N'JobOwnerLab_user') WHERE job_id = @jid;
DROP LOGIN JobOwnerLab_gone;
UPDATE msdb.dbo.sysjobs SET owner_sid = @gone WHERE job_id = @jid;
-- make Agent reload this one job, as sp_update_job would
EXEC msdb.dbo.sp_sqlagent_notify @op_type = N'J', @job_id = @jid, @action_type = N'U';
SELECT name, CONVERT(varchar(100),owner_sid,1) owner_sid, SUSER_SNAME(owner_sid) owner FROM msdb.dbo.sysjobs WHERE name LIKE N'JobOwnerLab[_]%';
