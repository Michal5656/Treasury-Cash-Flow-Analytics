

# Treasury & Cash Flow Analytics

### SQL & Power BI Portfolio Project

An end-to-end data analytics project focused on corporate treasury operations, bank transactions, cash flow analysis, and liquidity monitoring.

The project demonstrates how financial transaction data can be transformed into actionable business insights using PostgreSQL, SQL, and Power BI.

**Project Status: SQL Analysis Completed | Power BI Dashboard Completed**

---

## 1. Project Overview

This project simulates the treasury operations of a global manufacturing group.

The objective is to analyze bank transactions, monitor historical cash flows, reconstruct bank balances, and identify potential liquidity risks.

The project covers four analytical areas:

1. Data Quality Analysis
2. Monthly Cash Flow Analysis
3. Liquidity & Bank Balance Analysis
4. Interactive Power BI Reporting

The final deliverable is a three-page Power BI dashboard supported by documented SQL analyses.

---

## 2. Dataset

The project uses synthetic corporate treasury data.

| Dataset Attribute | Value |
|---|---|
| Bank Transactions | 60,000 |
| Bank Accounts | 16 |
| Legal Entities | 4 |
| Reporting Period | January 2024 – September 2026 |
| Currencies | CZK, EUR, USD, PLN |
| Database | PostgreSQL |
| Data Type | Synthetic financial data |

### Main Database Tables

- `staging.bank_transactions`
- `staging.bank_accounts`
- `staging.entities`
- `staging.transaction_categories`
- `staging.opening_balances`
- `staging.fx_rates`


### Reporting View

The project includes a dedicated PostgreSQL reporting view:

**[`reporting.monthly_bank_balances`](sql/05_reporting_view.sql)**

The view reconstructs historical month-end bank balances by combining opening balances with cumulative net cash flows.

**Calculation:**

Monthly Closing Balance = Opening Balance + Cumulative Net Cash Flow

The reporting view uses Common Table Expressions (CTEs) and SQL window functions to calculate:

- Monthly net cash flow by bank account
- Cumulative net cash flow using `SUM() OVER()`
- Historical monthly closing balances
- Currency-specific account balances

Each row represents one bank account and one reporting month.

The view serves as the primary data source for the **Liquidity & Bank Balances** Power BI dashboard.

## 3. Technologies & Skills

### Technologies

- PostgreSQL
- DBeaver
- SQL
- Power BI Desktop
- Power Query
- DAX
- GitHub

### SQL Skills

- Data quality validation
- Financial data aggregation
- Multi-table JOIN operations
- Common Table Expressions (CTEs)
- Window functions (`LAG`, `ROW_NUMBER`, `SUM OVER`)
- Date transformations
- Financial reconciliation
- SQL Views

### Power BI Skills

- Data modeling and relationships
- DAX measures
- Filter context and `CALCULATE`
- Calculated columns
- Date dimension
- Interactive slicers
- KPI cards and visualizations
- Conditional formatting
- Financial dashboard design

---

## 4. SQL Business Tasks

### Business Task 01 – Data Quality Analysis

**Objective:** Validate the integrity and completeness of transaction data before financial analysis.

**Key Findings:**

- 60,000 transactions analyzed.
- 561 transactions with missing category assignments.
- No duplicate transaction groups under the selected validation criteria.
- No zero-amount transactions identified.

**SQL:** [Data Quality Analysis](sql/02_data_quality.sql)

**Documentation:** [Data Quality Findings](docs/01_data_quality_findings.md)

### Business Task 02 – Monthly Cash Flow Analysis

**Objective:** Analyze monthly cash inflows, cash outflows, and net cash flow across currencies and legal entities.

**Key Analyses:**

- Monthly cash flow by currency
- Incoming and outgoing cash flows
- Month-over-month cash flow changes
- Top 3 monthly cash flow declines
- Cash flow by legal entity
- JOIN integrity validation

**Key Findings:**

- Negative cumulative net cash flow across all four currencies during the analyzed period.
- Several significant month-over-month declines were identified.
- All 60,000 transactions were retained after joining bank accounts and legal entities.

**SQL:** [Monthly Cash Flow Analysis](sql/03_monthly_cash_flow.sql)

**Documentation:** [Monthly Cash Flow Findings](docs/02_monthly_cash_flow_findings.md)

### Business Task 03 – Liquidity & Bank Balance Analysis

**Objective:** Reconstruct historical monthly bank balances and identify accounts with negative cash positions.

**Key Analyses:**

- Opening balance validation
- Net cash flow by bank account
- Full-period closing balance calculation
- Historical monthly balance development
- Negative balance identification
- Closing balance reconciliation

**Key Findings:**

- All 16 bank accounts have opening balance records.
- All accounts experienced at least one negative calculated month-end balance.
- Account 1 first recorded a negative month-end balance in October 2024.
- Some accounts had negative balances throughout the full reporting period.
- No reconciliation differences were identified between the two closing balance calculation methods.


**SQL:** [Liquidity Analysis](sql/04_liquidity_analysis.sql)

**Reporting View:** [Monthly Bank Balance Reporting View](sql/05_reporting_view.sql)

**Documentation:** [Liquidity Findings](docs/03_liquidity_findings.md)


---

## 5. Power BI Dashboard

The Power BI report consists of three interactive pages designed to support treasury monitoring and financial analysis.

### Page 1 – Cash Flow Overview

**Business Question:**

How do cash inflows, cash outflows, and net cash flow develop across reporting periods and legal entities?

**Dashboard Features:**

- Cash Inflow, Cash Outflow, and Net Cash Flow KPIs
- Monthly inflow versus outflow comparison
- Monthly net cash flow trend
- Cash flow comparison by legal entity
- Interactive currency, entity, and year filters

![Cash Flow Overview](powerbi/screenshots/Cash%20Flow%20Overview.png)

### Page 2 – Liquidity & Bank Balances

**Business Question:**

How do historical bank balances develop, and which bank accounts show potential liquidity risks?

**Dashboard Features:**

- Period Opening Balance
- Closing Balance
- Negative Accounts at Period End
- Lowest Monthly Balance
- Monthly Closing Balance Trend
- Closing Balance by Account
- Liquidity Risk Summary

The reporting page identifies the first negative month and the number of months with negative closing balances for individual bank accounts.

![Liquidity & Bank Balances](powerbi/screenshots/Liquidity%20%26%20Bank%20Balances.png)

### Page 3 – Cash Outflow Analysis

**Business Question:**

Which payment categories and legal entities contribute the most to cash outflows?

**Dashboard Features:**

- Total Cash Outflow
- Outgoing Transactions
- Largest Outgoing Payment
- Cash Outflow by Category
- Monthly Cash Outflow Trend
- Cash Outflow by Legal Entity
- Outflow Breakdown by Category and Entity

Transactions with missing category assignments are explicitly labeled `UNCATEGORIZED` rather than excluded from the analysis.

![Cash Outflow Analysis](powerbi/screenshots/Cash%20Outflow%20Analysis.png)

### Download Power BI Report

[Download Treasury Cash Flow Analytics (.pbix)](powerbi/Treasury_Cash_Flow_Analytics.pbix)

The report was developed using Power BI Desktop and an imported PostgreSQL dataset.

---

## 6. Business Insights

### Cash Flow Monitoring

Monthly cash flow reporting helps identify periods of increased spending, changes in cash flow performance, and differences between legal entities.

### Liquidity Monitoring

Historical bank balance reconstruction provides visibility into account-level cash positions and periods with negative calculated balances.

### Cash Outflow Drivers

Supplier payments represent the largest cash outflow category in the reviewed CZK reporting example.

The dashboard enables further analysis of spending by category, reporting period, legal entity, and bank account.

### Data Quality

Missing transaction categories were identified during SQL validation and retained in Power BI under the `UNCATEGORIZED` label.

### Currency Considerations

Financial amounts denominated in different currencies are analyzed separately. They should not be consolidated without appropriate exchange rate conversion.

**Important:** The dataset is synthetic. Negative calculated bank balances do not automatically indicate corporate insolvency or actual funding shortages.

---


## 7. Repository Structure

```text
Treasury-Cash-Flow-Analytics/
│
├── README.md
│
├── sql/
│   ├── 02_data_quality.sql
│   ├── 03_monthly_cash_flow.sql
│   ├── 04_liquidity_analysis.sql
│   └── 05_reporting_view.sql
│
├── docs/
│   ├── 01_data_quality_findings.md
│   ├── 02_monthly_cash_flow_findings.md
│   └── 03_liquidity_findings.md
│
└── powerbi/
    ├── Treasury_Cash_Flow_Analytics.pbix
    │
    └── screenshots/
        ├── Cash Flow Overview.png
        ├── Liquidity & Bank Balances.png
        └── Cash Outflow Analysis.png
```

## 8. Project Development Process

The project follows a structured analytical workflow:

1. Define treasury-related business questions.
2. Prepare and validate the source data.
3. Analyze cash flow and liquidity using SQL.
4. Create a reporting view for monthly bank balances.
5. Build the Power BI data model.
6. Develop DAX measures and interactive dashboards.
7. Validate selected financial results against SQL outputs.
8. Document findings and publish the project.

AI tools were used as learning and development support, including SQL troubleshooting, code review, Power BI guidance, and documentation assistance.

---

## 9. Project Limitations

- All financial records are synthetic and do not represent actual corporate transactions.
- Bank balances are reconstructed from opening balances and recorded transactions.
- Different currencies are not consolidated into a single reporting currency.
- The report is intended as an analytical portfolio demonstration rather than a production treasury management system.
- Reproducing the report's data refresh requires access to the underlying PostgreSQL database or an equivalent data source.

---

## 10. Project Outcome

The project combines practical treasury domain knowledge with SQL-based financial analysis and interactive Power BI reporting.

It demonstrates an end-to-end analytical workflow covering data validation, financial calculations, data modeling, dashboard development, and business interpretation.

**Focus:** Treasury Analytics | Cash Flow Reporting | Liquidity Monitoring | SQL | Power BI


