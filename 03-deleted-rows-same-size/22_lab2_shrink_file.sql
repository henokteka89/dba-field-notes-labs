-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Shrinks the data file to used space plus 10%.
-- Then run: helpers/measure.sql, helpers/page_positions.sql

USE DeleteSpaceLab2;
GO

SET NOCOUNT ON;
DECLARE @target int = CEILING(FILEPROPERTY('DeleteSpaceLab2_data','SpaceUsed')/128.0 * 1.10);
DECLARE @sql nvarchar(200) = CONCAT(N'DBCC SHRINKFILE (DeleteSpaceLab2_data, ', @target, N');');
PRINT @sql; EXEC (@sql);
