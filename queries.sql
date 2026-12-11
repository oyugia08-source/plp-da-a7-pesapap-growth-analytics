
-- VALIDATION QUERY
-- Business question: How many transactions occurred before their users registered?

SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END)
        AS invalid_transactions,
    ROUND(
        100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END)
        / COUNT(*), 2
    ) AS invalid_percentage
FROM transactions t
JOIN users u ON t.user_id = u.user_id;


-- QUESTION A
-- Business question: Which acquisition channels generate the most registered users?

SELECT
    acquisition_channel,
    COUNT(user_id) AS total_users
FROM users
GROUP BY acquisition_channel
ORDER BY total_users DESC;


-- QUESTION B
-- Business question: Which counties contribute the highest number of users?

SELECT
    county,
    COUNT(user_id) AS total_users
FROM users
GROUP BY county
ORDER BY total_users DESC;


-- QUESTION C
-- Business question: How does user registration change monthly?

SELECT
    STRFTIME('%Y-%m', signup_date) AS signup_month,
    COUNT(user_id) AS new_users
FROM users
GROUP BY signup_month
ORDER BY signup_month;


-- QUESTION D
-- Business question: Which products generate the highest transaction volume and value?

SELECT
    product,
    COUNT(txn_id) AS total_transactions,
    ROUND(SUM(amount), 2) AS total_transaction_value,
    ROUND(AVG(amount), 2) AS average_transaction_value
FROM transactions
GROUP BY product
ORDER BY total_transaction_value DESC;


-- QUESTION E
-- Business question: What is the overall transaction performance?

SELECT
    COUNT(txn_id) AS total_transactions,
    COUNT(DISTINCT user_id) AS transacting_users,
    ROUND(SUM(amount), 2) AS total_transaction_value,
    ROUND(AVG(amount), 2) AS average_transaction_value
FROM transactions;


-- QUESTION F
-- Business question: How many distinct active users transact each month?

SELECT
    STRFTIME('%Y-%m', txn_date) AS transaction_month,
    COUNT(DISTINCT user_id) AS monthly_active_users,
    COUNT(txn_id) AS total_transactions,
    ROUND(SUM(amount), 2) AS transaction_value
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY transaction_month
ORDER BY transaction_month;


-- QUESTION G
-- Business question: How does monthly transaction value change compared with the previous month?

WITH monthly_performance AS (
    SELECT
        STRFTIME('%Y-%m', t.txn_date) AS transaction_month,
        SUM(t.amount) AS transaction_value
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY STRFTIME('%Y-%m', t.txn_date)
),

monthly_comparison AS (
    SELECT
        transaction_month,
        transaction_value,
        LAG(transaction_value) OVER (
            ORDER BY transaction_month
        ) AS previous_month_value
    FROM monthly_performance
)

SELECT
    transaction_month,
    ROUND(transaction_value, 2) AS transaction_value,
    ROUND(previous_month_value, 2) AS previous_month_value,
    CASE
        WHEN previous_month_value IS NULL THEN 'No Previous Month'
        WHEN transaction_value > previous_month_value THEN 'Growth'
        WHEN transaction_value < previous_month_value THEN 'Decline'
        ELSE 'No Change'
    END AS growth_status,
    ROUND(
        100.0 * (transaction_value - previous_month_value)
        / NULLIF(previous_month_value, 0), 2
    ) AS percentage_change
FROM monthly_comparison
ORDER BY transaction_month;


-- QUESTION H
-- Business question: How does monthly customer acquisition and activation evolve?

WITH monthly_acquisition AS (
    SELECT
        STRFTIME('%Y-%m', signup_date) AS signup_month,
        COUNT(user_id) AS acquired_users
    FROM users
    GROUP BY signup_month
),

monthly_activation AS (
    SELECT
        STRFTIME('%Y-%m', u.signup_date) AS signup_month,
        COUNT(DISTINCT u.user_id) AS activated_users
    FROM users u
    JOIN transactions t ON u.user_id = t.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY STRFTIME('%Y-%m', u.signup_date)
),

monthly_growth AS (
    SELECT
        a.signup_month,
        a.acquired_users,
        COALESCE(b.activated_users, 0) AS activated_users,
        LAG(a.acquired_users) OVER (
            ORDER BY a.signup_month
        ) AS previous_acquisitions
    FROM monthly_acquisition a
    LEFT JOIN monthly_activation b
        ON a.signup_month = b.signup_month
)

SELECT
    signup_month,
    acquired_users,
    activated_users,
    ROUND(
        100.0 * activated_users / NULLIF(acquired_users, 0), 2
    ) AS activation_rate,
    CASE
        WHEN previous_acquisitions IS NULL THEN 'No Previous Month'
        WHEN acquired_users > previous_acquisitions THEN 'Acquisition Growth'
        WHEN acquired_users < previous_acquisitions THEN 'Acquisition Decline'
        ELSE 'Acquisition Stable'
    END AS acquisition_trend
FROM monthly_growth
ORDER BY signup_month;
