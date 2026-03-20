-- =====================================================
-- 02 | SEED DATA  |  Sample Data for Testing & Demos
-- PURPOSE : Insert realistic sample records
-- RUN AFTER: 01_create_tables.sql
-- =====================================================

-- -------------------------------------------------------------
-- Countries
-- -------------------------------------------------------------
INSERT INTO countries (country_name, region) VALUES
    ('United States',   'North America'),
    ('United Kingdom',  'Europe'),
    ('Germany',         'Europe'),
    ('France',          'Europe'),
    ('Canada',          'North America'),
    ('Australia',       'Oceania'),
    ('Brazil',          'South America'),
    ('India',           'Asia'),
    ('Japan',           'Asia'),
    ('Mexico',          'North America');

-- -------------------------------------------------------------
-- Categories
-- -------------------------------------------------------------
INSERT INTO categories (category_name, description) VALUES
    ('Electronics',    'Gadgets, devices, and accessories'),
    ('Clothing',       'Apparel for all ages and genders'),
    ('Books',          'Physical and digital books'),
    ('Home & Garden',  'Furniture, tools, and garden supplies'),
    ('Sports',         'Equipment and sportswear'),
    ('Beauty',         'Skincare, makeup, and personal care');

-- -------------------------------------------------------------
-- Customers  (20 sample customers)
-- -------------------------------------------------------------
INSERT INTO customers (first_name, last_name, email, phone, country_id, city, signup_date) VALUES
    ('Alice',   'Johnson',  'alice.johnson@email.com',  '+1-555-0101', 1, 'New York',      '2022-01-15'),
    ('Bob',     'Smith',    'bob.smith@email.com',      '+1-555-0102', 1, 'Los Angeles',   '2022-02-20'),
    ('Clara',   'Müller',   'clara.muller@email.com',   '+49-555-0103',3, 'Berlin',        '2022-03-05'),
    ('David',   'Brown',    'david.brown@email.com',    '+44-555-0104', 2,'London',        '2022-03-18'),
    ('Emma',    'Dupont',   'emma.dupont@email.com',    '+33-555-0105', 4,'Paris',         '2022-04-22'),
    ('Frank',   'Wilson',   'frank.wilson@email.com',   '+1-555-0106',  5,'Toronto',      '2022-05-10'),
    ('Grace',   'Taylor',   'grace.taylor@email.com',   '+61-555-0107', 6,'Sydney',       '2022-06-01'),
    ('Henry',   'Anderson', 'henry.anderson@email.com', '+55-555-0108', 7,'São Paulo',    '2022-07-14'),
    ('Iris',    'Sharma',   'iris.sharma@email.com',    '+91-555-0109', 8,'Mumbai',       '2022-08-30'),
    ('James',   'Tanaka',   'james.tanaka@email.com',   '+81-555-0110', 9,'Tokyo',        '2022-09-12'),
    ('Karen',   'Martinez', 'karen.martinez@email.com', '+52-555-0111',10,'Mexico City',  '2022-10-05'),
    ('Liam',    'Garcia',   'liam.garcia@email.com',    '+1-555-0112',  1,'Chicago',      '2022-11-18'),
    ('Mia',     'Lee',      'mia.lee@email.com',        '+1-555-0113',  1,'Houston',      '2022-12-01'),
    ('Noah',    'Clark',    'noah.clark@email.com',     '+44-555-0114', 2,'Manchester',   '2023-01-09'),
    ('Olivia',  'Lewis',    'olivia.lewis@email.com',   '+61-555-0115', 6,'Melbourne',    '2023-02-14'),
    ('Peter',   'Walker',   'peter.walker@email.com',   '+1-555-0116',  5,'Vancouver',    '2023-03-22'),
    ('Quinn',   'Hall',     'quinn.hall@email.com',     '+49-555-0117', 3,'Munich',       '2023-04-07'),
    ('Rachel',  'Young',    'rachel.young@email.com',   '+33-555-0118', 4,'Lyon',         '2023-05-19'),
    ('Sam',     'King',     'sam.king@email.com',       '+1-555-0119',  1,'San Francisco','2023-06-30'),
    ('Tina',    'Scott',    'tina.scott@email.com',     '+81-555-0120', 9,'Osaka',        '2023-07-15');

-- -------------------------------------------------------------
-- Products  (18 sample products)
-- -------------------------------------------------------------
INSERT INTO products (product_name, category_id, unit_price, stock_qty) VALUES
    ('Wireless Bluetooth Headphones', 1,  79.99,  150),
    ('Smartphone 128GB',              1, 599.99,   80),
    ('Laptop 15-inch',                1, 999.99,   40),
    ('USB-C Charging Cable',          1,  12.99,  500),
    ('Men''s Running Shoes',          5,  89.99,  200),
    ('Women''s Yoga Pants',           2,  45.99,  300),
    ('Classic White T-Shirt',         2,  19.99,  600),
    ('Winter Jacket',                 2, 129.99,  100),
    ('Python Programming Book',       3,  34.99,  250),
    ('Data Science Handbook',         3,  39.99,  180),
    ('Novel: The Last Horizon',       3,  14.99,  400),
    ('Coffee Table (Oak)',            4, 249.99,   30),
    ('Garden Tool Set',               4,  59.99,  120),
    ('Scented Candle Set',            4,  24.99,  350),
    ('Moisturising Face Cream',       6,  29.99,  220),
    ('Vitamin C Serum',               6,  49.99,  180),
    ('Yoga Mat',                      5,  35.99,  260),
    ('Dumbbell Set 10kg',             5,  74.99,   90);

-- -------------------------------------------------------------
-- Orders & Order Items  (spanning Jan 2023 – Dec 2023)
-- Note: unit_price in order_items = price at time of purchase
-- -------------------------------------------------------------
INSERT INTO orders (customer_id, order_date, status, shipping_fee, discount, payment_method) VALUES
    ( 1, '2023-01-05 10:23:00', 'delivered',   5.99, 0,  'credit_card'),
    ( 2, '2023-01-18 14:05:00', 'delivered',   0.00, 10, 'paypal'),
    ( 3, '2023-02-02 09:41:00', 'delivered',   7.50, 0,  'credit_card'),
    ( 4, '2023-02-14 16:30:00', 'delivered',   5.99, 5,  'debit_card'),
    ( 5, '2023-03-01 11:00:00', 'delivered',   0.00, 0,  'credit_card'),
    ( 1, '2023-03-22 08:15:00', 'delivered',   5.99, 15, 'credit_card'),   -- repeat customer
    ( 6, '2023-04-10 13:45:00', 'delivered',   6.50, 0,  'bank_transfer'),
    ( 7, '2023-04-28 17:20:00', 'delivered',   8.00, 0,  'credit_card'),
    ( 8, '2023-05-09 10:55:00', 'delivered',   0.00, 0,  'paypal'),
    ( 9, '2023-05-21 15:10:00', 'delivered',   5.99, 10, 'credit_card'),
    (10, '2023-06-03 12:00:00', 'delivered',   5.99, 0,  'credit_card'),
    (11, '2023-06-17 09:30:00', 'cancelled',   0.00, 0,  'paypal'),
    (12, '2023-07-08 14:00:00', 'delivered',   5.99, 0,  'credit_card'),
    ( 2, '2023-07-25 16:45:00', 'delivered',   0.00, 20, 'paypal'),        -- repeat customer
    (13, '2023-08-04 11:20:00', 'delivered',   5.99, 0,  'debit_card'),
    (14, '2023-08-19 13:55:00', 'delivered',   7.50, 5,  'credit_card'),
    ( 3, '2023-09-06 10:10:00', 'delivered',   7.50, 0,  'credit_card'),   -- repeat customer
    (15, '2023-09-23 15:30:00', 'shipped',     8.00, 0,  'credit_card'),
    (16, '2023-10-12 09:45:00', 'delivered',   6.50, 0,  'bank_transfer'),
    ( 1, '2023-10-29 14:20:00', 'delivered',   5.99, 10, 'credit_card'),   -- repeat customer
    (17, '2023-11-05 11:35:00', 'delivered',   7.50, 0,  'credit_card'),
    (18, '2023-11-20 16:00:00', 'delivered',   0.00, 0,  'paypal'),
    ( 4, '2023-12-01 10:25:00', 'processing',  5.99, 15, 'debit_card'),    -- repeat customer
    (19, '2023-12-15 13:10:00', 'delivered',   5.99, 0,  'credit_card'),
    (20, '2023-12-28 17:50:00', 'delivered',   8.00, 0,  'credit_card');

INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount_pct) VALUES
    (1,  1,  1,  79.99, 0),
    (1,  4,  2,  12.99, 0),
    (2,  2,  1, 599.99, 0),
    (3,  5,  1,  89.99, 0),
    (3,  6,  1,  45.99, 0),
    (4,  3,  1, 999.99, 0),
    (5,  9,  2,  34.99, 0),
    (5, 10,  1,  39.99, 0),
    (6,  7,  3,  19.99, 0),
    (6, 17,  1,  35.99, 0),
    (7, 12,  1, 249.99, 0),
    (7, 14,  2,  24.99, 0),
    (8,  8,  1, 129.99, 0),
    (8,  6,  2,  45.99, 0),
    (9, 15,  3,  29.99, 0),
    (9, 16,  1,  49.99, 0),
    (10, 2,  1, 599.99, 0),
    (10, 1,  1,  79.99, 0),
    (11, 11, 2,  14.99, 0),
    (12, 5,  2,  89.99, 0),
    (12, 18, 1,  74.99, 0),
    (13, 3,  1, 999.99, 0),
    (14, 9,  3,  34.99, 0),
    (14, 10, 2,  39.99, 0),
    (15, 1,  2,  79.99, 0),
    (15, 4,  5,  12.99, 0),
    (16, 13, 1,  59.99, 0),
    (16, 14, 3,  24.99, 0),
    (17, 6,  2,  45.99, 0),
    (17, 7,  4,  19.99, 0),
    (18, 16, 2,  49.99, 0),
    (18, 15, 1,  29.99, 0),
    (19, 12, 1, 249.99, 0),
    (19, 13, 1,  59.99, 0),
    (20, 1,  1,  79.99, 0),
    (20, 2,  1, 599.99, 0),
    (21, 8,  1, 129.99, 0),
    (21, 17, 2,  35.99, 0),
    (22, 11, 5,  14.99, 0),
    (22, 9,  1,  34.99, 0),
    (23, 3,  1, 999.99, 0),
    (24, 5,  1,  89.99, 0),
    (24, 18, 2,  74.99, 0),
    (25, 2,  1, 599.99, 0),
    (25, 4,  3,  12.99, 0);
