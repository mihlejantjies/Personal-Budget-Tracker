Create Database PersonalBudgetTracker;

-- 1. TABLE SETUP
DROP TABLE IF EXISTS transactions;

CREATE TABLE transactions (
    id          INT IDENTITY(1,1) PRIMARY KEY,
    title       VARCHAR(100)  NOT NULL,
    category    VARCHAR(50)   NOT NULL,
    amount      DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    entry_type  VARCHAR(7)    NOT NULL CHECK (entry_type IN ('income', 'expense')),
    entry_date  DATE          NOT NULL,
    notes       VARCHAR(255)  NULL
);

-- 2. SAMPLE DATA (includes mistakes on purpose)
INSERT INTO transactions (title, category, amount, entry_type, entry_date, notes) VALUES
('Part-time salary', 'Salary',        4500.00, 'income',  '2026-11-25', NULL),
('Allowance',        'Allowance',     1500.00, 'income',  '2026-11-01', NULL),
('Rent',             'Housing',       2800.00, 'expense', '2026-11-01', 'Recurring'),
('Wi-Fi',            'Utilities',      399.00, 'expense', '2026-11-03', 'Recurring'),
('Phone contract',   'Utilities',      249.00, 'expense', '2026-11-05', 'Recurring'),
('Groceries',        'Entertainment',  650.00, 'expense', '2026-11-07', NULL),             -- wrong category
('Textbook',         'Education',      520.00, 'expense', '2026-11-10', NULL),             -- wrong amount
('Taxi to campus',   'Transprot',       85.00, 'expense', '2026-11-12', NULL),             -- typo
('Movie night',      'Entertainment',  120.00, 'expense', '2026-11-14', NULL),
('Movie night',      'Entertainment',  120.00, 'expense', '2026-11-14', NULL),             -- duplicate
('TEST',             'Test',             1.00, 'expense', '2026-11-15', 'delete me'),      -- test row
('TEST 2',           'Test',             2.00, 'income',  '2026-11-15', 'delete me');      -- test row

SELECT * FROM transactions ORDER BY entry_date, id;

-- 3. UPDATE: preview with SELECT first, then change

-- 3a. Fix a mislabeled category
SELECT * FROM transactions WHERE title = 'Groceries';
UPDATE transactions SET category = 'Food' WHERE title = 'Groceries';

-- 3b. Fix a typo across every matching row
UPDATE transactions SET category = 'Transport' WHERE category = 'Transprot';

-- 3c. Receipt adjustment: the textbook actually cost R480
UPDATE transactions
SET amount = 480.00,
    notes  = 'Adjusted to match receipt'
WHERE title = 'Textbook' AND entry_date = '2026-11-10';

-- 3d. Mark November's recurring bills as paid
UPDATE transactions
SET notes = 'Recurring - PAID'
WHERE notes = 'Recurring'
  AND entry_type = 'expense'
  AND entry_date >= '2026-11-01' AND entry_date < '2026-12-01';

-- 4. DELETE: use a transaction so you can undo mistakes

-- 4a. Remove test rows
SELECT * FROM transactions WHERE category = 'Test';

BEGIN TRANSACTION;
DELETE FROM transactions WHERE category = 'Test';
COMMIT;      -- use ROLLBACK instead if the row count looks wrong (expected: 2)

-- 4b. Remove duplicates, keeping the oldest copy (lowest id)
SELECT title, amount, entry_date, COUNT(*) AS copies
FROM transactions
GROUP BY title, category, amount, entry_type, entry_date
HAVING COUNT(*) > 1;

BEGIN TRANSACTION;
DELETE FROM transactions
WHERE id NOT IN (
    SELECT MIN(id)
    FROM transactions
    GROUP BY title, category, amount, entry_type, entry_date
);
COMMIT;      -- expected: 1 row

-- 5. REPORTS

-- Money in, money out, balance
SELECT
    SUM(CASE WHEN entry_type = 'income'  THEN amount ELSE 0 END) AS total_income,
    SUM(CASE WHEN entry_type = 'expense' THEN amount ELSE 0 END) AS total_expenses,
    SUM(CASE WHEN entry_type = 'income'  THEN amount ELSE -amount END) AS balance
FROM transactions;

-- Spending by category
SELECT category, SUM(amount) AS total_spent
FROM transactions
WHERE entry_type = 'expense'
GROUP BY category
ORDER BY total_spent DESC;