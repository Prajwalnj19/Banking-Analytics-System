/* =============================================================
   Banking Analytics System - Horizon National Bank
   Script: customer_segmentation.sql
   Purpose: Segment customers by value tier, product holding, and
            demographics to support Marketing and Relationship teams.
   Source Tables: Customers, Accounts, Loans, Cards
   Author: Business Analyst, Analytics & Reporting Team
   ============================================================= */

-- 1. Base customer segmentation view
-- Combines customer master data with account, loan, and card holding flags
CREATE OR REPLACE VIEW vw_customer_segmentation AS
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.gender,
    c.age,
    c.city,
    c.state,
    c.occupation,
    c.annual_income_inr,
    c.customer_segment,
    c.kyc_status,
    c.onboarding_date,
    c.branch_id,
    CASE
        WHEN c.age < 25 THEN '18-24'
        WHEN c.age BETWEEN 25 AND 34 THEN '25-34'
        WHEN c.age BETWEEN 35 AND 44 THEN '35-44'
        WHEN c.age BETWEEN 45 AND 59 THEN '45-59'
        ELSE '60+'
    END AS age_band,
    COALESCE(a.account_count, 0)   AS account_count,
    COALESCE(a.total_balance_inr, 0) AS total_balance_inr,
    COALESCE(l.active_loan_count, 0) AS active_loan_count,
    COALESCE(l.total_loan_outstanding_inr, 0) AS total_loan_outstanding_inr,
    COALESCE(cd.card_count, 0)     AS card_count,
    CASE WHEN COALESCE(cd.credit_card_count, 0) > 0 THEN 'Yes' ELSE 'No' END AS has_credit_card
FROM Customers c
LEFT JOIN (
    SELECT customer_id,
           COUNT(*) AS account_count,
           SUM(balance_inr) AS total_balance_inr
    FROM Accounts
    WHERE account_status = 'Active'
    GROUP BY customer_id
) a ON a.customer_id = c.customer_id
LEFT JOIN (
    SELECT customer_id,
           COUNT(*) AS active_loan_count,
           SUM(outstanding_amount_inr) AS total_loan_outstanding_inr
    FROM Loans
    WHERE loan_status IN ('Active', 'Default', 'NPA')
    GROUP BY customer_id
) l ON l.customer_id = c.customer_id
LEFT JOIN (
    SELECT customer_id,
           COUNT(*) AS card_count,
           SUM(CASE WHEN card_type = 'Credit' THEN 1 ELSE 0 END) AS credit_card_count
    FROM Cards
    WHERE card_status = 'Active'
    GROUP BY customer_id
) cd ON cd.customer_id = c.customer_id;


-- 2. Customer segment distribution (count and % share)
SELECT
    customer_segment,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_total
FROM Customers
GROUP BY customer_segment
ORDER BY customer_count DESC;


-- 3. High-value cross-sell opportunity list
-- High-income customers (Premium/HNI) with no active credit card
SELECT
    s.customer_id,
    s.first_name,
    s.last_name,
    s.customer_segment,
    s.annual_income_inr,
    s.city,
    s.branch_id
FROM vw_customer_segmentation s
WHERE s.customer_segment IN ('Premium', 'HNI')
  AND s.has_credit_card = 'No'
ORDER BY s.annual_income_inr DESC;


-- 4. Customer distribution by age band and segment (for dashboard matrix)
SELECT
    age_band,
    customer_segment,
    COUNT(*) AS customer_count
FROM vw_customer_segmentation
GROUP BY age_band, customer_segment
ORDER BY age_band, customer_segment;


-- 5. New customer acquisition trend (monthly)
SELECT
    DATE_TRUNC('month', onboarding_date) AS onboarding_month,
    COUNT(*) AS new_customers
FROM Customers
GROUP BY DATE_TRUNC('month', onboarding_date)
ORDER BY onboarding_month;


-- 6. KYC completion rate
SELECT
    ROUND(100.0 * SUM(CASE WHEN kyc_status = 'Verified' THEN 1 ELSE 0 END) / COUNT(*), 2) AS kyc_completion_pct
FROM Customers;
