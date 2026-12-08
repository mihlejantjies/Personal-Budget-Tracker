# Personal-Budget-& -Expense -Tracker

A SQL Server (T-SQL) practice project that tracks money coming in and going out, with realistic edits and cleanups using `UPDATE` and `DELETE`.

## Files

| File | Description |
|---|---|
| `budget_tracker.sql` | Table setup, sample data, updates, deletes and reports |
| `README.md` | Project documentation |

## Requirements

- SQL Server 2016 or later (Express is fine)
- SQL Server Management Studio (SSMS) or another SQL client

## How to run

1. Open SSMS and connect to your server.
2. Create and select a database:
   ```sql
   CREATE DATABASE BudgetTracker;
   GO
   USE BudgetTracker;
   ```
3. Open `budget_tracker.sql`.
4. Highlight one section at a time and press **F5**.

> **Warning:** the script starts by dropping any existing `transactions` table. Running section 1 again deletes all its data.

## Table: `transactions`

| Column | Type | Rules | Purpose |
|---|---|---|---|
| `id` | `INT` | Primary key, auto-numbered | Unique identifier |
| `title` | `VARCHAR(100)` | Required | Short description |
| `category` | `VARCHAR(50)` | Required | Grouping, such as Food or Housing |
| `amount` | `DECIMAL(10,2)` | Required, greater than 0 | Value in rand |
| `entry_type` | `VARCHAR(7)` | `income` or `expense` | Direction of money |
| `entry_date` | `DATE` | Required | Transaction date |
| `notes` | `VARCHAR(255)` | Optional | Extra detail, including paid status |

## What the script does

| Section | Action | Rows affected |
|---|---|---|
| 1. Setup | Creates the table | - |
| 2. Sample data | Inserts entries, including deliberate mistakes | 12 |
| 3a. Update | Moves Groceries to the Food category | 1 |
| 3b. Update | Fixes the "Transprot" typo | 1 |
| 3c. Update | Changes the textbook from R520 to R480 | 1 |
| 3d. Update | Marks November's recurring bills as paid | 3 |
| 4a. Delete | Removes test rows | 2 |
| 4b. Delete | Removes the duplicate movie night | 1 |
| 5. Reports | Shows totals and spending by category | - |

## Expected results

After all sections have run, 9 rows remain.

| Total income | Total expenses | Balance |
|---|---|---|
| R6,000.00 | R4,783.00 | R1,217.00 |

| Category | Total spent |
|---|---|
| Housing | R2,800.00 |
| Food | R650.00 |
| Utilities | R648.00 |
| Education | R480.00 |
| Entertainment | R120.00 |
| Transport | R85.00 |

## Safe editing habits

- Run a `SELECT` with the same `WHERE` clause before an `UPDATE` or `DELETE`.
- Never leave out `WHERE` unless you mean to change every row.
- For deletes, run `BEGIN TRANSACTION` and the `DELETE` first, check the row count, then run `COMMIT` or `ROLLBACK`.
- Duplicates are rows with the same title, category, amount, type and date. The lowest `id` is kept. Check that matches are not two real purchases before deleting.

## Testing

The query logic and expected results were checked in SQLite, with the table definition adapted. The script has not yet been run on SQL Server.

## Possible improvements

- Add an `is_paid BIT` column instead of recording payment status in `notes`.
- Move categories into their own table with a foreign key to prevent typos.
- Add monthly budget limits and compare them with actual spending.
