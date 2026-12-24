-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Moves both indexes to a new filegroup. Change the file path first.
-- Then run: helpers/settle.sql, helpers/measure.sql

USE DeleteSpaceLab;
GO

ALTER DATABASE DeleteSpaceLab ADD FILEGROUP FG2;
ALTER DATABASE DeleteSpaceLab ADD FILE (NAME = DeleteSpaceLab_fg2, FILENAME = 'D:\SQLData\DeleteSpaceLab_fg2.ndf', SIZE = 64MB, FILEGROWTH = 64MB) TO FILEGROUP FG2;
GO
CREATE UNIQUE CLUSTERED INDEX PK_Comments ON dbo.Comments (Id) WITH (DROP_EXISTING = ON) ON FG2;
CREATE NONCLUSTERED INDEX IX_Comments_PostId ON dbo.Comments (PostId) WITH (DROP_EXISTING = ON) ON FG2;
