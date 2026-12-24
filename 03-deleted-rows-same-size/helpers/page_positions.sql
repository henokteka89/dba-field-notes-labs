-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Shows where each index sits in the data file.

SET NOCOUNT ON;
PRINT '-- where each index sits in the data file';
SELECT i.name idx, MIN(a.allocated_page_page_id) lowest_page_id, MAX(a.allocated_page_page_id) highest_page_id, COUNT(*) pages,
 MIN(a.allocated_page_page_id)/128 lowest_mb, MAX(a.allocated_page_page_id)/128 highest_mb, (SELECT size/128 FROM sys.database_files WHERE file_id = 1) file_mb
FROM sys.dm_db_database_page_allocations(DB_ID(), OBJECT_ID('dbo.Comments'), NULL, NULL, 'LIMITED') a
JOIN sys.indexes i ON i.object_id = a.object_id AND i.index_id = a.index_id WHERE a.is_allocated = 1 GROUP BY i.name ORDER BY i.name;
GO
