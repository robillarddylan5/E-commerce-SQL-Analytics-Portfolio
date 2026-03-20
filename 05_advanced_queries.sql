-- =====================================================
-- 05 | ADVANCED QUERIES  |  Window Functions & Segmentation
-- PURPOSE : Showcase advanced SQL for portfolio / recruiters
-- TOPICS  : CTEs, RFM, ranking, running totals, churn, pivots
-- =====================================================


-- =============================================================
-- A1. RUNNING TOTAL OF REVENUE (Cumulative Sales)
-- Shows mastery of window functions
-- =============================================================
WITH daily_rev AS (
    SELECT
        o.order_date::DATE                                           AS sale_date,
        ROUND(SUM(
            oi.quantity * oi.unit_price
            * (1 - oi.discount_pct / 100.0)
            * (1 - o.discount / 100.0)
        ), 2)                                                        AS daily_revenue
    FROM clean_orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_date::DATE
)
SELECT
    sale_date,
    daily_revenue,
    ROUND(SUM(daily_revenue) OVER (ORDER BY sale_date
                                   ROWS BETWEEN UNBOUNDED PRECEDING
                                   AND CURRENT ROW), 2)             AS cumulative_revenue,
    ROUND(AVG(daily_revenue) OVER (ORDER BY sale_date
                                   ROWS BETWEEN 6 PRECEDING
                                   AND CURRENT ROW), 2)             AS rolling_7d_avg
FROM daily_rev
ORDER BY sale_date;


-- =============================================================
-- A2. RFM CUSTOMER SEGMENTATION
-- Recency · Frequency · Monetary — the gold standard of CRM analytics
-- =============================================================
WITH rfm_raw AS (
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name         AS customer_name,
        -- Recency: days since last order (lower = better)
        (CURRENT_DATE - MAX(o.order_date)::DATE)   AS recency_days,
        -- Frequency: number of orders
        COUNT(DISTINCT o.order_id)                 AS frequency,
        -- Monetary: total spend
        ROUND(SUM(
            oi.quantity * oi.unit_price
            * (1 - oi.discount_pct / 100.0)
            * (1 - o.discount / 100.0)
        ), 2)                                      AS monetary
    FROM customers   c
    JOIN clean_orders o  ON c.customer_id = o.customer_id
    JOIN order_items oi  ON o.order_id    = oi.order_id
    GROUP BY c.customer_id, customer_name
),
rfm_scored AS (
    SELECT *,
        -- Score each dimension 1–4 using NTILE (4=best)
        NTILE(4) OVER (ORDER BY recency_days  DESC) AS r_score, -- fewer days = high score
        NTILE(4) OVER (ORDER BY frequency     ASC)  AS f_score,
        NTILE(4) OVER (ORDER BY monetary      ASC)  AS m_score
    FROM rfm_raw
)
SELECT
    customer_id,
    customer_name,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    (r_score + f_score + m_score)      AS rfm_total,
    CASE
        WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Champion'
        WHEN r_score >= 3 AND f_score >= 2                  THEN 'Loyal'
        WHEN r_score >= 3 AND f_score = 1                   THEN 'Promising'
        WHEN r_score  = 2                                   THEN 'At Risk'
        ELSE                                                     'Lost'
    END                                AS rfm_segment
FROM rfm_scored
ORDER BY rfm_total DESC;


-- =============================================================
-- A3. PRODUCT PERFORMANCE RANKING (with DENSE_RANK)
-- =============================================================
WITH product_sales AS (
    SELECT
        p.product_id,
        p.product_name,
        cat.category_name,
        SUM(oi.quantity)                                              AS units_sold,
        ROUND(SUM(
            oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)
        ), 2)                                                         AS revenue,
        COUNT(DISTINCT oi.order_id)                                   AS times_ordered
    FROM products    p
    JOIN categories  cat ON p.category_id  = cat.category_id
    JOIN order_items oi  ON p.product_id   = oi.product_id
    JOIN clean_orders o  ON oi.order_id    = o.order_id
    GROUP BY p.product_id, p.product_name, cat.category_name
)
SELECT
    product_id,
    product_name,
    category_name,
    units_sold,
    revenue,
    times_ordered,
    DENSE_RANK() OVER (ORDER BY revenue   DESC)  AS revenue_rank,
    DENSE_RANK() OVER (ORDER BY units_sold DESC) AS units_rank,
    -- Rank within category
    DENSE_RANK() OVER (
        PARTITION BY category_name
        ORDER BY revenue DESC
    )                                            AS rank_in_category
FROM product_sales
ORDER BY revenue_rank;


-- =============================================================
-- A4. MONTH-OVER-MONTH REVENUE CHANGE WITH LAG
-- =============================================================
WITH monthly AS (
    SELECT
        TO_CHAR(o.order_date, 'YYYY-MM')   AS month,
        ROUND(SUM(
            oi.quantity * oi.unit_price
            * (1 - oi.discount_pct / 100.0)
            * (1 - o.discount / 100.0)
        ), 2)                              AS revenue
    FROM clean_orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY TO_CHAR(o.order_date, 'YYYY-MM')
)
SELECT
    month,
    revenue,
    LAG(revenue, 1) OVER (ORDER BY month)  AS prev_month_revenue,
    revenue - LAG(revenue, 1) OVER (ORDER BY month)  AS abs_change,
    ROUND(
        100.0 * (revenue - LAG(revenue, 1) OVER (ORDER BY month))
              / NULLIF(LAG(revenue, 1) OVER (ORDER BY month), 0)
    , 1)                                   AS pct_change
FROM monthly
ORDER BY month;


-- =============================================================
-- A5. CUSTOMER CHURN DETECTION
-- A customer is "churned" if they haven't ordered in 90+ days
-- =============================================================
WITH last_activity AS (
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name  AS customer_name,
        c.email,
        MAX(o.order_date)::DATE              AS last_order_date,
        CURRENT_DATE - MAX(o.order_date)::DATE AS days_since_last_order
    FROM customers   c
    JOIN clean_orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, customer_name, c.email
)
SELECT
    customer_id,
    customer_name,
    email,
    last_order_date,
    days_since_last_order,
    CASE
        WHEN days_since_last_order <= 30  THEN 'Active'
        WHEN days_since_last_order <= 90  THEN 'At Risk'
        ELSE                                   'Churned'
    END AS activity_status
FROM last_activity
ORDER BY days_since_last_order DESC;


-- =============================================================
-- A6. PRODUCT AFFINITY (what is bought together?)
-- Self-join on order_items to find co-purchased product pairs
-- =============================================================
SELECT
    p1.product_name        AS product_a,
    p2.product_name        AS product_b,
    COUNT(*)               AS times_bought_together
FROM order_items oi1
JOIN order_items oi2 ON oi1.order_id   = oi2.order_id
                     AND oi1.product_id < oi2.product_id   -- avoid duplicates
JOIN products    p1  ON oi1.product_id  = p1.product_id
JOIN products    p2  ON oi2.product_id  = p2.product_id
GROUP BY p1.product_name, p2.product_name
HAVING COUNT(*) > 1
ORDER BY times_bought_together DESC
LIMIT 20;


-- =============================================================
-- A7. REVENUE PIVOT BY CATEGORY AND QUARTER
-- Demonstrates conditional aggregation as a pivot table
-- =============================================================
SELECT
    TO_CHAR(o.order_date, 'YYYY')            AS year,
    EXTRACT(QUARTER FROM o.order_date)       AS quarter,
    ROUND(SUM(CASE WHEN cat.category_name = 'Electronics'
        THEN oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0) ELSE 0 END), 2) AS electronics,
    ROUND(SUM(CASE WHEN cat.category_name = 'Clothing'
        THEN oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0) ELSE 0 END), 2) AS clothing,
    ROUND(SUM(CASE WHEN cat.category_name = 'Books'
        THEN oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0) ELSE 0 END), 2) AS books,
    ROUND(SUM(CASE WHEN cat.category_name = 'Home & Garden'
        THEN oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0) ELSE 0 END), 2) AS home_garden,
    ROUND(SUM(CASE WHEN cat.category_name = 'Sports'
        THEN oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0) ELSE 0 END), 2) AS sports,
    ROUND(SUM(CASE WHEN cat.category_name = 'Beauty'
        THEN oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0) ELSE 0 END), 2) AS beauty
FROM clean_orders o
JOIN order_items oi  ON o.order_id   = oi.order_id
JOIN products    p   ON oi.product_id = p.product_id
JOIN categories  cat ON p.category_id = cat.category_id
GROUP BY year, quarter
ORDER BY year, quarter;


-- =============================================================
-- A8. DISCOUNT IMPACT ANALYSIS
-- Does discounting actually drive more revenue?
-- =============================================================
SELECT
    CASE
        WHEN o.discount = 0          THEN '0% — Full price'
        WHEN o.discount BETWEEN 1  AND 10 THEN '1–10%'
        WHEN o.discount BETWEEN 11 AND 20 THEN '11–20%'
        ELSE                              '21%+'
    END                                           AS discount_band,
    COUNT(DISTINCT o.order_id)                    AS num_orders,
    ROUND(AVG(oi.quantity), 1)                    AS avg_items_per_order,
    ROUND(SUM(
        oi.quantity * oi.unit_price
        * (1 - oi.discount_pct / 100.0)
        * (1 - o.discount / 100.0)
    ), 2)                                         AS net_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price
            * (1 - oi.discount_pct / 100.0)
            * (1 - o.discount / 100.0))
        / COUNT(DISTINCT o.order_id)
    , 2)                                          AS avg_order_value
FROM clean_orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY discount_band
ORDER BY num_orders DESC;
