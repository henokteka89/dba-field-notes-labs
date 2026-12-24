-- Lab for the article "Change SQL Agent job ownership to sa"
-- https://henokdbainsights.wordpress.com/2024/08/29/change-sql-agent-job-ownership-to-sa/
-- The script from the article, for all jobs. It only lists them until you set @WhatIf = 0.
-- Put the owners you want to leave alone in @KeepOwner first. The optional email part was not tested.

USE msdb;
GO
SET NOCOUNT ON;

DECLARE @WhatIf      bit          = 1;     -- 1 = only list the jobs, 0 = change them
DECLARE @MailProfile sysname      = NULL;  -- your Database Mail profile, or NULL for no email
DECLARE @Recipients  varchar(max) = 'dba-team@example.com';

DECLARE @NewOwner sysname = SUSER_SNAME(0x01);   -- sa, even if it was renamed

-- Owners you want to leave alone
DECLARE @KeepOwner TABLE (owner_name sysname PRIMARY KEY);
INSERT INTO @KeepOwner (owner_name)
VALUES (N'DOMAIN\svc-app1'),
       (N'DOMAIN\svc-app2');

DECLARE @Jobs TABLE
(
    id        int IDENTITY(1,1) PRIMARY KEY,
    job_id    uniqueidentifier NOT NULL,
    job_name  sysname          NOT NULL,
    old_owner nvarchar(128)    NULL,
    old_sid   varbinary(85)    NOT NULL,
    result    nvarchar(2100)   NOT NULL DEFAULT N'Not changed (list only)'
);

INSERT INTO @Jobs (job_id, job_name, old_owner, old_sid)
SELECT j.job_id, j.name, SUSER_SNAME(j.owner_sid), j.owner_sid
FROM   dbo.sysjobs AS j
LEFT JOIN dbo.syscategories AS c
       ON c.category_id = j.category_id
WHERE  j.owner_sid <> 0x01
  AND  j.originating_server_id = 0               -- skip jobs sent by a master server
  AND  ISNULL(c.name, N'') <> N'Report Server'   -- skip SSRS subscriptions
  AND  NOT EXISTS (SELECT 1
                   FROM   @KeepOwner AS k
                   WHERE  k.owner_name = SUSER_SNAME(j.owner_sid))
ORDER BY j.name;

DECLARE @id int = 1, @max int = (SELECT MAX(id) FROM @Jobs), @job_id uniqueidentifier;

WHILE @WhatIf = 0 AND @id <= @max
BEGIN
    SELECT @job_id = job_id FROM @Jobs WHERE id = @id;

    BEGIN TRY
        EXEC dbo.sp_update_job
             @job_id           = @job_id,
             @owner_login_name = @NewOwner;

        UPDATE @Jobs SET result = N'Changed' WHERE id = @id;
    END TRY
    BEGIN CATCH
        UPDATE @Jobs SET result = N'FAILED: ' + ERROR_MESSAGE() WHERE id = @id;
    END CATCH;

    SET @id += 1;
END;

-- Save this output. The last column puts the old owner back.
SELECT job_name,
       ISNULL(old_owner, N'(login not found)') AS old_owner,
       old_sid,
       result,
       N'EXEC msdb.dbo.sp_update_job @job_id = ''' + CONVERT(nchar(36), job_id)
         + N''', @owner_login_name = N''' + REPLACE(old_owner, N'''', N'''''') + N''';' AS undo_command
FROM   @Jobs
ORDER BY id;

IF @WhatIf = 0 AND @MailProfile IS NOT NULL AND EXISTS (SELECT 1 FROM @Jobs)
BEGIN
    DECLARE @crlf nchar(2) = NCHAR(13) + NCHAR(10);
    DECLARE @subject nvarchar(255) = N'SQL Agent job owner changes on ' + @@SERVERNAME;
    DECLARE @body nvarchar(max) = N'New owner: ' + @NewOwner + @crlf + @crlf;

    SELECT @body += job_name + N' | was ' + ISNULL(old_owner, N'(login not found)')
                  + N' | ' + result + @crlf
    FROM   @Jobs;

    EXEC dbo.sp_send_dbmail
         @profile_name = @MailProfile,
         @recipients   = @Recipients,
         @subject      = @subject,
         @body         = @body;
END;
