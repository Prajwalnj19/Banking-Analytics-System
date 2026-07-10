/* =============================================================
   Banking Analytics System - Horizon National Bank
   Script: revenue_analysis.sql
   Purpose: Analyse deposit balances, loan interest exposure, and
            fee-based revenue proxies to support Finance reporting.
   Source Tables: Accounts, Loans, Cards, Transactions
   Author: Business Analyst, Analytics & Reporting Team
   ============================================================= */

-- 1. Total deposit balance by account type
SELECT
    account_type,
    COUNT(*) AS account_count,
    SUM(balance_inr) AS total_balance_inr,
    ROUND(AVG(balance_inr), 2) AS avg_balance_inr
FROM Accounts
WHERE account_status = 'Active'
GROUP BY account_type
ORDER BY total_balance_inr DESC;


-- 2. Estimated interest expense on deposits (proxy for cost of funds)
SELECT
    account_type,
    SUM(balance_inr) AS total_balance_inr,
    ROUND(SUM(balance_inr * interest_rate_pct / 100.0), 2) AS estimated_annual_interest_expense_inr
FROM Accounts
WHERE account_status = 'Active'
GROUP BY account_type;


-- 3. Loan interest income proxy by loan type
SELECT
    loan_type,
    COUNT(*) AS loan_count,
    SUM(outstanding_amount_inr) AS total_outstanding_inr,
    ROUND(AVG(interest_rate_pct), 2) AS avg_interest_rate_pct,
    ROUND(SUM(outstanding_amount_inr * interest_rate_pct / 100.0), 2) AS estimated_annual_interest_income_inr
FROM Loans
WHERE loan_status IN ('Active', 'Default', 'NPA')
GROUP BY loan_type
ORDER BY total_outstanding_inr DESC;


-- 4. Card fee revenue (annual fees on active credit cards)
SELECT
    card_network,
    COUNT(*) AS active_credit_cards,
    SUM(annual_fee_inr) AS total_annual_fee_revenue_inr
FROM Cards
WHERE card_type = 'Credit' AND card_status = 'Active'
GROUP BY card_network
ORDER BY total_annual_fee_revenue_inr DESC;


-- 5. Monthly deposit balance trend (based on account opening cohort)
SELECT
    DATE_TRUNC('month', account_open_date) AS open_month,
    account_type,
    SUM(balance_inr) AS balance_added_inr,
    COUNT(*) AS accounts_opened
FROM Accounts
GROUP BY DATE_TRUNC('month', account_open_date), account_type
ORDER BY open_month, account_type;


-- 6. Transaction value by channel (spend/flow analysis)
SELECT
    channel,
    COUNT(*) AS transaction_count,
    SUM(amount_inr) AS total_transaction_value_inr,
    ROUND(AVG(amount_inr), 2) AS avg_transaction_value_inr
FROM Transactions
GROUP BY channel
ORDER BY total_transaction_value_inr DESC;


-- 7. Combined revenue summary (deposits vs. loans vs. card fees) - executive view
SELECT
    'Deposit Interest Expense' AS revenue_line, -SUM(balance_inr * interest_rate_pct / 100.0) AS amount_inr
FROM Accounts WHERE account_status = 'Active'
UNION ALL
SELECT
    'Loan Interest Income', SUM(outstanding_amount_inr * interest_rate_pct / 100.0)
FROM Loans WHERE loan_status IN ('Active', 'Default', 'NPA')
UNION ALL
SELECT
    'Card Fee Revenue', SUM(annual_fee_inr)
FROM Cards WHERE card_type = 'Credit' AND card_status = 'Active';
