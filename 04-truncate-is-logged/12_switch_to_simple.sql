-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Switches TruncateLab to SIMPLE recovery. This breaks the log backup chain, so it comes after the restore test.

ALTER DATABASE TruncateLab SET RECOVERY SIMPLE;
GO
USE TruncateLab; CHECKPOINT;
SELECT name,recovery_model_desc,log_reuse_wait_desc FROM sys.databases WHERE name='TruncateLab';
