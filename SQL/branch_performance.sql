/* =============================================================
   Banking Analytics System - Horizon National Bank
   Script: branch_performance.sql
   Purpose: Rank and compare branch performance across deposits,
            loans, and customer growth for Branch Operations.
   Source Tables: Branches, Customers, Accounts, Loans
   Author: Business Analyst, Analytics & Reporting Team
   ============================================================= */

-- 1. Branch scorecard: deposits, loans, customers, staffing
CREATE OR REPLACE VIEW vw_branch_scorecard AS
SELECT
    b.branch_id,
    b.branch_name,
    b.city,
    b.state,
    b.region,
    b.branch_type,
    b.total_employees,
    COALESCE(cust.customer_count, 0)      AS customer_count,
    COALESCE(acc.active_accounts, 0)      AS active_accounts,
    COALESCE(acc.total_deposit_inr, 0)    AS total_deposit_inr,
    COALESCE(ln.total_loans_disbursed, 0) AS total_loans_disbursed,
    COALESCE(ln.total_loan_outstanding_inr, 0) AS total_loan_outstanding_inr,
    CASE WHEN b.total_employees > 0
         THEN ROUND(COALESCE(acc.total_deposit_inr, 0) / b.total_employees, 2)
         ELSE 0 END AS deposit_per_employee_inr
FROM Branches b
LEFT JOIN (
    SELECT branch_id, COUNT(*) AS customer_count
    FROM Customers
    GROUP BY branch_id
) cust ON cust.branch_id = b.branch_id
LEFT JOIN (
    SELECT branch_id,
           COUNT(*) AS active_accounts,
           SUM(balance_inr) AS total_deposit_inr
    FROM Accounts
    WHERE account_status = 'Active'
    GROUP BY branch_id
) acc ON acc.branch_id = b.branch_id
LEFT JOIN (
    SELECT branch_id,
           COUNT(*) AS total_loans_disbursed,
           SUM(outstanding_amount_inr) AS total_loan_outstanding_inr
    FROM Loans
    GROUP BY branch_id
) ln ON ln.branch_id = b.branch_id;


-- 2. Top 10 branches by total deposit balance
SELECT branch_id, branch_name, region, total_deposit_inr
FROM vw_branch_scorecard
ORDER BY total_deposit_inr DESC
LIMIT 10;


-- 3. Branch ranking within each region (deposit balance)
SELECT
    branch_id,
    branch_name,
    region,
    total_deposit_inr,
    RANK() OVER (PARTITION BY region ORDER BY total_deposit_inr DESC) AS rank_in_region
FROM vw_branch_scorecard
ORDER BY region, rank_in_region;


-- 4. Regional roll-up summary
SELECT
    region,
    COUNT(*) AS branch_count,
    SUM(customer_count) AS total_customers,
    SUM(total_deposit_inr) AS total_deposit_inr,
    SUM(total_loan_outstanding_inr) AS total_loan_outstanding_inr
FROM vw_branch_scorecard
GROUP BY region
ORDER BY total_deposit_inr DESC;


-- 5. Branch productivity (deposit balance per employee)
SELECT
    branch_id,
    branch_name,
    total_employees,
    total_deposit_inr,
    deposit_per_employee_inr
FROM vw_branch_scorecard
ORDER BY deposit_per_employee_inr DESC;


-- 6. Underperforming branches (below regional average deposit balance)
WITH regional_avg AS (
    SELECT region, AVG(total_deposit_inr) AS avg_deposit_inr
    FROM vw_branch_scorecard
    GROUP BY region
)
SELECT
    v.branch_id,
    v.branch_name,
    v.region,
    v.total_deposit_inr,
    r.avg_deposit_inr
FROM vw_branch_scorecard v
JOIN regional_avg r ON r.region = v.region
WHERE v.total_deposit_inr < r.avg_deposit_inr
ORDER BY v.region, v.total_deposit_inr;
