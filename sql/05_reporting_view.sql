
-- Business Task 03 – Monthly Bank Balance Reporting View
-- Purpose: Reconstruct monthly closing balances for individual bank accounts.
-- Source: PostgreSQL / treasury_analytics
--
-- Calculation:
-- Monthly Closing Balance = Opening Balance + Cumulative Net Cash Flow
--
-- Each row represents one bank account and one reporting month.

CREATE SCHEMA IF NOT EXISTS reporting;

CREATE OR REPLACE VIEW reporting.monthly_bank_balances AS

WITH monthly_net_cash_flow AS (

    -- Aggregate transactions by bank account and month.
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

    -- Calculate cumulative cash flow for each bank account.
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

    ob.opening_balance + ccf.cumulative_net_cash_flow
        AS monthly_closing_balance

FROM cumulative_cash_flow ccf

JOIN staging.opening_balances ob
    ON ccf.account_id = ob.account_id

JOIN staging.bank_accounts ba
    ON ccf.account_id = ba.account_id;
