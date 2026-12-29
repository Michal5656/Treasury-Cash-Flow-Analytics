
# Treasury & Cash Flow Analytics

### SQL & Power BI Portfolio Project

An end-to-end data analytics project focused on corporate treasury operations, bank transactions, cash flow analysis, and liquidity monitoring.

The project demonstrates how raw financial transaction data can be transformed into meaningful business insights using PostgreSQL, SQL, and Power BI.

> **Project Status:** SQL Analysis Completed | Power BI Dashboard In Progress

---

## 1. Project Overview

This project simulates the treasury operations of a global manufacturing group.

The objective is to analyze bank transaction data, evaluate historical cash flows, reconstruct bank balances, and identify potential liquidity risks.

The analysis focuses on three main business areas:

1. **Data Quality** – Validate financial transaction data.
2. **Cash Flow Analysis** – Analyze cash inflows, outflows, and monthly trends.
3. **Liquidity Analysis** – Reconstruct bank balances and identify negative cash positions.

The next phase focuses on developing an interactive Power BI dashboard.

## 2. Dataset

The project uses a synthetic financial dataset designed to represent corporate treasury operations.

| Dataset Attribute | Value |
|---|---|
| Bank Transactions | 60,000 |
| Bank Accounts | 16 |
| Reporting Period | January 2024 – September 2026 |
| Currencies | CZK, EUR, USD, PLN |
| Database | PostgreSQL |
| Data Type | Synthetic corporate treasury data |

### Main Database Tables

- `staging.bank_transactions`
- `staging.bank_accounts`
- `staging.entities`
- `staging.transaction_categories`
- `staging.opening_balances`
- `staging.fx_rates`

The dataset includes transaction dates, currencies, transaction amounts, account identifiers, and other financial attributes used in treasury reporting.

## 3. Technologies & Skills

**Technologies:**
- PostgreSQL
- DBeaver
- SQL
- Power BI (in progress)
- GitHub

**SQL Skills Applied:**
- Data validation and quality checks
- Aggregations (`SUM`, `COUNT`, `MIN`)
- Filtering (`WHERE`, `HAVING`)
- Multiple table joins
- Common Table Expressions (CTEs)
- Window functions (`LAG`, `ROW_NUMBER`, `SUM OVER`)
- Date transformations (`DATE_TRUNC`, `EXTRACT`)
- Financial reconciliation

## 4. SQL Business Tasks

### Business Task 01 – Data Quality Analysis

**Objective:** Validate the integrity and completeness of transaction data before financial analysis.

**Key Findings:**
- 60,000 transactions analyzed.
- 561 transactions with missing category assignments.
- No duplicate transaction groups detected using the selected duplicate criteria.
- No zero-amount transactions identified.

**SQL:** [Data Quality Analysis](sql/02_data_quality.sql)

**Documentation:** [Data Quality Findings](docs/01_data_quality_findings.md)

### Business Task 02 – Cash Flow Analysis

**Objective:** Analyze monthly incoming, outgoing, and net cash flows across currencies and legal entities.

**Key Analyses:**
- Monthly net cash flow by currency
- Monthly incoming and outgoing cash flows
- Top 3 month-over-month cash flow declines
- Cash flow analysis by legal entity
- Join integrity validation

**Key Findings:**
- Negative net cash flow across all four currencies over the analyzed period.
- Significant month-over-month cash flow declines identified.
- All 60,000 transactions retained after joining bank accounts and legal entities.

**SQL:** [Monthly Cash Flow Analysis](sql/03_monthly_cash_flow.sql)

**Documentation:** [Cash Flow Findings](docs/02_monthly_cash_flow_findings.md)

### Business Task 03 – Liquidity & Bank Balance Analysis

**Objective:** Reconstruct historical monthly bank balances and identify accounts with negative cash positions.

**Key Analyses:**
- Opening balance validation
- Net cash flow by bank account
- Full-period closing balance calculation
- Historical monthly balance development
- Liquidity risk assessment
- Closing balance reconciliation

**Key Findings:**
- All 16 bank accounts have valid opening balance records.
- All accounts experienced at least one negative calculated month-end balance.
- Account 1 first recorded a negative month-end balance in October 2024.
- Several bank accounts had negative balances throughout all 33 analyzed months.
- No reconciliation differences were identified between the two closing balance calculation methods.

**SQL:** [Liquidity Analysis](sql/04_liquidity_analysis.sql)

**Documentation:** [Liquidity Findings](docs/03_liquidity_findings.md)

## 5. Business Insights

The SQL analysis highlights several treasury reporting considerations.

**Cash Flow Monitoring**

Historical cash flow trends can help identify periods of significant cash outflows and support further investigation of payment activity.

**Liquidity Monitoring**

Reconstructing monthly bank balances enables the identification of accounts with persistent negative calculated balances.

**Data Quality**

Validating transaction data and opening balances is essential before producing financial reports.

**Currency Considerations**

Financial amounts denominated in different currencies should not be consolidated without appropriate exchange rate conversion.

**Important:** The dataset is synthetic. Negative calculated balances do not automatically indicate corporate insolvency or actual funding shortages.

## 6. Power BI Dashboard (In Progress)

The next phase of the project will focus on interactive Power BI reporting.

### Planned Dashboard Pages

**Page 1 – Cash Flow Overview**
- Total cash inflows and outflows
- Monthly net cash flow trends
- Currency and entity filters
- Key financial KPIs

**Page 2 – Liquidity & Bank Balances**
- Historical monthly bank balances
- Negative balance monitoring
- Bank account comparison
- Liquidity development over time

**Page 3 – Cash Outflow Analysis**
- Outgoing payments by category
- Main cash outflow drivers
- Payment analysis by legal entity
- Bank account and currency breakdowns

Dashboard screenshots and the Power BI project file will be added after completion.

## 7. Repository Structure

```text
Treasury-Cash-Flow-Analytics/
│
├── README.md
│
├── sql/
│   ├── 02_data_quality.sql
│   ├── 03_monthly_cash_flow.sql
│   └── 04_liquidity_analysis.sql
│
└── docs/
    ├── 01_data_quality_findings.md
    ├── 02_monthly_cash_flow_findings.md
    └── 03_liquidity_findings.md
```

## 8. Project Development

The project follows a structured analytical workflow:

1. Define treasury-related business questions.
2. Prepare and validate the source data.
3. Analyze cash flow and liquidity using SQL.
4. Verify financial calculations and reconcile results.
5. Document findings and business implications.
6. Build interactive Power BI dashboards.

AI tools were used as learning and development support, including SQL troubleshooting, code review, and documentation assistance.

## 9. Power BI Dashboard

### 1. Cash Flow Overview

![Cash Flow Overview](powerbi/screenshots/Cash%20Flow%20Overview.png)

### 2. Liquidity & Bank Balances

![Liquidity & Bank Balances](powerbi/screenshots/Liquidity%20%26%20Bank%20Balances.png)

### 3. Cash Outflow Analysis

![Cash Outflow Analysis](powerbi/screenshots/Cash%20Outflow%20Analysis.png)

### Download Power BI Report

[Download the Power BI report](powerbi/Treasury_Cash_Flow_Analytics.pbix)

---

**Project:** Treasury & Cash Flow Analytics  
**Tools:** PostgreSQL | SQL | DBeaver | Power BI  
**Focus:** Treasury Reporting | Cash Flow | Liquidity | Data Analytics

