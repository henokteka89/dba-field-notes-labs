-- Lab for the article "Change SQL Agent job ownership to sa"
-- https://henokdbainsights.wordpress.com/2024/08/29/change-sql-agent-job-ownership-to-sa/
-- Compares a common LIKE filter with the one in the article. The LIKE filter misses the job with the missing owner.

SET NOCOUNT ON;
PRINT '--- old filter';
SELECT name FROM msdb.dbo.sysjobs WHERE owner_sid != SUSER_SID('sa') AND SUSER_SNAME(owner_sid) NOT LIKE 'domain\svc-%' AND SUSER_SNAME(owner_sid) NOT LIKE 'NT SERVICE%' AND SUSER_SNAME(owner_sid) NOT LIKE 'NT AUTHORITY%' AND name LIKE 'JobOwnerLab%';
PRINT '--- find.sql limited to lab jobs';
SELECT j.name                                    AS job_name,
       SUSER_SNAME(j.owner_sid)                  AS owner_name,
       CASE WHEN SUSER_SNAME(j.owner_sid) IS NULL
            THEN 'Login not found'
            WHEN IS_SRVROLEMEMBER('sysadmin', SUSER_SNAME(j.owner_sid)) = 1
            THEN 'sysadmin'
            ELSE 'Not sysadmin, or could not check'
       END                                       AS owner_check,
       c.name                                    AS category,
       j.enabled,
       (SELECT COUNT(*)
        FROM   msdb.dbo.sysjobsteps AS s
        WHERE  s.job_id = j.job_id
          AND  s.subsystem = N'TSQL')            AS tsql_steps
FROM   msdb.dbo.sysjobs AS j
LEFT JOIN msdb.dbo.syscategories AS c
       ON c.category_id = j.category_id
WHERE  j.owner_sid <> 0x01
  AND  j.name LIKE N'JobOwnerLab%'
ORDER BY owner_check, owner_name, job_name;
