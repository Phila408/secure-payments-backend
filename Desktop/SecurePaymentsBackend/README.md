# Secure Payments Processing Backend (SQL Server & C#)

A simplified payments transaction engine demonstrating enterprise backend concepts: transactional integrity, concurrency control, and audit logging.

## What this project demonstrates
- Stored procedure–driven payment processing (`dbo.ProcessPayment`)
- ACID transactions (commit/rollback)
- Concurrency-safe balance deduction (row-level locking)
- Business rule validation (insufficient funds, frozen account, currency mismatch)
- Audit logging via triggers
- C# console client integration using `Microsoft.Data.SqlClient`

## Project structure
database/
01_create_db_and_tables.sql
02_procedures_and_triggers.sql
03_seed_and_tests.sql
04_manual_tests.sql

src/
PaymentsConsoleApp/


## How to run
1. Run `database/01_create_db_and_tables.sql`
2. Run `database/02_procedures_and_triggers.sql`
3. Run `database/03_seed_and_tests.sql`
4. Run the console app in Visual Studio (Ctrl + F5)
5. (Optional) Run `database/04_manual_tests.sql` for repeatable demo scenarios

## Tech
- SQL Server 2022 Express
- .NET Framework 4.7.2
- C#
- Microsoft.Data.SqlClient