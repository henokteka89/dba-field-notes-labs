-- Lab for the article "Our backup took twice as long after we moved to a bigger Azure VM"
-- https://henokdbainsights.wordpress.com/2026/12/23/backup-slower-after-azure-vm-resize/
-- Shows what a running backup is waiting on. Run it in a second session during a backup. Read only.

SELECT r.session_id,
       r.percent_complete,
       t.wait_type,
       COUNT(*)                AS tasks_waiting,
       MAX(t.wait_duration_ms) AS longest_wait_ms
FROM   sys.dm_exec_requests AS r
JOIN   sys.dm_os_waiting_tasks AS t
       ON t.session_id = r.session_id
WHERE  r.command LIKE 'BACKUP%'
GROUP BY r.session_id, r.percent_complete, t.wait_type
ORDER BY r.session_id, tasks_waiting DESC;
