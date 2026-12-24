-- Lab for the article "Change SQL Agent job ownership to sa"
-- https://henokdbainsights.wordpress.com/2024/08/29/change-sql-agent-job-ownership-to-sa/
-- Finds jobs not owned by sa. Read only, safe on your own server.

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
ORDER BY owner_check, owner_name, job_name;
