-- =====================================================================
-- E-Commerce Sales & Customer Intelligence  |  Phase 4: SQL analysis
-- Target: MySQL 8.0+ (CTEs and window functions required)
--
-- Run order:
--   1. Run notebooks 02 and 04 so these files exist:
--        data/processed/online_retail_clean.csv
--        data/processed/rfm_segments.csv
--   2. Run SECTION 0 (create tables), then load the CSVs (SECTION 1).
--   3. Run any query in SECTIONS 2-9 on its own.
--
-- Money is in GBP. Dec 2011 is a partial month (data ends 9 Dec 2011).
-- =====================================================================


-- =====================================================================
-- SECTION 0: Database and tables
-- =====================================================================
CREATE DATABASE IF NOT EXISTS ecommerce_analytics
    DEFAULT CHARACTER SET utf8mb4;
USE ecommerce_analytics;

DROP TABLE IF EXISTS rfm_segments;
DROP TABLE IF EXISTS sales;

-- One row per invoice line (grain of the cleaned dataset).
CREATE TABLE sales (
    invoice_no       VARCHAR(20)    NOT NULL,
    stock_code       VARCHAR(30)    NOT NULL,
    description      VARCHAR(255),
    quantity         INT            NOT NULL,
    invoice_date     DATETIME       NOT NULL,
    unit_price       DECIMAL(10,2)  NOT NULL,
    customer_id      INT            NULL,          -- NULL = guest checkout
    country          VARCHAR(60)    NOT NULL,
    has_customer_id  BOOLEAN        NOT NULL,
    revenue          DECIMAL(12,2)  NOT NULL,      -- quantity * unit_price
    invoice_day      DATE           NOT NULL,
    invoice_month    CHAR(7)        NOT NULL,      -- 'YYYY-MM'
    day_of_week      VARCHAR(10)    NOT NULL,
    hour_of_day      TINYINT        NOT NULL,
    KEY idx_invoice (invoice_no),
    KEY idx_customer (customer_id),
    KEY idx_stock (stock_code),
    KEY idx_month (invoice_month),
    KEY idx_country (country)
);

-- One row per known customer (output of notebook 04).
CREATE TABLE rfm_segments (
    customer_id    INT PRIMARY KEY,
    recency        INT            NOT NULL,        -- days since last order
    frequency      INT            NOT NULL,        -- distinct orders
    monetary       DECIMAL(12,2)  NOT NULL,        -- total revenue
    last_purchase  DATETIME       NOT NULL,
    r_score        TINYINT        NOT NULL,
    f_score        TINYINT        NOT NULL,
    m_score        TINYINT        NOT NULL,
    rfm_score      CHAR(3)        NOT NULL,
    segment        VARCHAR(30)    NOT NULL
);


-- =====================================================================
-- SECTION 1: Load the CSV files
-- Edit the two paths. Use forward slashes on Windows.
-- If you see error 3948 / 1290, enable local infile:
--     SET GLOBAL local_infile = 1;
-- and connect with local infile allowed (Workbench: Connection ->
-- Advanced -> Others -> OPT_LOCAL_INFILE=1).
-- pandas on Windows writes CRLF line endings, hence '\r\n'. Use '\n' if
-- the row count below is 0 or text columns end with a stray character.
-- Alternative: MySQL Workbench -> right-click table -> Table Data Import Wizard.
-- =====================================================================
LOAD DATA LOCAL INFILE 'C:/Users/supri/ecommerce-sales-analytics/data/processed/online_retail_clean.csv'
INTO TABLE sales
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(invoice_no, stock_code, description, quantity, invoice_date, unit_price,
 @customer_id, country, @has_customer_id, revenue, invoice_day, invoice_month,
 day_of_week, hour_of_day)
SET customer_id     = NULLIF(@customer_id, ''),
    has_customer_id = (@has_customer_id = 'True');

LOAD DATA LOCAL INFILE 'C:/Users/supri/ecommerce-sales-analytics/data/processed/rfm_segments.csv'
INTO TABLE rfm_segments
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(customer_id, recency, frequency, monetary, last_purchase,
 r_score, f_score, m_score, rfm_score, segment);

-- Load check. Expect about 522,000 sales lines and 4,333 customers.
SELECT (SELECT COUNT(*) FROM sales)         AS sales_lines,
       (SELECT COUNT(*) FROM rfm_segments)  AS customers_scored,
       (SELECT ROUND(SUM(revenue), 2) FROM sales) AS total_revenue;


-- =====================================================================
-- SECTION 2: Aggregation and filtering - headline KPIs
-- =====================================================================
SELECT ROUND(SUM(revenue), 2)                              AS total_revenue,
       COUNT(DISTINCT invoice_no)                          AS orders,
       ROUND(SUM(revenue) / COUNT(DISTINCT invoice_no), 2) AS avg_order_value,
       COUNT(DISTINCT customer_id)                         AS known_customers,
       SUM(quantity)                                       AS units_sold,
       COUNT(DISTINCT stock_code)                          AS products,
       COUNT(DISTINCT country)                             AS countries
FROM sales;

-- Revenue by country, with share of total (window function over the aggregate).
SELECT country,
       ROUND(SUM(revenue), 2)                                         AS revenue,
       COUNT(DISTINCT invoice_no)                                     AS orders,
       ROUND(100 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 2)       AS revenue_share_pct
FROM sales
GROUP BY country
ORDER BY revenue DESC
LIMIT 10;

-- Export markets only (filter), with average order value.
SELECT country,
       ROUND(SUM(revenue), 2)                              AS revenue,
       ROUND(SUM(revenue) / COUNT(DISTINCT invoice_no), 2) AS avg_order_value
FROM sales
WHERE country <> 'United Kingdom'
GROUP BY country
HAVING COUNT(DISTINCT invoice_no) >= 50          -- ignore very small markets
ORDER BY revenue DESC;


-- =====================================================================
-- SECTION 3: Product performance - CTEs and ranking
-- =====================================================================

-- Product name = most common description for that stock code.
-- (ROW_NUMBER picks one name per code; ties broken alphabetically.)
WITH name_counts AS (
    SELECT stock_code, description, COUNT(*) AS uses
    FROM sales
    WHERE description IS NOT NULL
    GROUP BY stock_code, description
),
product_names AS (
    SELECT stock_code, description
    FROM (
        SELECT stock_code, description,
               ROW_NUMBER() OVER (PARTITION BY stock_code
                                  ORDER BY uses DESC, description) AS rn
        FROM name_counts
    ) ranked
    WHERE rn = 1
),
product_totals AS (
    SELECT stock_code,
           SUM(revenue)                AS revenue,
           SUM(quantity)               AS units,
           COUNT(DISTINCT invoice_no)  AS orders
    FROM sales
    GROUP BY stock_code
)
SELECT RANK() OVER (ORDER BY t.revenue DESC)  AS revenue_rank,
       t.stock_code,
       n.description,
       ROUND(t.revenue, 2)                    AS revenue,
       t.units,
       t.orders
FROM product_totals t
JOIN product_names n USING (stock_code)
ORDER BY revenue_rank
LIMIT 10;

-- Pareto: how many products make 80% of revenue? (running total window)
WITH product_revenue AS (
    SELECT stock_code, SUM(revenue) AS revenue
    FROM sales
    GROUP BY stock_code
),
cumulative AS (
    SELECT stock_code, revenue,
           SUM(revenue) OVER (ORDER BY revenue DESC, stock_code
                              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_revenue,
           SUM(revenue) OVER ()                                                  AS total_revenue
    FROM product_revenue
)
SELECT COUNT(*)                                            AS products_for_80pct_revenue,
       (SELECT COUNT(*) FROM product_revenue)              AS total_products,
       ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM product_revenue), 1) AS pct_of_catalogue
FROM cumulative
WHERE running_revenue - revenue < 0.8 * total_revenue;     -- rows needed to reach 80%

-- Top 3 products inside each of the top 5 countries (PARTITION BY + subquery).
SELECT country, stock_code, revenue, rank_in_country
FROM (
    SELECT s.country,
           s.stock_code,
           ROUND(SUM(s.revenue), 2) AS revenue,
           ROW_NUMBER() OVER (PARTITION BY s.country ORDER BY SUM(s.revenue) DESC) AS rank_in_country
    FROM sales s
    WHERE s.country IN (SELECT country
                        FROM (SELECT country FROM sales
                              GROUP BY country
                              ORDER BY SUM(revenue) DESC
                              LIMIT 5) top_countries)
    GROUP BY s.country, s.stock_code
) ranked
WHERE rank_in_country <= 3
ORDER BY country, rank_in_country;


-- =====================================================================
-- SECTION 4: Time trends - LAG and running totals
-- =====================================================================
WITH monthly AS (
    SELECT invoice_month,
           SUM(revenue)               AS revenue,
           COUNT(DISTINCT invoice_no) AS orders
    FROM sales
    GROUP BY invoice_month
)
SELECT invoice_month,
       ROUND(revenue, 2)                                                        AS revenue,
       orders,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY invoice_month))
                 / LAG(revenue) OVER (ORDER BY invoice_month), 1)               AS mom_growth_pct,
       ROUND(SUM(revenue) OVER (ORDER BY invoice_month), 2)                     AS running_total_revenue
FROM monthly
ORDER BY invoice_month;

-- Weekday pattern (orders and revenue per weekday).
SELECT day_of_week,
       COUNT(DISTINCT invoice_no)  AS orders,
       ROUND(SUM(revenue), 2)      AS revenue
FROM sales
GROUP BY day_of_week
ORDER BY FIELD(day_of_week, 'Monday','Tuesday','Wednesday','Thursday',
                            'Friday','Saturday','Sunday');

-- Hour-of-day pattern.
SELECT hour_of_day,
       COUNT(DISTINCT invoice_no) AS orders,
       ROUND(SUM(revenue), 2)     AS revenue
FROM sales
GROUP BY hour_of_day
ORDER BY hour_of_day;


-- =====================================================================
-- SECTION 5: Customer analysis - subqueries and CTEs
-- =====================================================================

-- One-time vs repeat customers.
WITH customer_orders AS (
    SELECT customer_id, COUNT(DISTINCT invoice_no) AS orders, SUM(revenue) AS revenue
    FROM sales
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
)
SELECT CASE WHEN orders = 1 THEN 'One-time' ELSE 'Repeat' END AS customer_type,
       COUNT(*)                                   AS customers,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS customer_pct,
       ROUND(SUM(revenue), 2)                     AS revenue,
       ROUND(AVG(revenue), 2)                     AS avg_revenue_per_customer
FROM customer_orders
GROUP BY customer_type;

-- Customers spending more than the average customer (scalar subquery).
SELECT customer_id,
       ROUND(SUM(revenue), 2) AS total_spend
FROM sales
WHERE customer_id IS NOT NULL
GROUP BY customer_id
HAVING SUM(revenue) > (
    SELECT AVG(customer_total)
    FROM (SELECT SUM(revenue) AS customer_total
          FROM sales
          WHERE customer_id IS NOT NULL
          GROUP BY customer_id) t
)
ORDER BY total_spend DESC
LIMIT 20;

-- Top 10% of customers by revenue (NTILE) and their share of revenue.
WITH customer_revenue AS (
    SELECT customer_id, SUM(revenue) AS revenue
    FROM sales
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
),
deciles AS (
    SELECT customer_id, revenue,
           NTILE(10) OVER (ORDER BY revenue DESC) AS decile
    FROM customer_revenue
)
SELECT decile,
       COUNT(*)                                               AS customers,
       ROUND(SUM(revenue), 2)                                 AS revenue,
       ROUND(100 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1) AS revenue_share_pct
FROM deciles
GROUP BY decile
ORDER BY decile;

-- Each customer's first and most recent order date, and days between orders
-- (LAG across a customer's own invoices).
WITH invoices AS (
    SELECT customer_id, invoice_no, MIN(invoice_date) AS invoice_date
    FROM sales
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id, invoice_no
),
gaps AS (
    SELECT customer_id, invoice_date,
           DATEDIFF(invoice_date,
                    LAG(invoice_date) OVER (PARTITION BY customer_id ORDER BY invoice_date)) AS days_since_previous
    FROM invoices
)
SELECT ROUND(AVG(days_since_previous), 1) AS avg_days_between_orders,
       COUNT(days_since_previous)         AS repeat_orders_measured
FROM gaps;


-- =====================================================================
-- SECTION 6: RFM segmentation in SQL (same logic as notebook 04)
-- Scores should closely match rfm_segments; tie-breaking can differ
-- slightly between Python rank(method='first') and MySQL NTILE.
-- =====================================================================
WITH snapshot AS (
    SELECT DATE_ADD(DATE(MAX(invoice_date)), INTERVAL 1 DAY) AS snapshot_date
    FROM sales
),
rfm AS (
    SELECT s.customer_id,
           DATEDIFF((SELECT snapshot_date FROM snapshot), DATE(MAX(s.invoice_date))) AS recency,
           COUNT(DISTINCT s.invoice_no)                                              AS frequency,
           SUM(s.revenue)                                                            AS monetary
    FROM sales s
    WHERE s.customer_id IS NOT NULL
    GROUP BY s.customer_id
),
scored AS (
    SELECT customer_id, recency, frequency, monetary,
           NTILE(5) OVER (ORDER BY recency DESC,   customer_id) AS r_score,   -- recent = 5
           NTILE(5) OVER (ORDER BY frequency ASC,  customer_id) AS f_score,
           NTILE(5) OVER (ORDER BY monetary ASC,   customer_id) AS m_score
    FROM rfm
)
SELECT customer_id, recency, frequency, ROUND(monetary, 2) AS monetary,
       r_score, f_score, m_score,
       CASE
           WHEN r_score >= 4 AND f_score >= 4 THEN 'Champions'
           WHEN r_score >= 4 AND f_score = 3  THEN 'Potential Loyalists'
           WHEN r_score >= 4                  THEN 'New Customers'
           WHEN r_score = 3  AND f_score >= 3 THEN 'Loyal Customers'
           WHEN r_score = 3                   THEN 'Promising'
           WHEN f_score >= 4                  THEN 'Can''t Lose Them'
           WHEN f_score = 3                   THEN 'At Risk'
           ELSE 'Hibernating'
       END AS segment
FROM scored
ORDER BY monetary DESC
LIMIT 20;


-- =====================================================================
-- SECTION 7: Joins - sales combined with RFM segments
-- =====================================================================

-- Segment summary: customers, revenue and share of known-customer revenue.
SELECT r.segment,
       COUNT(DISTINCT r.customer_id)                                   AS customers,
       ROUND(SUM(s.revenue), 2)                                        AS revenue,
       ROUND(100 * SUM(s.revenue) / SUM(SUM(s.revenue)) OVER (), 1)    AS revenue_share_pct,
       ROUND(SUM(s.revenue) / COUNT(DISTINCT r.customer_id), 2)        AS revenue_per_customer
FROM rfm_segments r
JOIN sales s ON s.customer_id = r.customer_id
GROUP BY r.segment
ORDER BY revenue DESC;

-- Which export countries do Champions buy from?
SELECT s.country,
       COUNT(DISTINCT s.customer_id) AS champion_customers,
       ROUND(SUM(s.revenue), 2)      AS champion_revenue
FROM sales s
JOIN rfm_segments r ON r.customer_id = s.customer_id
WHERE r.segment = 'Champions'
GROUP BY s.country
ORDER BY champion_revenue DESC
LIMIT 10;

-- Top 5 products for each segment (join + window ranking).
SELECT segment, stock_code, revenue, product_rank
FROM (
    SELECT r.segment,
           s.stock_code,
           ROUND(SUM(s.revenue), 2) AS revenue,
           ROW_NUMBER() OVER (PARTITION BY r.segment ORDER BY SUM(s.revenue) DESC) AS product_rank
    FROM sales s
    JOIN rfm_segments r ON r.customer_id = s.customer_id
    GROUP BY r.segment, s.stock_code
) ranked
WHERE product_rank <= 5
ORDER BY segment, product_rank;

-- Win-back list: high-value customers who have gone quiet.
SELECT customer_id, recency AS days_since_last_order, frequency AS orders,
       monetary AS lifetime_spend, segment
FROM rfm_segments
WHERE segment IN ('Can''t Lose Them', 'At Risk')
ORDER BY monetary DESC
LIMIT 25;


-- =====================================================================
-- SECTION 8: Guest checkouts vs known customers
-- =====================================================================
SELECT CASE WHEN has_customer_id THEN 'Known customer' ELSE 'Guest checkout' END AS buyer_type,
       COUNT(DISTINCT invoice_no)                                  AS orders,
       ROUND(SUM(revenue), 2)                                      AS revenue,
       ROUND(100 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1)    AS revenue_share_pct,
       ROUND(SUM(revenue) / COUNT(DISTINCT invoice_no), 2)         AS avg_order_value
FROM sales
GROUP BY buyer_type;


-- =====================================================================
-- SECTION 9: Views for Power BI (optional)
-- Power BI can connect to these directly via the MySQL connector.
-- =====================================================================
CREATE OR REPLACE VIEW v_monthly_revenue AS
SELECT invoice_month,
       SUM(revenue)               AS revenue,
       COUNT(DISTINCT invoice_no) AS orders,
       COUNT(DISTINCT customer_id) AS customers
FROM sales
GROUP BY invoice_month;

CREATE OR REPLACE VIEW v_customer_segments AS
SELECT r.customer_id, r.segment, r.recency, r.frequency, r.monetary, r.rfm_score
FROM rfm_segments r;
