-- Lab for the article "I deleted half the rows and the database didn't get smaller"
-- https://henokdbainsights.wordpress.com/2026/12/24/deleted-rows-database-same-size/
-- Loads an archive table first and dbo.Comments after it.
-- Then run: helpers/settle.sql, helpers/measure.sql

USE DeleteSpaceLab2;
GO

CREATE TABLE dbo.CommentsArchive
( Id int NOT NULL CONSTRAINT PK_CommentsArchive PRIMARY KEY CLUSTERED,
  CreationDate datetime NOT NULL, PostId int NOT NULL, Score int NULL,
  [Text] nvarchar(700) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, UserId int NULL );
INSERT dbo.CommentsArchive WITH (TABLOCK) (Id, CreationDate, PostId, Score, [Text], UserId)
SELECT Id, CreationDate, PostId, Score, [Text], UserId FROM StackOverflow2010.dbo.Comments ORDER BY Id;
GO
CREATE TABLE dbo.Comments
( Id int NOT NULL CONSTRAINT PK_Comments PRIMARY KEY CLUSTERED,
  CreationDate datetime NOT NULL, PostId int NOT NULL, Score int NULL,
  [Text] nvarchar(700) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, UserId int NULL );
INSERT dbo.Comments WITH (TABLOCK) (Id, CreationDate, PostId, Score, [Text], UserId)
SELECT Id, CreationDate, PostId, Score, [Text], UserId FROM StackOverflow2010.dbo.Comments ORDER BY Id;
CREATE NONCLUSTERED INDEX IX_Comments_PostId ON dbo.Comments (PostId);
