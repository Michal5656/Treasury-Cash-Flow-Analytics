-- reporting.monthly_bank_balances source

CREATE OR REPLACE VIEW reporting.monthly_bank_balances
AS WITH monthly_net_cash_flow AS (
         SELECT bt.account_id,
            date_trunc('month'::text, bt.booking_date::timestamp with time zone)::date AS month,
            sum(bt.amount) AS monthly_net_cash_flow
           FROM staging.bank_transactions bt
          GROUP BY bt.account_id, (date_trunc('month'::text, bt.booking_date::timestamp with time zone))
        ), cumulative_cash_flow AS (
         SELECT mcf.account_id,
            mcf.month,
            mcf.monthly_net_cash_flow,
            sum(mcf.monthly_net_cash_flow) OVER (PARTITION BY mcf.account_id ORDER BY mcf.month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_net_cash_flow
           FROM monthly_net_cash_flow mcf
        )
 SELECT ccf.account_id,
    ba.currency_code,
    ccf.month,
    ob.opening_balance,
    ccf.monthly_net_cash_flow,
    ccf.cumulative_net_cash_flow,
    ob.opening_balance + ccf.cumulative_net_cash_flow AS monthly_closing_balance
   FROM cumulative_cash_flow ccf
     JOIN staging.opening_balances ob ON ccf.account_id = ob.account_id
     JOIN staging.bank_accounts ba ON ccf.account_id = ba.account_id
  ORDER BY ccf.account_id, ccf.month;
