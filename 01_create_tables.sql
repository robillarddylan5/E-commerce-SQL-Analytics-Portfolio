-- =====================================================
-- 01 | CREATE TABLES  |  E-Commerce Database Schema
-- PURPOSE : Define tables, constraints, and indexes
-- DATABASE: PostgreSQL 18+
-- =====================================================

-- Drop tables in reverse dependency order (safe re-run)
-- Drop view first, then tables in reverse dependency order
DROP VIEW IF EXISTS clean_orders;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS countries;

-- -------------------------------------------------------------
-- TABLE: countries
-- Lookup table for country names and regions
-- -------------------------------------------------------------
CREATE TABLE countries (
    country_id   SERIAL        PRIMARY KEY,
    country_name VARCHAR(100)  NOT NULL UNIQUE,
    region       VARCHAR(50)             -- e.g. 'Europe', 'North America'
);

-- -------------------------------------------------------------
-- TABLE: categories
-- Product categories (e.g. Electronics, Clothing, Books)
-- -------------------------------------------------------------
CREATE TABLE categories (
    category_id   SERIAL       PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description   TEXT
);

-- -------------------------------------------------------------
-- TABLE: customers
-- One row per registered customer
-- -------------------------------------------------------------
CREATE TABLE customers (
    customer_id    SERIAL        PRIMARY KEY,
    first_name     VARCHAR(50)   NOT NULL,
    last_name      VARCHAR(50)   NOT NULL,
    email          VARCHAR(150)  NOT NULL UNIQUE,
    phone          VARCHAR(20),
    country_id     INT           REFERENCES countries(country_id),
    city           VARCHAR(100),
    signup_date    DATE          NOT NULL DEFAULT CURRENT_DATE,
    is_active      BOOLEAN       NOT NULL DEFAULT TRUE
);

-- -------------------------------------------------------------
-- TABLE: products
-- One row per product SKU
-- -------------------------------------------------------------
CREATE TABLE products (
    product_id    SERIAL          PRIMARY KEY,
    product_name  VARCHAR(200)    NOT NULL,
    category_id   INT             REFERENCES categories(category_id),
    unit_price    NUMERIC(10, 2)  NOT NULL CHECK (unit_price >= 0),
    stock_qty     INT             NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
    is_available  BOOLEAN         NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMP       NOT NULL DEFAULT NOW()
);

-- -------------------------------------------------------------
-- TABLE: orders
-- One row per customer order (the "header")
-- -------------------------------------------------------------
CREATE TABLE orders (
    order_id      SERIAL        PRIMARY KEY,
    customer_id   INT           NOT NULL REFERENCES customers(customer_id),
    order_date    TIMESTAMP     NOT NULL DEFAULT NOW(),
    status        VARCHAR(20)   NOT NULL DEFAULT 'pending'
                                CHECK (status IN ('pending','processing',
                                                  'shipped','delivered','cancelled')),
    shipping_fee  NUMERIC(8, 2) NOT NULL DEFAULT 0.00 CHECK (shipping_fee >= 0),
    discount      NUMERIC(5, 2) NOT NULL DEFAULT 0.00
                                CHECK (discount BETWEEN 0 AND 100),  -- percentage
    payment_method VARCHAR(30)  CHECK (payment_method IN ('credit_card','debit_card',
                                                          'paypal','bank_transfer','cash'))
);

-- -------------------------------------------------------------
-- TABLE: order_items
-- One row per product line within an order
-- -------------------------------------------------------------
CREATE TABLE order_items (
    item_id      SERIAL         PRIMARY KEY,
    order_id     INT            NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id   INT            NOT NULL REFERENCES products(product_id),
    quantity     INT            NOT NULL CHECK (quantity > 0),
    unit_price   NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0), -- price at time of purchase
    discount_pct NUMERIC(5, 2)  NOT NULL DEFAULT 0.00
                                CHECK (discount_pct BETWEEN 0 AND 100)
);

-- =============================================================
-- COMPUTED / DERIVED COLUMNS EXPLANATION
-- 
-- line_total (per item):
--   quantity * unit_price * (1 - discount_pct / 100)
--
-- order_total (per order):
--   SUM(line_totals) * (1 - discount/100) + shipping_fee
--
-- These are calculated in queries rather than stored, keeping
-- the schema normalised and data consistent.
-- =============================================================


-- -------------------------------------------------------------
-- INDEXES — speed up the most common analytical joins & filters
-- -------------------------------------------------------------
CREATE INDEX idx_orders_customer   ON orders(customer_id);
CREATE INDEX idx_orders_date       ON orders(order_date);
CREATE INDEX idx_orders_status     ON orders(status);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_prod  ON order_items(product_id);
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_customers_country ON customers(country_id);
