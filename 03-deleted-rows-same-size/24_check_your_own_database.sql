-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- The two queries from "How to check yours". Read-only. Run in the database you want to check.

-- Free space in each file
SELECT name, type_desc,
       size / 128 AS file_mb,
       CAST(FILEPROPERTY(name, 'SpaceUsed') / 128.0 AS DECIMAL(12,1)) AS used_mb,
       CAST((size - FILEPROPERTY(name, 'SpaceUsed')) / 128.0
            AS DECIMAL(12,1)) AS free_mb
FROM   sys.database_files;

-- Tables and indexes with the most empty space inside their pages
SELECT OBJECT_SCHEMA_NAME(ps.object_id, ps.database_id) + '.'
         + OBJECT_NAME(ps.object_id, ps.database_id) AS table_name,
       ps.index_id,
       ps.index_type_desc,
       ps.page_count,
       CAST(ps.avg_page_space_used_in_percent AS DECIMAL(5,1)) AS page_density_pct,
       CAST(ps.avg_fragmentation_in_percent AS DECIMAL(5,1))   AS frag_pct,
       CAST(ps.page_count * (100 - ps.avg_page_space_used_in_percent)
            / 100 / 128 AS DECIMAL(12,1)) AS empty_mb
FROM   sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'SAMPLED') AS ps
WHERE  ps.page_count > 1000
  AND  ps.alloc_unit_type_desc = 'IN_ROW_DATA'
ORDER BY empty_mb DESC;
