-- Creating Database 
CREATE DATABASE superstore;

-- Using Database
USE superstore;

-- Creating Table

CREATE TABLE superstore_raw (
    row_id INT,
    order_id VARCHAR(20),
    order_date VARCHAR(15),
    ship_date VARCHAR(15),
    ship_mode VARCHAR(20),
    customer_id VARCHAR(15),
    customer_name VARCHAR(60),
    segment VARCHAR(20),
    country VARCHAR(30),
    city VARCHAR(50),
    state VARCHAR(50),
    postal_code VARCHAR(10),
    region VARCHAR(15),
    product_id VARCHAR(20),
    category VARCHAR(20),
    sub_category VARCHAR(20),
    product_name VARCHAR(255),
    sales DECIMAL(10,4),
    quantity INT,
    discount DECIMAL(4,2),
    profit DECIMAL(10,4)
);

-- Showing Complete Table
SELECT * FROM superstore_raw;

SELECT COUNT(*) FROM superstore_raw;

-- Data cleaning

-- Row count
SELECT COUNT(*) FROM superstore_raw;

-- Null / blank check
SELECT 
  SUM(order_id IS NULL OR order_id = '') AS missing_order_id,
  SUM(customer_id IS NULL OR customer_id = '') AS missing_customer,
  SUM(sales IS NULL) AS missing_sales,
  SUM(profit IS NULL) AS missing_profit
FROM superstore_raw;

-- Duplicate rows
SELECT row_id, COUNT(*) 
FROM superstore_raw 
GROUP BY row_id 
HAVING COUNT(*) > 1;

-- Logical errors
SELECT COUNT(*) FROM superstore_raw WHERE sales <= 0 OR quantity <= 0;

-- Creating a clean table with proper date types and a few useful derived columns
CREATE TABLE orders AS
WITH d AS (
    SELECT *,
        CASE WHEN order_date LIKE '%/%' THEN STR_TO_DATE(order_date, '%m/%d/%Y')
             ELSE STR_TO_DATE(order_date, '%m-%d-%Y') END AS od,
        CASE WHEN ship_date LIKE '%/%' THEN STR_TO_DATE(ship_date, '%m/%d/%Y')
             ELSE STR_TO_DATE(ship_date, '%m-%d-%Y') END AS sd
    FROM superstore_raw
)
SELECT
    row_id,
    TRIM(order_id) AS order_id,
    od AS order_date,
    sd AS ship_date,
    ship_mode,
    customer_id,
    TRIM(customer_name) AS customer_name,
    segment, country, city, state, postal_code, region,
    product_id, category, sub_category, product_name,
    sales, quantity, discount, profit,
    DATEDIFF(sd, od) AS days_to_ship,
    ROUND(profit / NULLIF(sales, 0) * 100, 2) AS profit_margin_pct
FROM d;

SELECT * FROM orders;

SELECT COUNT(*) FROM orders;

-- Checking Duplicate
SELECT order_id, product_id, sales, quantity, discount, profit, COUNT(*) AS cnt
FROM superstore_raw
GROUP BY order_id, product_id, sales, quantity, discount, profit
HAVING COUNT(*) > 1; 

SELECT row_id, order_id, product_id, sales, profit
FROM orders
WHERE order_id = 'US-2014-150119' AND product_id = 'FUR-CH-10002965';

-- Removing Duplicate
SET SQL_SAFE_UPDATES = 0;   -- Workbench blocks deletes without a key column

DELETE FROM orders WHERE row_id = 3407;

SET SQL_SAFE_UPDATES = 1;

SELECT COUNT(*) FROM orders WHERE ship_date < order_date;  -- should be 0
SELECT MIN(order_date), MAX(order_date) FROM orders;

-- Analysis
-- Overall KPIs
SELECT 
  ROUND(SUM(sales),2) AS total_sales,
  ROUND(SUM(profit),2) AS total_profit,
  ROUND(SUM(profit)/SUM(sales)*100,2) AS profit_margin_pct,
  COUNT(DISTINCT order_id) AS total_orders,
  COUNT(DISTINCT customer_id) AS total_customers,
  ROUND(SUM(sales)/COUNT(DISTINCT order_id),2) AS avg_order_value
FROM orders;

-- Sales and profit by category
SELECT category, 
       ROUND(SUM(sales),2) AS sales,
       ROUND(SUM(profit),2) AS profit,
       ROUND(SUM(profit)/SUM(sales)*100,2) AS margin_pct
FROM orders
GROUP BY category
ORDER BY profit DESC;

-- Loss-making sub-categories
SELECT sub_category, ROUND(SUM(profit),2) AS total_profit
FROM orders
GROUP BY sub_category
HAVING SUM(profit) < 0;

-- Discount impact on profit
SELECT 
  CASE 
    WHEN discount = 0 THEN '0%'
    WHEN discount <= 0.10 THEN '1-10%'
    WHEN discount <= 0.20 THEN '11-20%'
    WHEN discount <= 0.30 THEN '21-30%'
    ELSE '30%+'
  END AS discount_band,
  COUNT(*) AS line_items,
  ROUND(SUM(sales),2) AS sales,
  ROUND(SUM(profit),2) AS profit,
  ROUND(SUM(profit)/SUM(sales)*100,2) AS margin_pct
FROM orders
GROUP BY discount_band
ORDER BY MIN(discount);

-- Shipping performance
SELECT ship_mode, 
       ROUND(AVG(days_to_ship),1) AS avg_days,
       MAX(days_to_ship) AS max_days,
       COUNT(*) AS orders
FROM orders
GROUP BY ship_mode;

-- State-level performance (finding loss-making states)
SELECT state, region,
       ROUND(SUM(sales),2) AS sales,
       ROUND(SUM(profit),2) AS profit
FROM orders
GROUP BY state, region
ORDER BY profit ASC
LIMIT 10;

-- Monthly sales with YoY growth
WITH monthly AS (
  SELECT YEAR(order_date) AS yr,
         MONTH(order_date) AS mth,
         SUM(sales) AS sales
  FROM orders
  GROUP BY yr, mth
)
SELECT yr, mth, ROUND(sales,2) AS sales,
       ROUND(LAG(sales, 12) OVER (ORDER BY yr, mth),2) AS sales_last_year,
       ROUND((sales - LAG(sales,12) OVER (ORDER BY yr, mth)) 
             / LAG(sales,12) OVER (ORDER BY yr, mth) * 100,2) AS yoy_growth_pct
FROM monthly;

-- Top 3 products by profit within each category
WITH product_profit AS (
  SELECT category, product_name, SUM(profit) AS profit,
         DENSE_RANK() OVER (PARTITION BY category ORDER BY SUM(profit) DESC) AS rnk
  FROM orders
  GROUP BY category, product_name
)
SELECT * FROM product_profit WHERE rnk <= 3;

-- Customer ranking and revenue share 
WITH cust AS (
  SELECT customer_id, customer_name, SUM(sales) AS sales
  FROM orders
  GROUP BY customer_id, customer_name
)
SELECT customer_name, ROUND(sales,2) AS sales,
       ROUND(SUM(sales) OVER (ORDER BY sales DESC) 
             / SUM(sales) OVER () * 100,2) AS cumulative_pct
FROM cust
ORDER BY sales DESC;

-- Repeat vs one-time customers
WITH order_counts AS (
  SELECT customer_id, COUNT(DISTINCT order_id) AS orders
  FROM orders GROUP BY customer_id
)
SELECT CASE WHEN orders = 1 THEN 'One-time' ELSE 'Repeat' END AS customer_type,
       COUNT(*) AS customers
FROM order_counts
GROUP BY customer_type;

-- Running total of sales in a year
SELECT order_date, 
       ROUND(SUM(SUM(sales)) OVER (PARTITION BY YEAR(order_date) ORDER BY order_date),2) AS ytd_sales
FROM orders
GROUP BY order_date;
