-- =====================================================
-- 04 | BUSINESS ANALYSIS  |  Core KPI Queries
-- PURPOSE : Answer key business questions with SQL
-- RUN AFTER: 03_data_cleaning.sql
-- =====================================================


-- =============================================================
-- Q1. REVENUE TRENDS OVER TIME
-- =============================================================

-- 1a. Monthly revenue for the full year
--     Revenue = sum of (qty * price * (1 - item_discount)) * (1 - order_discount) + shipping
SELECT
    TO_CHAR(o.order_date, 'YYYY-MM')                                   AS month,
    COUNT(DISTINCT o.order_id)                                         AS total_orders,
    COUNT(DISTINCT o.customer_id)                                      AS unique_customers,
    ROUND(
        SUM(
            oi.quantity
            * oi.unit_price
            * (1 - oi.discount_pct / 100.0)
            * (1 - o.discount    / 100.0)
        ) + SUM(DISTINCT o.shipping_fee)                               -- add shipping once per order
    , 2)                                                               AS gross_revenue,
    ROUND(AVG(
        oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)
    ), 2)                                                              AS avg_item_value
FROM clean_orders o
JOIN order_items  oi ON o.order_id = oi.order_id
GROUP BY TO_CHAR(o.order_date, 'YYYY-MM')
ORDER BY month;


-- 1b. Quarter-over-quarter revenue with % growth
WITH quarterly AS (
    SELECT
        EXTRACT(YEAR  FROM o.order_date)    AS yr,
        EXTRACT(QUARTER FROM o.order_date)  AS qtr,
        ROUND(SUM(
            oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)
            * (1 - o.discount / 100.0)
        ), 2)                               AS revenue
    FROM clean_orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY yr, qtr
)
SELECT
    yr,
    qtr,
    revenue,
    LAG(revenue) OVER (ORDER BY yr, qtr)   AS prev_qtr_revenue,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY yr, qtr))
              / NULLIF(LAG(revenue) OVER (ORDER BY yr, qtr), 0)
    , 1)                                   AS pct_growth
FROM quarterly
ORDER BY yr, qtr;


-- =============================================================
-- Q2. TOP CUSTOMERS BY TOTAL SPENDING
-- =============================================================

SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name                        AS customer_name,
    c.email,
    co.country_name,
    COUNT(DISTINCT o.order_id)                                AS total_orders,
    ROUND(SUM(
        oi.quantity * oi.unit_price
        * (1 - oi.discount_pct / 100.0)
        * (1 - o.discount / 100.0)
    ), 2)                                                     AS total_spent,
    ROUND(AVG(
        oi.quantity * oi.unit_price
        * (1 - oi.discount_pct / 100.0)
        * (1 - o.discount / 100.0)
    ), 2)                                                     AS avg_order_value,
    MIN(o.order_date)::DATE                                   AS first_order_date,
    MAX(o.order_date)::DATE                                   AS last_order_date
FROM customers       c
JOIN clean_orders    o  ON c.customer_id = o.customer_id
JOIN order_items    oi  ON o.order_id    = oi.order_id
JOIN countries      co  ON c.country_id  = co.country_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email, co.country_name
ORDER BY total_spent DESC
LIMIT 10;


-- =============================================================
-- Q3. CUSTOMER RETENTION & REPEAT PURCHASES
-- =============================================================

-- 3a. One-time vs repeat customers
WITH order_counts AS (
    SELECT
        customer_id,
        COUNT(order_id) AS num_orders
    FROM clean_orders
    GROUP BY customer_id
)
SELECT
    CASE
        WHEN num_orders = 1 THEN 'One-time buyer'
        WHEN num_orders = 2 THEN 'Returning (2 orders)'
        ELSE                     'Loyal (3+ orders)'
    END                             AS customer_segment,
    COUNT(*)                        AS num_customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_total
FROM order_counts
GROUP BY customer_segment
ORDER BY num_customers DESC;


-- 3b. Monthly cohort retention — which signup month retains best?
--     Step 1: tag each customer with their cohort (first order month)
WITH first_orders AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(order_date)) AS cohort_month
    FROM clean_orders
    GROUP BY customer_id
),
-- Step 2: compute month number for each subsequent order
order_months AS (
    SELECT
        o.customer_id,
        f.cohort_month,
        DATE_TRUNC('month', o.order_date)           AS order_month,
        EXTRACT(YEAR  FROM AGE(
            DATE_TRUNC('month', o.order_date), f.cohort_month
        )) * 12
        + EXTRACT(MONTH FROM AGE(
            DATE_TRUNC('month', o.order_date), f.cohort_month
        ))                                          AS month_number
    FROM clean_orders  o
    JOIN first_orders  f ON o.customer_id = f.customer_id
)
SELECT
    TO_CHAR(cohort_month, 'YYYY-MM')  AS cohort,
    month_number,
    COUNT(DISTINCT customer_id)       AS active_customers
FROM order_months
GROUP BY cohort_month, month_number
ORDER BY cohort_month, month_number;


-- 3c. Days between first and second purchase (purchase cycle)
WITH ranked AS (
    SELECT
        customer_id,
        order_date,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS rn
    FROM clean_orders
)
SELECT
    r1.customer_id,
    r1.order_date::DATE                        AS first_purchase,
    r2.order_date::DATE                        AS second_purchase,
    EXTRACT(DAY FROM (r2.order_date - r1.order_date))::INT AS days_to_return
FROM ranked r1
JOIN ranked r2 ON r1.customer_id = r2.customer_id
              AND r1.rn = 1 AND r2.rn = 2
ORDER BY days_to_return;


-- =============================================================
-- Q4. AVERAGE ORDER VALUE (AOV)
-- =============================================================

-- 4a. Overall AOV
SELECT
    ROUND(
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)
                        * (1 - o.discount / 100.0))
        / COUNT(DISTINCT o.order_id)
    , 2) AS avg_order_value
FROM clean_orders o
JOIN order_items oi ON o.order_id = oi.order_id;


-- 4b. AOV by month (trend over time)
SELECT
    TO_CHAR(o.order_date, 'YYYY-MM')   AS month,
    COUNT(DISTINCT o.order_id)         AS orders,
    ROUND(
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)
                        * (1 - o.discount / 100.0))
        / COUNT(DISTINCT o.order_id)
    , 2)                               AS avg_order_value
FROM clean_orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY TO_CHAR(o.order_date, 'YYYY-MM')
ORDER BY month;


-- 4c. AOV by payment method
SELECT
    o.payment_method,
    COUNT(DISTINCT o.order_id)     AS total_orders,
    ROUND(
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)
                        * (1 - o.discount / 100.0))
        / COUNT(DISTINCT o.order_id)
    , 2)                           AS avg_order_value
FROM clean_orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.payment_method
ORDER BY avg_order_value DESC;


-- =============================================================
-- Q5. SALES BY COUNTRY
-- =============================================================

-- 5a. Revenue and order count per country
SELECT
    co.country_name,
    co.region,
    COUNT(DISTINCT o.order_id)                                            AS total_orders,
    COUNT(DISTINCT o.customer_id)                                         AS total_customers,
    ROUND(SUM(
        oi.quantity * oi.unit_price
        * (1 - oi.discount_pct / 100.0)
        * (1 - o.discount / 100.0)
    ), 2)                                                                  AS total_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price
            * (1 - oi.discount_pct / 100.0)
            * (1 - o.discount / 100.0))
        / COUNT(DISTINCT o.order_id)
    , 2)                                                                   AS avg_order_value
FROM countries   co
JOIN customers   c  ON co.country_id  = c.country_id
JOIN clean_orders o  ON c.customer_id = o.customer_id
JOIN order_items oi  ON o.order_id    = oi.order_id
GROUP BY co.country_name, co.region
ORDER BY total_revenue DESC;


-- 5b. Revenue share by region (%)
SELECT
    co.region,
    ROUND(SUM(
        oi.quantity * oi.unit_price
        * (1 - oi.discount_pct / 100.0)
        * (1 - o.discount / 100.0)
    ), 2)                                                        AS region_revenue,
    ROUND(100.0 * SUM(
        oi.quantity * oi.unit_price
        * (1 - oi.discount_pct / 100.0)
        * (1 - o.discount / 100.0)
    ) / SUM(SUM(
        oi.quantity * oi.unit_price
        * (1 - oi.discount_pct / 100.0)
        * (1 - o.discount / 100.0)
    )) OVER (), 1)                                               AS pct_of_total_revenue
FROM countries   co
JOIN customers   c  ON co.country_id  = c.country_id
JOIN clean_orders o  ON c.customer_id = o.customer_id
JOIN order_items oi  ON o.order_id    = oi.order_id
GROUP BY co.region
ORDER BY region_revenue DESC;