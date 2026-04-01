USE SecurePaymentsDemo;
GO

/*==========================================================
  Stored Procedure: dbo.ProcessPayment
  - Validates input
  - Locks account row (prevents double spend)
  - Uses transaction + TRY/CATCH
  - Records failed attempts
==========================================================*/

IF OBJECT_ID('dbo.ProcessPayment', 'P') IS NOT NULL
    DROP PROCEDURE dbo.ProcessPayment;
GO

--Stored Procedure

CREATE PROCEDURE dbo.ProcessPayment
    @FromAccountId INT,
    @Amount        DECIMAL(18,2),
    @Currency      CHAR(3),
    @Reference     NVARCHAR(64)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @Balance       DECIMAL(18,2),
        @AcctCurrency  CHAR(3),
        @AcctStatus    NVARCHAR(20),
        @PaymentId     BIGINT;

    -- Validate input (fail fast)
    IF @Amount <= 0
    BEGIN
        SELECT CAST(0 AS BIT) AS Success, NULL AS PaymentId, 'Amount must be > 0' AS Message;
        RETURN;
    END;

    IF @Reference IS NULL OR LEN(@Reference) < 3
    BEGIN
        SELECT CAST(0 AS BIT) AS Success, NULL AS PaymentId, 'Reference must be at least 3 characters' AS Message;
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRAN;


-- Lock account row to prevent race conditions
        SELECT
            @Balance      = a.Balance,
            @AcctCurrency = a.Currency,
            @AcctStatus   = a.Status
        FROM dbo.Accounts AS a WITH (UPDLOCK, ROWLOCK)
        WHERE a.AccountId = @FromAccountId;

        IF @Balance IS NULL
        BEGIN
            ROLLBACK;
            SELECT CAST(0 AS BIT) AS Success, NULL AS PaymentId, 'Account not found' AS Message;
            RETURN;
        END;

        IF @AcctStatus <> 'Active'
        BEGIN
            ROLLBACK;
            SELECT CAST(0 AS BIT) AS Success, NULL AS PaymentId, 'Account is not active' AS Message;
            RETURN;
        END;

        IF @AcctCurrency <> @Currency
        BEGIN
            ROLLBACK;
            SELECT CAST(0 AS BIT) AS Success, NULL AS PaymentId, 'Currency mismatch' AS Message;
            RETURN;
        END;


-- Insufficient funds: record failed attempt and commit
        IF @Balance < @Amount
        BEGIN
            INSERT INTO dbo.Payments
                (FromAccountId, Amount, Currency, Reference, Status, FailureReason, UpdatedAt)
            VALUES
                (@FromAccountId, @Amount, @Currency, @Reference, 'Failed', 'Insufficient funds', SYSUTCDATETIME());

            SET @PaymentId = SCOPE_IDENTITY();

            COMMIT;

            SELECT CAST(0 AS BIT) AS Success, @PaymentId AS PaymentId, 'Insufficient funds' AS Message;
            RETURN;
        END;


-- Deduct balance
        UPDATE dbo.Accounts
        SET Balance = Balance - @Amount
        WHERE AccountId = @FromAccountId;

        -- Record successful payment
        INSERT INTO dbo.Payments
            (FromAccountId, Amount, Currency, Reference, Status, UpdatedAt)
        VALUES
            (@FromAccountId, @Amount, @Currency, @Reference, 'Successful', SYSUTCDATETIME());

        SET @PaymentId = SCOPE_IDENTITY();

        COMMIT;

        SELECT CAST(1 AS BIT) AS Success, @PaymentId AS PaymentId, 'Payment processed successfully' AS Message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;

        SELECT CAST(0 AS BIT) AS Success, NULL AS PaymentId, ERROR_MESSAGE() AS Message;
    END CATCH;
END;
GO


/*==========================================================
  Trigger: dbo.trg_Payments_StatusAudit
  - Writes to AuditLog when Payment.Status changes
==========================================================*/

IF OBJECT_ID('dbo.trg_Payments_Audit', 'TR') IS NOT NULL
    DROP TRIGGER dbo.trg_Payments_Audit;
GO

--Trigger
CREATE TRIGGER dbo.trg_Payments_Audit
ON dbo.Payments
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    /* Log new payments (INSERT) */
    INSERT INTO dbo.AuditLog (EntityType, EntityId, Action, OldValue, NewValue)
    SELECT
        'Payment',
        CAST(i.PaymentId AS NVARCHAR(50)),
        'Created',
        NULL,
        i.Status
    FROM inserted i
    LEFT JOIN deleted d ON d.PaymentId = i.PaymentId
    WHERE d.PaymentId IS NULL;

    /* Log status changes (UPDATE) */
    INSERT INTO dbo.AuditLog (EntityType, EntityId, Action, OldValue, NewValue)
    SELECT
        'Payment',
        CAST(i.PaymentId AS NVARCHAR(50)),
        'StatusChanged',
        d.Status,
        i.Status
    FROM inserted i
    INNER JOIN deleted d ON d.PaymentId = i.PaymentId
    WHERE ISNULL(d.Status,'') <> ISNULL(i.Status,'');
END;
GO


SELECT name FROM sys.procedures WHERE name = 'ProcessPayment';
SELECT name FROM sys.triggers WHERE name = 'trg_Payments_StatusAudit';
GO