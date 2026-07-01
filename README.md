# 🛒 E-Commerce SQL Analytics Portfolio

<div align="center">

**A complete, end-to-end SQL analytics project built on a realistic e-commerce dataset.**
*From schema design to advanced customer segmentation — all in SQL.*

[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18-336791?style=for-the-badge&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![SQL](https://img.shields.io/badge/SQL-Analytics-F29111?style=for-the-badge&logo=databricks&logoColor=white)]()
[![License](https://img.shields.io/badge/License-MIT-22c55e?style=for-the-badge)]()
[![Status](https://img.shields.io/badge/Status-Complete-22c55e?style=for-the-badge)]()

</div>

---

## 📌 Overview

This project simulates the analytics workflow of a data analyst at an e-commerce company — designing the database, cleaning real-world data issues, answering core business questions, and applying advanced SQL techniques used in industry.

| | |
|---|---|
| 🏪 **Domain** | E-Commerce / Retail |
| 🗄️ **Database** | PostgreSQL 18 |
| 📊 **Dataset** | 20 customers · 18 products · 25 orders · 45 order lines |
| 🎯 **Skill Level** | Intermediate → Advanced SQL |

---

## 🗂️ Project Structure

```
ecommerce-sql-analytics/
│
├── 📄 01_create_tables.sql      ← Schema: tables, constraints, indexes
├── 📄 02_seed_data.sql          ← Realistic sample data
├── 📄 03_data_cleaning.sql      ← Audit queries + safe fix scripts
├── 📄 04_business_analysis.sql  ← Core KPI queries
├── 📄 05_advanced_queries.sql   ← Window functions, RFM, cohort analysis
├── 📄 requirements.txt          ← Tools & optional Python extensions
└── 📄 README.md
```

---

## 🗄️ Database Schema

```
┌─────────────┐     ┌──────────────┐
│  countries  │────▶│  customers   │
└─────────────┘     └──────┬───────┘
                           │
┌─────────────┐            │
│ categories  │     ┌──────▼───────┐
└──────┬──────┘     │    orders    │
       │            └──────┬───────┘
┌──────▼──────┐            │
│  products   │     ┌──────▼───────┐
└─────────────│────▶│ order_items  │
              └─────└──────────────┘
```

### Tables

| Table | Description | Key Columns |
|-------|-------------|-------------|
| `countries` | Country & region lookup | `country_id`, `region` |
| `categories` | Product category lookup | `category_id`, `category_name` |
| `customers` | Registered customers | `customer_id`, `email`, `country_id` |
| `products` | Product catalogue | `product_id`, `unit_price`, `stock_qty` |
| `orders` | Order headers | `order_id`, `customer_id`, `status`, `discount` |
| `order_items` | Line items per order | `order_id`, `product_id`, `quantity`, `unit_price` |

> 💡 **Why store `unit_price` in `order_items`?**
> Product prices change over time. Snapshotting the price at purchase keeps historical revenue calculations accurate.

---

## ▶️ How to Run

### Prerequisites
- **PostgreSQL 18+** — [download here](https://www.postgresql.org/download/)
- A SQL client — recommended: **VS Code + [SQLTools extension](https://marketplace.visualstudio.com/items?itemName=mtxr.sqltools)**

### Setup

```bash
# 1. Create a fresh database
psql -U postgres -c "CREATE DATABASE ecommerce_analytics;"

# 2. Run scripts in order
psql -U postgres -d ecommerce_analytics -f 01_create_tables.sql
psql -U postgres -d ecommerce_analytics -f 02_seed_data.sql
psql -U postgres -d ecommerce_analytics -f 03_data_cleaning.sql
```

### Running Queries in VS Code
1. Open any `.sql` file
2. Highlight a query
3. Press **`Ctrl+E`** to run and see results in the panel

---

## 🔍 Data Cleaning (`03_data_cleaning.sql`)

| Section | What it does |
|---------|-------------|
| **1 — Audit** | NULL checks, duplicate detection, invalid dates, orphaned rows |
| **2 — Fix** | Email standardisation, NULL replacements, discount capping, duplicate removal |
| **3 — Validate** | Post-clean checks — all return 0 issues |

> All fixes are wrapped in `BEGIN / COMMIT` transactions — safe to roll back.

---

## 📊 Business Analysis (`04_business_analysis.sql`)

| Query | Business Question |
|-------|------------------|
| **Q1a** | Monthly revenue trend |
| **Q1b** | Quarter-over-quarter growth |
| **Q2** | Top 10 customers by lifetime spend |
| **Q3a** | One-time vs returning vs loyal customers |
| **Q3b** | Cohort retention table |
| **Q3c** | Days between first and second purchase |
| **Q4** | Average order value — overall, by month, by payment method |
| **Q5** | Revenue by country and region |

---

## 🚀 Advanced Queries (`05_advanced_queries.sql`)

| Query | Technique |
|-------|-----------|
| **A1** | Running total + 7-day rolling average |
| **A2** | RFM customer segmentation (NTILE + CASE) |
| **A3** | Product ranking with DENSE_RANK + PARTITION BY |
| **A4** | Month-over-month change with LAG |
| **A5** | Churn detection — Active / At Risk / Churned |
| **A6** | Product affinity — items bought together |
| **A7** | Revenue pivot by category × quarter |
| **A8** | Discount impact analysis |

---

## 💡 SQL Concepts Covered

```
DDL & DML          │ CREATE, DROP, INSERT, UPDATE, DELETE
Joins              │ INNER, LEFT, self-join
Aggregation        │ SUM, COUNT, AVG, GROUP BY, HAVING
Window Functions   │ ROW_NUMBER, RANK, DENSE_RANK, NTILE, LAG, SUM OVER
CTEs               │ WITH clauses for modular, readable queries
Conditional Logic  │ CASE WHEN, NULLIF, COALESCE
Date Functions     │ DATE_TRUNC, EXTRACT, AGE, TO_CHAR
Views              │ CREATE VIEW for reusable clean datasets
Transactions       │ BEGIN / COMMIT for safe data changes
Indexes            │ Performance optimisation for analytical workloads
```

---

## 📈 Key Insights

> - **78.9%** of customers are one-time buyers — retention is the key growth lever
> - **Credit card** orders have the highest average basket size
> - **Electronics** drives the most revenue of any category
> - Orders with **10–20% discount** show more items but lower net revenue per order

---

## 🔧 Extend This Project

- 📊 **BI Dashboard** — connect to Tableau, Power BI, or Metabase
- 🐍 **Scale the data** — use Python + Faker to generate 10,000+ rows (see `requirements.txt`)
- ⚙️ **Stored procedures** — wrap cleaning steps into callable functions
- 🕐 **Scheduled reports** — automate monthly emails with `pg_cron`
- 🔁 **dbt** — refactor CTEs into dbt models for a modern data stack

---

## 👤 Author

**Dylan Robillard**
[LinkedIn](https://www.linkedin.com/in/dylan-robillard-a37406304/) · [GitHub](https://github.com/robillarddylan5)


---

<div align="center">
<sub>MIT License — free to use, adapt, and share.</sub>
</div>

