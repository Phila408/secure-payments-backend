-- ===========================
-- 01 - Create DB and Tables
-- ===========================
IF DB_ID('SecurePaymentsDemo') IS NOT NULL
BEGIN
    ALTER DATABASE SecurePaymentsDemo SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE SecurePaymentsDemo;
END
GO

CREATE DATABASE SecurePaymentsDemo;
GO
USE SecurePaymentsDemo;
GO

-- Customers Table
CREATE TABLE dbo.Customers (
    CustomerId   INT IDENTITY(1,1) PRIMARY KEY,
    FullName     NVARCHAR(120) NOT NULL,
    Email        NVARCHAR(160) NOT NULL UNIQUE,
    Status       NVARCHAR(20)  NOT NULL CHECK (Status IN ('Active','Inactive')),
    CreatedAt    DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
);

-- Accounts Table
CREATE TABLE dbo.Accounts (
    AccountId    INT IDENTITY(1,1) PRIMARY KEY,
    CustomerId   INT NOT NULL,
    Currency     CHAR(3) NOT NULL,
    Balance      DECIMAL(18,2) NOT NULL CHECK (Balance >= 0),
    Status       NVARCHAR(20) NOT NULL CHECK (Status IN ('Active','Frozen','Closed')),
    RowVersion   ROWVERSION,
    CreatedAt    DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_Accounts_Customers FOREIGN KEY (CustomerId)
        REFERENCES dbo.Customers(CustomerId)
);

-- Payments Table 
CREATE TABLE dbo.Payments (
    PaymentId      BIGINT IDENTITY(1,1) PRIMARY KEY,
    FromAccountId  INT NOT NULL,
    Amount         DECIMAL(18,2) NOT NULL CHECK (Amount > 0),
    Currency       CHAR(3) NOT NULL,
    Reference      NVARCHAR(64) NOT NULL,
    Status         NVARCHAR(20) NOT NULL CHECK (Status IN ('Pending','Successful','Failed')),
    FailureReason  NVARCHAR(200) NULL,
    CreatedAt      DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    UpdatedAt      DATETIME2 NULL,
    CONSTRAINT FK_Payments_Accounts FOREIGN KEY (FromAccountId)
        REFERENCES dbo.Accounts(AccountId)
);

-- Audit log (compliance) Table
CREATE TABLE dbo.AuditLog (
    AuditId     BIGINT IDENTITY(1,1) PRIMARY KEY,
    EntityType  NVARCHAR(40) NOT NULL,
    EntityId    NVARCHAR(50) NOT NULL,
    Action      NVARCHAR(60) NOT NULL,
    OldValue    NVARCHAR(200) NULL,
    NewValue    NVARCHAR(200) NULL,
    CreatedAt   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);


-- Helpful indexes
CREATE INDEX IX_Accounts_CustomerId ON dbo.Accounts(CustomerId);
CREATE INDEX IX_Payments_FromAccount_CreatedAt ON dbo.Payments(FromAccountId, CreatedAt DESC);
CREATE INDEX IX_Payments_Status_CreatedAt ON dbo.Payments(Status, CreatedAt DESC);

--Check running script
SELECT name 
FROM sys.tables 
ORDER BY name;






