-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Drops both TRUNCATE lab databases. This cannot be undone. The backup files stay on disk, so delete those yourself.
-- This script was not part of the test run.

USE master;
GO
DROP DATABASE IF EXISTS TruncateLab_Restore;
DROP DATABASE IF EXISTS TruncateLab;
