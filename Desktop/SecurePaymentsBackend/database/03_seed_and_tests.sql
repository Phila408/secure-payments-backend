USE SecurePaymentsDemo;
GO

/*==========================================================
  03 - Seed Data + Demo Tests
  - Clears existing demo rows (safe to re-run)
  - Inserts 1 customer + 3 accounts
  - Runs 3 test payments (success + failures)
  - Shows results
==========================================================*/

-- Clean existing demo data
DELETE FROM dbo.AuditLog;
DELETE FROM dbo.Payments;
DELETE FROM dbo.Accounts;
DELETE FROM dbo.Customers;
GO

-- Seed Customers
INSERT INTO dbo.Customers (FullName, Email, Status)
VALUES ('Phila Ntuli', 'phila@gmail.com', 'Active');
GO

-- Seed Accounts
-- AccountId values will be 1,2,3 (fresh DB)
INSERT INTO dbo.Accounts (CustomerId, Currency, Balance, Status)
VALUES
(1, 'ZAR', 1500.00, 'Active'),  -- AccountId 1
(1, 'ZAR',   20.00, 'Active'),  -- AccountId 2
(1, 'ZAR',  800.00, 'Frozen');  -- AccountId 3
GO

-- Demo Test 1: Success
EXEC dbo.ProcessPayment
    @FromAccountId = 1,
    @Amount        = 250.00,
    @Currency      = 'ZAR',
    @Reference     = 'INV-1001';
GO

-- Demo Test 2: Fail (Insufficient funds)
EXEC dbo.ProcessPayment
    @FromAccountId = 2,
    @Amount        = 250.00,
    @Currency      = 'ZAR',
    @Reference     = 'INV-LOWFUNDS';
GO

-- Demo Test 3: Fail (Frozen account)
EXEC dbo.ProcessPayment
    @FromAccountId = 3,
    @Amount        = 10.00,
    @Currency      = 'ZAR',
    @Reference     = 'INV-FROZEN';
GO

-- View Results
SELECT AccountId, CustomerId, Currency, Balance, Status, CreatedAt
FROM dbo.Accounts
ORDER BY AccountId;

SELECT TOP (50)
    PaymentId, FromAccountId, Amount, Currency, Reference, Status, FailureReason, CreatedAt, UpdatedAt
FROM dbo.Payments
ORDER BY PaymentId DESC;

SELECT TOP (50)
    AuditId, EntityType, EntityId, Action, OldValue, NewValue, CreatedAt
FROM dbo.AuditLog
ORDER BY AuditId DESC;
GO