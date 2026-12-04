  /*
============================================================
PROJECT: TREASURY & CASH FLOW ANALYTICS
BUSINESS TASK 03: LIQUIDITY & BANK BALANCE ANALYSIS
============================================================

Purpose:
Validate opening balances, calculate account-level cash flows,
reconstruct monthly closing balances, and identify accounts
with negative calculated month-end balances.

Assumptions:
- Each account has exactly one opening balance record.
- Opening balances are dated 2024-01-01, before period movements.
- Amounts and opening balances are denominated in account currency.
- Monthly balances are calculated at month-end, not daily.
- Missing account-months are not generated automatically.
- Negative balances are analytical flags, not proof of insolvency.
*/

-- =========================================================
-- 03.A.1 - OPENING BALANCE REVIEW
-- Business question: What is the opening balance of each account?
-- =========================================================
SELECT
    ob.account_id,
    ob.balance_date,
    ob.opening_balance
FROM staging.opening_balances ob
ORDER BY ob.account_id;
-- =========================================================
-- 03.A.2 - OPENING BALANCE DATE VALIDATION
-- Business question: Are opening balances dated consistently?
-- =========================================================
SELECT
    ob.balance_date,
    COUNT(*) AS account_count
FROM staging.opening_balances ob
GROUP BY ob.balance_date
ORDER BY ob.balance_date;

-- =========================================================
-- 03.A.3 - OPENING BALANCE RECORD COUNT BY ACCOUNT
-- Business question: How many opening records exist per account?
-- =========================================================
SELECT
    ob.account_id,
    COUNT(*) AS opening_balance_count
FROM staging.opening_balances ob
GROUP BY ob.account_id
ORDER BY ob.account_id;

-- =========================================================
-- 03.A.4 - MISSING OPENING BALANCES
-- Business question: Which accounts have no opening balance?
-- Expected result: 0 rows.
-- =========================================================
SELECT
    ba.account_id,
    ba.bank_name,
    ob.opening_balance
FROM staging.bank_accounts ba
LEFT JOIN staging.opening_balances ob
    ON ba.account_id = ob.account_id
WHERE ob.account_id IS NULL
ORDER BY ba.account_id;

-- =========================================================
-- 03.A.5 - DUPLICATE OPENING BALANCES
-- Business question: Which accounts have multiple opening records?
-- Expected result: 0 rows.
-- =========================================================
SELECT
    ob.account_id,
    COUNT(*) AS opening_balance_count
FROM staging.opening_balances ob
GROUP BY ob.account_id
HAVING COUNT(*) > 1
ORDER BY ob.account_id;
-- =========================================================
-- 03.B - NET CASH FLOW BY BANK ACCOUNT
-- Business question: What are inflows, outflows and net cash flow
-- by account and currency over the full reporting period?
-- Note: Outgoing cash flow is shown as a negative amount.
-- =========================================================
SELECT
    bt.account_id,
    bt.currency_code,
    COUNT(*) AS transaction_count,
    SUM(bt.amount) FILTER (WHERE bt.amount > 0) AS incoming_cash_flow,
    SUM(bt.amount) FILTER (WHERE bt.amount < 0) AS outgoing_cash_flow,
    SUM(bt.amount) AS net_cash_flow
FROM staging.bank_transactions bt
GROUP BY bt.account_id, bt.currency_code
ORDER BY bt.account_id, bt.currency_code;

-- =========================================================
-- 03.C.1 - OPENING BALANCES WITH ACCOUNT CURRENCIES
-- Business question: What is each account's starting position?
-- =========================================================
SELECT
    ba.account_id,
    ba.currency_code,
    ob.opening_balance
FROM staging.bank_accounts ba
LEFT JOIN staging.opening_balances ob
    ON ba.account_id = ob.account_id
ORDER BY ba.account_id;

-- =========================================================
-- 03.C.2 - CLOSING BANK BALANCE FOR FULL REPORTING PERIOD
-- Formula: closing_balance = opening_balance + total net cash flow
-- =========================================================
WITH account_cash_flow AS (
    SELECT
        bt.account_id,
        SUM(bt.amount) AS net_cash_flow
    FROM staging.bank_transactions bt
    GROUP BY bt.account_id
)
SELECT
    ba.account_id,
    ba.currency_code,
    ob.opening_balance,
    acf.net_cash_flow,
    ob.opening_balance + acf.net_cash_flow AS closing_balance
FROM account_cash_flow acf
JOIN staging.opening_balances ob
    ON acf.account_id = ob.account_id
JOIN staging.bank_accounts ba
    ON acf.account_id = ba.account_id
ORDER BY ba.account_id;

-- =========================================================
-- 03.D.1 - MONTHLY NET CASH FLOW BY BANK ACCOUNT
-- Business question: What is net cash flow for each account/month?
-- =========================================================
SELECT
    bt.account_id,
    DATE_TRUNC('month', bt.booking_date)::date AS month,
    SUM(bt.amount) AS monthly_net_cash_flow
FROM staging.bank_transactions bt
GROUP BY
    bt.account_id,
    DATE_TRUNC('month', bt.booking_date)
ORDER BY bt.account_id, month;

-- =========================================================
-- 03.D.2 - CUMULATIVE MONTHLY NET CASH FLOW
-- Business question: How does net cash flow accumulate per account?
-- =========================================================
WITH monthly_net_cash_flow AS (
    SELECT
        bt.account_id,
        DATE_TRUNC('month', bt.booking_date)::date AS month,
        SUM(bt.amount) AS monthly_net_cash_flow
    FROM staging.bank_transactions bt
    GROUP BY
        bt.account_id,
        DATE_TRUNC('month', bt.booking_date)
)
SELECT
    mcf.account_id,
    mcf.month,
    mcf.monthly_net_cash_flow,
    SUM(mcf.monthly_net_cash_flow) OVER (
        PARTITION BY mcf.account_id
        ORDER BY mcf.month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_net_cash_flow
FROM monthly_net_cash_flow mcf
ORDER BY mcf.account_id, mcf.month;

   --=========================================================
-- 03.D.3 - MONTHLY CLOSING BANK BALANCE
-- Business question: What is each account's calculated month-end
-- balance, based on the opening balance and cumulative net flow?
-- Control: account 1, 2024-01-01 = 11,456,276.51 CZK.
-- =========================================================
WITH monthly_net_cash_flow AS (
    SELECT
        bt.account_id,
        DATE_TRUNC('month', bt.booking_date)::date AS month,
        SUM(bt.amount) AS monthly_net_cash_flow
    FROM staging.bank_transactions bt
    GROUP BY
        bt.account_id,
        DATE_TRUNC('month', bt.booking_date)
),
cumulative_cash_flow AS (
    SELECT
        mcf.account_id,
        mcf.month,
        mcf.monthly_net_cash_flow,
        SUM(mcf.monthly_net_cash_flow) OVER (
            PARTITION BY mcf.account_id
            ORDER BY mcf.month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_net_cash_flow
    FROM monthly_net_cash_flow mcf
)
SELECT
    ccf.account_id,
    ba.currency_code,
    ccf.month,
    ob.opening_balance,
    ccf.monthly_net_cash_flow,
    ccf.cumulative_net_cash_flow,
    ob.opening_balance + ccf.cumulative_net_cash_flow AS monthly_closing_balance
FROM cumulative_cash_flow ccf
JOIN staging.opening_balances ob
    ON ccf.account_id = ob.account_id
JOIN staging.bank_accounts ba
    ON ccf.account_id = ba.account_id
ORDER BY ccf.account_id, ccf.month;

-- =========================================================
-- 03.E - LIQUIDITY RISK ASSESSMENT
-- Business question: Which bank accounts had negative calculated
-- month-end balances, when did they first turn negative, how often
-- were they negative, and what was their lowest closing balance?
-- Accounts without negative month-end balances will not appear.
-- Monetary values must not be ranked across currencies directly.
-- =========================================================
WITH monthly_net_cash_flow AS (
    SELECT
        bt.account_id,
        DATE_TRUNC('month', bt.booking_date)::date AS month,
        SUM(bt.amount) AS monthly_net_cash_flow
    FROM staging.bank_transactions bt
    GROUP BY
        bt.account_id,
        DATE_TRUNC('month', bt.booking_date)
),
cumulative_cash_flow AS (
    SELECT
        mcf.account_id,
        mcf.month,
        SUM(mcf.monthly_net_cash_flow) OVER (
            PARTITION BY mcf.account_id
            ORDER BY mcf.month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_net_cash_flow
    FROM monthly_net_cash_flow mcf
),
monthly_balances AS (
    SELECT
        ccf.account_id,
        ba.currency_code,
        ccf.month,
        ob.opening_balance + ccf.cumulative_net_cash_flow AS monthly_closing_balance
    FROM cumulative_cash_flow ccf
    JOIN staging.opening_balances ob
        ON ccf.account_id = ob.account_id
    JOIN staging.bank_accounts ba
        ON ccf.account_id = ba.account_id
)
SELECT
    mb.account_id,
    mb.currency_code,
    MIN(mb.month) AS first_negative_month,
    COUNT(*) AS negative_months,
    MIN(mb.monthly_closing_balance) AS lowest_monthly_balance
FROM monthly_balances mb
WHERE mb.monthly_closing_balance < 0
GROUP BY mb.account_id, mb.currency_code
ORDER BY mb.account_id;

-- =========================================================
-- 03.F - OPTIONAL VALIDATION: FINAL MONTHLY VS TOTAL BALANCE
-- Expected result: 0 rows (no mismatches).
-- Checks that the final month-end calculation matches total
-- opening balance + all transactions for each account.
-- =========================================================
WITH monthly_net_cash_flow AS (
    SELECT
        bt.account_id,
        DATE_TRUNC('month', bt.booking_date)::date AS month,
        SUM(bt.amount) AS monthly_net_cash_flow
    FROM staging.bank_transactions bt
    GROUP BY
        bt.account_id,
        DATE_TRUNC('month', bt.booking_date)
),
monthly_closing_balances AS (
    SELECT
        mcf.account_id,
        mcf.month,
        ob.opening_balance + SUM(mcf.monthly_net_cash_flow) OVER (
            PARTITION BY mcf.account_id
            ORDER BY mcf.month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS monthly_closing_balance
    FROM monthly_net_cash_flow mcf
    JOIN staging.opening_balances ob
        ON mcf.account_id = ob.account_id
),
last_month AS (
    SELECT
        account_id,
        monthly_closing_balance,
        ROW_NUMBER() OVER (
            PARTITION BY account_id
            ORDER BY month DESC
        ) AS row_num
    FROM monthly_closing_balances
),
full_period AS (
    SELECT
        bt.account_id,
        ob.opening_balance + SUM(bt.amount) AS full_period_closing_balance
    FROM staging.bank_transactions bt
    JOIN staging.opening_balances ob
        ON bt.account_id = ob.account_id
    GROUP BY bt.account_id, ob.opening_balance
)
SELECT
    lm.account_id,
    lm.monthly_closing_balance,
    fp.full_period_closing_balance,
    ROUND(
        lm.monthly_closing_balance
        - fp.full_period_closing_balance, 2
    ) AS balance_difference
FROM last_month lm
JOIN full_period fp
    ON lm.account_id = fp.account_id
WHERE lm.row_num = 1
  AND ROUND(
      lm.monthly_closing_balance
   		- fp.full_period_closing_balance, 2
  ) <> 0
ORDER BY lm.account_id;