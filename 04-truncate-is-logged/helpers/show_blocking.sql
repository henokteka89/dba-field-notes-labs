-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Shows who waits for whom. Used with scripts 10 and 11.
-- Replace the object id with yours. Get it with SELECT OBJECT_ID('dbo.Comments_Truncate') before you start the test. It only lists sqlcmd sessions, so change that filter if you use SSMS.

-- object id is hard-coded: OBJECT_ID()/OBJECT_NAME() would themselves wait behind the Sch-M lock
SET NOCOUNT ON; USE TruncateLab;
SELECT SYSDATETIME() sampled_at;
SELECT r.session_id,r.status,r.command,r.wait_type,r.wait_time wait_ms,r.blocking_session_id,r.wait_resource
FROM sys.dm_exec_requests r WHERE r.database_id=DB_ID() AND r.session_id<>@@SPID AND r.session_id IN (SELECT session_id FROM sys.dm_exec_sessions WHERE program_name='SQLCMD');
SELECT request_session_id spid,resource_type,resource_associated_entity_id object_id,request_mode,request_status,COUNT(*) locks
FROM sys.dm_tran_locks WHERE resource_type='OBJECT' AND resource_database_id=DB_ID() AND resource_associated_entity_id=933578364
GROUP BY request_session_id,resource_type,resource_associated_entity_id,request_mode,request_status ORDER BY 1,4;
SELECT SYSDATETIME() monitor_finished;
