-- Lab for the article "Change SQL Agent job ownership to sa"
-- https://henokdbainsights.wordpress.com/2024/08/29/change-sql-agent-job-ownership-to-sa/
-- Lists every job with its owner. Save the output so you can compare at the end.

SET NOCOUNT ON;
SELECT CONVERT(char(36),job_id) job_id, name, CONVERT(varchar(180),owner_sid,1) owner_sid, enabled, CONVERT(varchar(30),date_modified,121) date_modified, version_number
FROM msdb.dbo.sysjobs ORDER BY job_id;
