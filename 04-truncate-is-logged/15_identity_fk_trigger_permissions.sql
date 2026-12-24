-- Lab for the article "TRUNCATE isn't logged, right? I looked inside the log"
-- https://henokdbainsights.wordpress.com/2026/12/25/truncate-is-logged/
-- Identity reset, foreign key, delete trigger and permissions on small tables. Two TRUNCATE errors are expected: 4712 and 1088.

SET NOCOUNT ON; USE TruncateLab;
GO
PRINT '=== (a) IDENTITY ===';
CREATE TABLE dbo.G_Identity(Id int IDENTITY(1,1) PRIMARY KEY, v varchar(10) NOT NULL);
INSERT dbo.G_Identity(v) VALUES('a'),('b'),('c'),('d'),('e');
SELECT 'after 5 inserts' step, IDENT_CURRENT('dbo.G_Identity') ident_current;
DELETE FROM dbo.G_Identity;
INSERT dbo.G_Identity(v) VALUES('x'); SELECT 'DELETE all, insert one' step, Id FROM dbo.G_Identity;
BEGIN TRAN; TRUNCATE TABLE dbo.G_Identity;
SELECT 'inside TRUNCATE tran' step, IDENT_CURRENT('dbo.G_Identity') ident_current; ROLLBACK;
SELECT 'after rolled back TRUNCATE' step, IDENT_CURRENT('dbo.G_Identity') ident_current;
INSERT dbo.G_Identity(v) VALUES('y'); SELECT 'rolled back TRUNCATE, insert one' step, Id, v FROM dbo.G_Identity;
TRUNCATE TABLE dbo.G_Identity;
INSERT dbo.G_Identity(v) VALUES('z'); SELECT 'committed TRUNCATE, insert one' step, Id, v FROM dbo.G_Identity;
GO
PRINT '=== (b) foreign key, child table empty ===';
CREATE TABLE dbo.G_Parent(Id int NOT NULL CONSTRAINT PK_G_Parent PRIMARY KEY);
CREATE TABLE dbo.G_Child(Id int NOT NULL PRIMARY KEY, ParentId int NOT NULL CONSTRAINT FK_G_Child_Parent REFERENCES dbo.G_Parent(Id));
INSERT dbo.G_Parent VALUES(1),(2),(3);
SELECT (SELECT COUNT(*) FROM dbo.G_Parent) parent_rows,(SELECT COUNT(*) FROM dbo.G_Child) child_rows;
GO
TRUNCATE TABLE dbo.G_Parent;
GO
DELETE FROM dbo.G_Parent; SELECT @@ROWCOUNT rows_deleted_by_DELETE;
GO
PRINT '=== (c) AFTER DELETE trigger ===';
CREATE TABLE dbo.G_Trig(Id int NOT NULL PRIMARY KEY);
CREATE TABLE dbo.G_TrigAudit(At datetime2(3) DEFAULT SYSDATETIME(), RowsDeleted int);
GO
CREATE TRIGGER dbo.trg_G_Trig ON dbo.G_Trig AFTER DELETE AS INSERT dbo.G_TrigAudit(RowsDeleted) SELECT COUNT(*) FROM deleted;
GO
INSERT dbo.G_Trig VALUES(1),(2),(3); DELETE FROM dbo.G_Trig;
SELECT 'after DELETE' step, COUNT(*) audit_rows, SUM(RowsDeleted) rows_audited FROM dbo.G_TrigAudit;
INSERT dbo.G_Trig VALUES(1),(2),(3); TRUNCATE TABLE dbo.G_Trig;
SELECT 'after TRUNCATE' step, COUNT(*) audit_rows, SUM(RowsDeleted) rows_audited, (SELECT COUNT(*) FROM dbo.G_Trig) rows_left FROM dbo.G_TrigAudit;
GO
PRINT '=== (d) permissions ===';
CREATE TABLE dbo.G_Perm(Id int NOT NULL PRIMARY KEY); INSERT dbo.G_Perm VALUES(1),(2),(3);
CREATE USER LabAppUser WITHOUT LOGIN;
GRANT SELECT, DELETE ON dbo.G_Perm TO LabAppUser;
GO
EXECUTE AS USER='LabAppUser';
GO
SELECT USER_NAME() running_as, COUNT(*) rows_visible FROM dbo.G_Perm;
GO
TRUNCATE TABLE dbo.G_Perm;
GO
DELETE FROM dbo.G_Perm; SELECT @@ROWCOUNT rows_deleted_by_DELETE;
GO
REVERT;
GO
SELECT USER_NAME() running_as;
GO
PRINT '=== all measurements ===';
SELECT * FROM dbo.LabResults ORDER BY ResultId;
GO
