-- Azure SQL initialization script

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[users]') AND type in (N'U'))
BEGIN
CREATE TABLE dbo.users (
    id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    email NVARCHAR(256) NOT NULL UNIQUE,
    display_name NVARCHAR(256) NULL,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[file_metadata]') AND type in (N'U'))
BEGIN
CREATE TABLE dbo.file_metadata (
    id UNIQUEIDENTIFIER NOT NULL PRIMARY KEY,
    user_id UNIQUEIDENTIFIER NULL,
    file_name NVARCHAR(512) NOT NULL,
    file_type NVARCHAR(256) NOT NULL,
    file_size BIGINT NOT NULL,
    blob_url NVARCHAR(1024) NOT NULL,
    status NVARCHAR(32) NOT NULL DEFAULT 'pending',
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_file_metadata_user FOREIGN KEY (user_id) REFERENCES dbo.users(id)
);
END
GO

-- Useful index
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = 'IX_file_metadata_created_at')
BEGIN
    CREATE INDEX IX_file_metadata_created_at ON dbo.file_metadata (created_at DESC);
END
GO



