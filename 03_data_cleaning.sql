-- =====================================================
-- 03 | DATA CLEANING  |  Audit, Fix & Validate
-- PURPOSE : Identify and resolve data quality issues
-- RUN AFTER: 02_seed_data.sql
-- =====================================================


-- =============================================================
-- SECTION 1: AUDIT — find problems before fixing them
-- Always inspect first, update second.
-- =============================================================

-- 1a. Check for NULL values in critical columns
SELECT
    'customers'              AS table_name,
    COUNT(*)                 AS total_rows,
    SUM(CASE WHEN first_name   IS NULL THEN 1 ELSE 0 END) AS null_first_name,
    SUM(CASE WHEN last_name    IS NULL THEN 1 ELSE 0 END) AS null_last_name,
    SUM(CASE WHEN email        IS NULL THEN 1 ELSE 0 END) AS null_email,
    SUM(CASE WHEN country_id   IS NULL THEN 1 ELSE 0 END) AS null_country
FROM customers

UNION ALL

SELECT
    'orders',
    COUNT(*),
    SUM(CASE WHEN customer_id     IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN order_date      IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN status          IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN payment_method  IS NULL THEN 1 ELSE 0 END)
FROM orders

UNION ALL

SELECT
    'order_items',
    COUNT(*),
    SUM(CASE WHEN order_id    IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN product_id  IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN quantity     IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN unit_price   IS NULL THEN 1 ELSE 0 END)
FROM order_items;


-- 1b. Duplicate email check in customers
SELECT
    email,
    COUNT(*) AS occurrences
FROM customers
GROUP BY email
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;


-- 1c. Orders with impossible dates (future dates or before company launched)
SELECT
    order_id,
    order_date,
    'Future date' AS issue
FROM orders
WHERE order_date > NOW()

UNION ALL

SELECT
    order_id,
    order_date,
    'Before launch (pre-2020)'
FROM orders
WHERE order_date < '2020-01-01';


-- 1d. Negative or zero prices / quantities
SELECT 'order_items — zero/negative unit_price' AS issue, COUNT(*) AS affected_rows
FROM order_items WHERE unit_price <= 0

UNION ALL

SELECT 'order_items — zero/negative quantity', COUNT(*)
FROM order_items WHERE quantity <= 0

UNION ALL

SELECT 'products — negative stock', COUNT(*)
FROM products WHERE stock_qty < 0

UNION ALL

SELECT 'products — negative price', COUNT(*)
FROM products WHERE unit_price < 0;


-- 1e. Orphaned order_items (no matching order)
SELECT oi.item_id, oi.order_id
FROM order_items oi
LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;


-- 1f. Orders from customers who don't exist
SELECT o.order_id, o.customer_id
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- 1g. Inconsistent text casing / trailing whitespace in emails
SELECT customer_id, email
FROM customers
WHERE email <> LOWER(TRIM(email));


-- 1h. Invalid discount range (must be 0–100)
SELECT order_id, discount
FROM orders
WHERE discount < 0 OR discount > 100;


-- =============================================================
-- SECTION 2: FIX — wrap each change in a transaction
-- =============================================================

-- 2a. Standardise all customer emails to lowercase + trimmed
    UPDATE customers
    SET email = LOWER(TRIM(email))
    WHERE email <> LOWER(TRIM(email));

    -- Verify
    SELECT COUNT(*) AS still_dirty
    FROM customers
    WHERE email <> LOWER(TRIM(email));


-- 2b. Replace NULL payment_method with 'unknown'
    UPDATE orders
    SET payment_method = 'unknown'
    WHERE payment_method IS NULL;


-- 2c. Replace NULL phone with placeholder (keeps column non-null where required)
    UPDATE customers
    SET phone = 'N/A'
    WHERE phone IS NULL;


-- 2d. Cap discount at 100 if somehow over (data entry error guard)
    UPDATE orders
    SET discount = 100
    WHERE discount > 100;

    UPDATE orders
    SET discount = 0
    WHERE discount < 0;


-- 2e. Remove exact duplicate order_items rows
--     (same order, product, quantity, and price — keep lowest item_id)
    DELETE FROM order_items
    WHERE item_id NOT IN (
        SELECT MIN(item_id)
        FROM order_items
        GROUP BY order_id, product_id, quantity, unit_price
    );


-- 2f. Soft-delete customers with duplicate emails
--     (keep the oldest account, deactivate the rest)
    UPDATE customers
    SET is_active = FALSE
    WHERE customer_id NOT IN (
        SELECT MIN(customer_id)
        FROM customers
        GROUP BY email
    )
    AND email IN (
        SELECT email
        FROM customers
        GROUP BY email
        HAVING COUNT(*) > 1
    );


-- 2g. Flag cancelled orders so they're excluded from revenue reports
--     (no data change needed — status column already tracks this;
--      this view makes exclusion explicit for analysts)
CREATE OR REPLACE VIEW clean_orders AS
SELECT *
FROM orders
WHERE status <> 'cancelled';


-- =============================================================
-- SECTION 3: POST-CLEAN VALIDATION
-- Run these after cleaning to confirm the dataset is healthy.
-- =============================================================

-- All counts should return 0
SELECT 'Null emails'            AS check_name, COUNT(*) AS issues FROM customers WHERE email IS NULL
UNION ALL
SELECT 'Null payment_method',   COUNT(*) FROM orders WHERE payment_method IS NULL
UNION ALL
SELECT 'Duplicate emails (active)', COUNT(*) FROM (
    SELECT email FROM customers WHERE is_active = TRUE GROUP BY email HAVING COUNT(*) > 1
) sub
UNION ALL
SELECT 'Negative prices',       COUNT(*) FROM order_items WHERE unit_price < 0
UNION ALL
SELECT 'Invalid discounts',     COUNT(*) FROM orders WHERE discount NOT BETWEEN 0 AND 100;