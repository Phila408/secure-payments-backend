USE SecurePaymentsDemo;
GO

/*==========================================================
  04 - Manual Validation Script
  Enterprise Test Execution
==========================================================*/

PRINT '--- TEST 1: Successful Payment ---';

EXEC dbo.ProcessPayment
    @FromAccountId = 1,
    @Amount        = 25.00,
    @Currency      = 'ZAR',
    @Reference     = 'DEMO-SUCCESS-001';
GO


PRINT '--- TEST 2: Insufficient Funds ---';

EXEC dbo.ProcessPayment
    @FromAccountId = 2,
    @Amount        = 1000.00,
    @Currency      = 'ZAR',
    @Reference     = 'DEMO-FAIL-INSUFFICIENT';
GO


PRINT '--- TEST 3: Frozen Account ---';

EXEC dbo.ProcessPayment
    @FromAccountId = 3,
    @Amount        = 10.00,
    @Currency      = 'ZAR',
    @Reference     = 'DEMO-FAIL-FROZEN';
GO


PRINT '--- VERIFY ACCOUNT BALANCES ---';

SELECT AccountId, Balance, Status
FROM dbo.Accounts
ORDER BY AccountId;
GO


PRINT '--- VERIFY PAYMENTS ---';

SELECT TOP 20
    PaymentId,
    FromAccountId,
    Amount,
    Currency,
    Reference,
    Status,
    FailureReason,
    CreatedAt
FROM dbo.Payments
ORDER BY PaymentId DESC;
GO


PRINT '--- VERIFY AUDIT LOG ---';

SELECT TOP 20
    AuditId,
    EntityType,
    EntityId,
    Action,
    OldValue,
    NewValue,
    CreatedAt
FROM dbo.AuditLog
ORDER BY AuditId DESC;
GO

SELECT TOP 5
    PaymentId, FromAccountId, Amount, Currency, Reference, Status, CreatedAt
FROM dbo.Payments
ORDER BY PaymentId DESC;

SELECT TOP 10
    AuditId, EntityType, EntityId, Action, OldValue, NewValue, CreatedAt
FROM dbo.AuditLog
ORDER BY AuditId DESC;

SELECT AccountId, Balance, Status
FROM dbo.Accounts
ORDER BY AccountId;
GO