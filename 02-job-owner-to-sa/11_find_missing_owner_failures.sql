-- Lab for the article "Change SQL Agent job ownership to sa"
-- https://henokdbainsights.wordpress.com/2024/08/29/change-sql-agent-job-ownership-to-sa/
-- Finds jobs that failed in the last 7 days because the owner could not be checked. Read only.

SELECT j.name AS job_name, msdb.dbo.agent_datetime(h.run_date, h.run_time) AS run_at, h.message
FROM msdb.dbo.sysjobhistory AS h
JOIN msdb.dbo.sysjobs AS j ON j.job_id = h.job_id
WHERE h.step_id = 0 AND h.run_status = 0
  AND h.message LIKE N'%Unable to determine if the owner%'
  AND h.run_date >= CONVERT(int, CONVERT(char(8), DATEADD(DAY, -7, GETDATE()), 112))
ORDER BY run_at DESC;
