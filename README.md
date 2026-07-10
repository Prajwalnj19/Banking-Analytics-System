# 🏦 Banking Analytics System

An end-to-end business analytics project built for **Horizon National Bank**, covering data generation, SQL analysis, and a 5-page interactive **Power BI** dashboard suite. The project simulates a real-world enterprise analytics initiative — from business requirements documentation through to executive-ready reporting.

![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)
![SQL](https://img.shields.io/badge/SQL-Analysis-4479A1?logo=postgresql&logoColor=white)
![Status](https://img.shields.io/badge/Status-Complete-brightgreen)

---

## 📌 Project Overview

Horizon National Bank's business decisions were supported by fragmented, manually compiled spreadsheets — slow to produce and inconsistent across departments. This project consolidates customer, account, transaction, loan, card, and branch data into a governed analytics layer with a Power BI reporting suite on top, giving **Executive Management, Branch Operations, Risk & Compliance, and Marketing** a single, trusted, self-service view of the business.

**Business objectives addressed:**
- Single source of truth for customer, account, loan, card, and transaction data across all branches
- Faster monthly MIS reporting (manual → self-service dashboards)
- Data-driven identification of high-value customer segments for cross-sell and retention
- Branch-level performance visibility to support resource allocation

---

## 🧰 Tech Stack

| Layer | Tools |
|---|---|
| Data Generation | Python (synthetic banking data) |
| Data Storage | CSV (relational, star-schema style) |
| Querying & Analysis | SQL |
| Visualization | Power BI (Power Query, DAX, Data Modeling) |
| Documentation | BRD, FRD, User Stories, Stakeholder Requirements, KPI Definitions |

---

## 📂 Repository Structure

```
Banking-Analytics-System/
│
├── Data/                          # Synthetic banking datasets
│   ├── customers.csv              # 800 customers
│   ├── accounts.csv               # 845 accounts
│   ├── branches.csv               # 30 branches
│   ├── loans.csv                  # 600 loans
│   ├── cards.csv                  # 700 cards
│   └── transactions.csv           # 1,000 transactions
│
├── SQL/                           # Business analysis queries
│   ├── branch_performance.sql     # Branch scorecards, regional ranking, productivity
│   ├── customer_segmentation.sql  # Segment distribution, cross-sell, KYC, acquisition trend
│   └── revenue_analysis.sql       # Deposit/loan interest, card fees, channel revenue
│
├── Power BI/
│   ├── Banking_Analytics.pbix     # Full Power BI report file
│   ├── DAX_Measures.txt           # Core DAX measures used in the model
│   └── Data_Model.png             # Relationship / star-schema diagram
│
├── Dashboard Screenshots/         # Exported views of each report page
│   ├── Executive View.png
│   ├── Customer_Insights.png
│   ├── Branch_Analysis.png
│   ├── Loan_Analysis.png
│   └── Fraud_Indicators.png
│
└── Documents/                     # Professional project documentation
    ├── BRD.pdf                    # Business Requirements Document
    ├── FRD.pdf                    # Functional Requirements Document
    ├── User_Stories.pdf
    ├── Stakeholder_Requirements.pdf
    └── KPI_Definitions.pdf
```

---

## 🗃️ Data Model

Six related tables — **Customers, Accounts, Branches, Loans, Cards, and Transactions** — connected through `customer_id` and `branch_id`, forming a relational model that supports cross-functional analysis across the customer lifecycle.

![Data Model](<Power BI/Data_Model.png>)

---

## 🧮 SQL Analysis

Three analysis scripts, each built around a reusable view and business-question-driven queries:

- **`branch_performance.sql`** — branch scorecards (deposits, loans, customers, staffing), top-10 branches by deposits, regional ranking, regional roll-ups, deposit-per-employee productivity, and underperforming-branch detection.
- **`customer_segmentation.sql`** — segmentation view by value tier/age band/product holding, segment distribution, high-value cross-sell targeting (Premium/HNI customers without a credit card), monthly acquisition trend, and KYC completion rate.
- **`revenue_analysis.sql`** — deposit balances by account type, estimated interest expense, loan interest income by loan type, card fee revenue, monthly deposit trend, transaction value by channel, and a combined executive revenue summary.

## 📐 Key DAX Measures

```DAX
Total Customers = COUNT(customers[customer_id])
Total Accounts = COUNT(accounts[account_id])
Total Deposits = SUM(accounts[balance_inr])
Total Loans = SUM(loans[loan_amount_inr])
Total Transactions = COUNT(transactions[transaction_id])
Total Branches = COUNT(branches[branch_id])
```

---

## 📊 Power BI Dashboards

The `.pbix` report contains **5 pages**, each aimed at a specific stakeholder group defined in the BRD.

### 1. Executive View
Top-level KPIs (customers, accounts, deposits, loans, transactions, branches) with deposits by branch, loan mix by type, and transactions by channel — a single-glance summary for senior management.

![Executive View](<Dashboard Screenshots/Executive View.png>)

### 2. Customer Insights
Customer base broken down by gender, segment (Retail, Premium, HNI, Corporate), occupation, and age group — built to support Marketing's cross-sell and retention strategies.

![Customer Insights](<Dashboard Screenshots/Customer_Insights.png>)

### 3. Branch Analysis
Deposits and loans by branch, employee distribution by branch type, and branch-type mix (Urban, Semi-Urban, Rural, Metro) — supports resource allocation and branch performance reviews.

![Branch Analysis](<Dashboard Screenshots/Branch_Analysis.png>)

### 4. Loan Analysis
Loan portfolio by type and status, average interest rate by loan type, and outstanding amount by loan type — gives Risk & Credit teams visibility into portfolio composition and exposure.

![Loan Analysis](<Dashboard Screenshots/Loan_Analysis.png>)

### 5. Fraud Indicators
Fraud vs. non-fraud transaction split, fraud transactions by channel and merchant category, and fraud amount by channel — supports Risk & Compliance monitoring.

![Fraud Indicators](<Dashboard Screenshots/Fraud_Indicators.png>)

---

## 📄 Documentation

Professional project artifacts modeled on a real enterprise analytics delivery cycle, located in [`/Documents`](./Documents):

- **Business Requirements Document (BRD)** — business need, objectives, and scope
- **Functional Requirements Document (FRD)** — functional/data specifications
- **Stakeholder Requirements** — needs by department (Executive, Branch Ops, Risk & Compliance, Marketing)
- **User Stories** — feature requirements from an end-user perspective
- **KPI Definitions** — precise definitions and calculation logic for every reported metric

---

## 🚀 How to Use

1. Clone the repository
2. Open `Power BI/Banking_Analytics.pbix` in Power BI Desktop to explore the live report
3. Review `Data/` for the underlying synthetic datasets
4. Run the scripts in `SQL/` against the datasets to reproduce the analysis
5. Refer to `Documents/` for the full business and functional context behind the build

---

## 👤 Author

**Prajwal N J**
Business Analytics & Data Analytics Portfolio
🔗 [GitHub](https://github.com/Prajwalnj19) · [Portfolio](https://portfolio-site-phi-lemon.vercel.app)
