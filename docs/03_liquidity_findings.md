# Business Task 03 – Liquidity & Bank Balance Analysis

## 1. Business Objective

The objective of this analysis is to evaluate historical liquidity positions across individual bank accounts using opening balances and recorded bank transactions.

The analysis focuses on:

- Validating opening balance records.
- Calculating incoming, outgoing, and net cash flows.
- Reconstructing monthly closing bank balances.
- Identifying accounts with negative month-end balances.
- Assessing the frequency and magnitude of negative balances.
- Reconciling calculated monthly balances against full-period closing balances.

The analysis uses synthetic treasury data representing a global manufacturing group.

## 2. Data Sources

The analysis was performed using PostgreSQL and the following tables:

| Table | Description |
|---|---|
| `staging.bank_transactions` | Individual bank transactions, including dates, amounts, currencies, and account identifiers |
| `staging.bank_accounts` | Bank account information, including account currency |
| `staging.opening_balances` | Opening balances for individual bank accounts |

**Reporting period:** January 2024 – September 2026  
**Bank accounts:** 16  
**Transactions:** 60,000  
**Currencies:** CZK, EUR, USD, PLN

All monetary calculations are performed in the original account currencies.

## 3. Methodology

### 3.1 Opening Balance Validation (03.A)

Opening balance records were reviewed to verify data completeness and consistency.

Validation checks included:

- Number of opening balance records.
- Opening balance dates.
- Missing opening balances.
- Duplicate opening balance records.

**Results:**

- All 16 bank accounts have an opening balance.
- All opening balances are dated January 1, 2024.
- No missing opening balance records were identified.
- No duplicate opening balance assignments were detected.

These checks support the use of opening balances in subsequent liquidity calculations.

### 3.2 Net Cash Flow by Bank Account (03.B)

Cash flows were aggregated separately for each bank account and currency.

The following measures were calculated:

- **Incoming Cash Flow:** Sum of positive transaction amounts.
- **Outgoing Cash Flow:** Sum of negative transaction amounts.
- **Net Cash Flow:** Sum of all incoming and outgoing transactions.

Outgoing transactions are represented as negative values.

### 3.3 Closing Bank Balance Calculation (03.C)

Closing balances were calculated by combining opening balances with net cash flows over the reporting period.

**Formula:**

`Closing Balance = Opening Balance + Net Cash Flow`

This calculation provides the estimated closing position for each bank account at the end of the reporting period.

### 3.4 Historical Monthly Balance Development (03.D)

Monthly bank balances were reconstructed using SQL Common Table Expressions (CTEs) and window functions.

The calculation consists of three steps:

1. Aggregate transactions by bank account and month.
2. Calculate cumulative net cash flow using `SUM() OVER (PARTITION BY account_id ORDER BY month)`.
3. Add the opening balance to the cumulative net cash flow.

**Formula:**

`Monthly Closing Balance = Opening Balance + Cumulative Net Cash Flow`

This approach enables historical liquidity monitoring at the bank account level.

### 3.5 Liquidity Risk Assessment (03.E)

Accounts with negative calculated month-end balances were identified.

The following indicators were calculated for each affected account:

- First month with a negative closing balance.
- Number of months with negative closing balances.
- Lowest monthly closing balance.

SQL aggregation functions such as `MIN()` and `COUNT()` were used to produce the account-level results.

### 3.6 Closing Balance Reconciliation (03.F)

An additional reconciliation was performed to compare:

- The closing balance calculated from the final monthly cumulative cash flow.
- The closing balance calculated using the opening balance and all recorded transactions.

**Result:** No differences were identified at two-decimal precision among the matched accounts.

This confirms consistency between the two calculation methods.

## 4. Key Findings

### Finding 1 – Negative month-end balances occurred across all accounts

All 16 bank accounts experienced at least one negative calculated monthly closing balance during the reporting period.

This suggests a widespread pattern of negative cash positions within the synthetic dataset rather than an isolated issue affecting a single account.

### Finding 2 – Some accounts remained negative throughout the reporting period

Several accounts recorded negative month-end balances in all 33 analyzed months.

Examples include:

| Account ID | First Negative Month | Negative Months |
|---|---|---:|
| 2 | January 2024 | 33 |
| 3 | January 2024 | 33 |
| 6 | January 2024 | 33 |

These accounts would require additional investigation in a real treasury environment.

### Finding 3 – Account 1 experienced a gradual deterioration in liquidity

Account 1, denominated in CZK, initially maintained a positive calculated balance.

Its first negative month-end balance occurred in October 2024.

| Indicator | Result |
|---|---:|
| Opening balance | 12,107,896.55 CZK |
| First negative month | October 2024 |
| Negative months | 24 |
| Lowest monthly closing balance | -31,347,019.10 CZK |

The account's calculated balance declined progressively over the reporting period, indicating a sustained net cash outflow.

### Finding 4 – Negative balances differ significantly across accounts

Examples of the lowest calculated monthly closing balances include:

| Account ID | Currency | Lowest Monthly Balance |
|---|---|---:|
| 1 | CZK | -31,347,019.10 |
| 2 | EUR | -42,993,227.52 |
| 3 | USD | -44,091,930.51 |
| 6 | EUR | -46,986,053.87 |

These balances indicate substantial negative cash positions in the synthetic data.

However, balances denominated in different currencies cannot be compared directly without applying appropriate FX conversion rates.

## 5. Business Interpretation

The analysis demonstrates how historical bank transaction data can support treasury liquidity monitoring.

In a real business environment, treasury management could use these results to:

1. **Identify accounts requiring additional monitoring:** Prioritize accounts with persistent negative balances or significant cash shortfalls.
2. **Investigate cash outflow drivers:** Analyze outgoing transactions by category, legal entity, and bank account.
3. **Support liquidity planning:** Compare historical cash positions with expected payments and incoming funds.
4. **Review funding arrangements:** Assess whether negative balances are covered by authorized overdraft facilities or other funding sources.
5. **Improve management reporting:** Visualize monthly balance developments and liquidity indicators in Power BI.

Both the duration and magnitude of negative balances should be considered when evaluating liquidity exposure.

## 6. Limitations and Assumptions

The following limitations should be considered when interpreting the results:

- **Synthetic data:** The dataset does not represent actual corporate financial performance.
- **Negative balances:** Negative calculated balances do not automatically indicate insolvency or an actual inability to meet payment obligations.
- **Overdraft facilities:** Available credit limits and funding arrangements are not included.
- **Monthly granularity:** The analysis considers month-end balances rather than daily or intraday positions.
- **Opening balances:** The model assumes that opening balances represent the starting cash position before the analyzed transactions.
- **Missing months:** Months without recorded transactions are not generated automatically.
- **Currency differences:** Monetary amounts remain in their original currencies and should not be consolidated without FX conversion.
- **Cash flow forecasting:** The analysis is historical and does not include projected future cash flows.

These limitations should be addressed before adapting the methodology to production treasury reporting.

## 7. Conclusion

Business Task 03 successfully reconstructed historical monthly bank balances and identified accounts with negative month-end cash positions.

The analysis demonstrated the practical application of:

- SQL joins across multiple tables.
- Common Table Expressions (CTEs).
- Monthly aggregation using `DATE_TRUNC()`.
- Window functions using `SUM() OVER()`.
- Conditional filtering and aggregation.
- Financial reconciliation and data validation.

The results provide a foundation for a Power BI dashboard focused on cash flow trends, bank account balances, and liquidity monitoring.

## 8. Next Step – Power BI Dashboard

The next phase of the project will focus on developing interactive reporting in Power BI.

Planned reporting areas:

- Cash Flow Overview.
- Liquidity and Bank Balance Development.
- Cash Outflow Analysis.

The objective is to transform the SQL analysis into interactive visualizations that support treasury-related business decisions.

---

**Project:** Treasury & Cash Flow Analytics  
**Technology:** PostgreSQL, DBeaver, SQL, Power BI  
**Dataset:** Synthetic corporate treasury transactions  
**Related SQL file:** `sql/04_liquidity_analysis.sql`
