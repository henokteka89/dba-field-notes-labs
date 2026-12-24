-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- File sizes, sp_spaceused, page density and fragmentation for every table.
-- Needs SQLCMD mode in SSMS, or sqlcmd -v label="any text" tbl="Comments". tbl is the table for the last summary row.

SET NOCOUNT ON;
SELECT OBJECT_NAME(p.object_id) tbl, ISNULL(i.name,'(heap)') idx, p.index_id, p.index_level lvl, p.page_count, CAST(p.avg_page_space_used_in_percent AS decimal(5,1)) density_pct,
 CAST(p.avg_fragmentation_in_percent AS decimal(5,1)) frag_pct, p.record_count, p.ghost_record_count, p.fragment_count, p.alloc_unit_type_desc
INTO #ps FROM sys.tables t CROSS APPLY sys.dm_db_index_physical_stats(DB_ID(), t.object_id, NULL, NULL, 'DETAILED') p
JOIN sys.indexes i ON i.object_id = p.object_id AND i.index_id = p.index_id;
PRINT '-- (a) files';
SELECT name, type_desc, size/128 size_mb, CAST(FILEPROPERTY(name,'SpaceUsed')/128.0 AS decimal(12,1)) used_mb FROM sys.database_files;
PRINT '-- (b) sp_spaceused';
EXEC sp_spaceused;
DECLARE @t sysname, @n nvarchar(300);
DECLARE c CURSOR LOCAL STATIC FOR SELECT name FROM sys.tables ORDER BY name;
OPEN c; FETCH c INTO @t;
WHILE @@FETCH_STATUS = 0 BEGIN SET @n = N'dbo.' + @t; EXEC sp_spaceused @n; FETCH c INTO @t; END
PRINT '-- (c) dm_db_index_physical_stats DETAILED';
SELECT * FROM #ps ORDER BY tbl, index_id, lvl;
SELECT 'SUM' k, '$(label)' label,
 (SELECT STRING_AGG(CAST(size/128 AS varchar(12)), ' + ') WITHIN GROUP (ORDER BY file_id) FROM sys.database_files WHERE type = 0) data_mb,
 (SELECT STRING_AGG(CAST(CAST(FILEPROPERTY(name,'SpaceUsed')/128.0 AS decimal(12,1)) AS varchar(20)), ' + ') WITHIN GROUP (ORDER BY file_id) FROM sys.database_files WHERE type = 0) used_mb,
 (SELECT CAST(SUM(reserved_page_count)/128.0 AS decimal(12,1)) FROM sys.dm_db_partition_stats WHERE object_id = OBJECT_ID('dbo.$(tbl)')) reserved_mb,
 page_count, density_pct, frag_pct, record_count, ghost_record_count
FROM #ps WHERE tbl = '$(tbl)' AND index_id IN (0,1) AND lvl = 0 AND alloc_unit_type_desc = 'IN_ROW_DATA';
GO
