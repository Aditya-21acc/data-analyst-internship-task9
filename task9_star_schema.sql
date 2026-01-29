CREATE DATABASE star_schema_db;
USE star_schema_db;
CREATE TABLE raw_sales (
  order_id INT,
  order_date DATE,
  customer_name VARCHAR(100),
  segment VARCHAR(50),
  product_name VARCHAR(150),
  category VARCHAR(50),
  sub_category VARCHAR(50),
  region VARCHAR(50),
  country VARCHAR(50),
  sales DECIMAL(10,2),
  profit DECIMAL(10,2),
  quantity INT
);
CREATE TABLE dim_customer (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_name VARCHAR(100),
  segment VARCHAR(50)
);
CREATE TABLE dim_product (
  product_id INT AUTO_INCREMENT PRIMARY KEY,
  product_name VARCHAR(150),
  category VARCHAR(50),
  sub_category VARCHAR(50)
);
CREATE TABLE dim_region (
  region_id INT AUTO_INCREMENT PRIMARY KEY,
  region VARCHAR(50),
  country VARCHAR(50)
);
CREATE TABLE dim_date (
  date_id INT AUTO_INCREMENT PRIMARY KEY,
  order_date DATE,
  year INT,
  month INT,
  day INT
);
CREATE TABLE fact_sales (
  sales_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT,
  product_id INT,
  region_id INT,
  date_id INT,
  sales DECIMAL(10,2),
  profit DECIMAL(10,2),
  quantity INT,

  FOREIGN KEY (customer_id) REFERENCES dim_customer(customer_id),
  FOREIGN KEY (product_id) REFERENCES dim_product(product_id),
  FOREIGN KEY (region_id) REFERENCES dim_region(region_id),
  FOREIGN KEY (date_id) REFERENCES dim_date(date_id)
);
INSERT INTO dim_customer (customer_name, segment)
SELECT DISTINCT customer_name, segment
FROM raw_sales;
INSERT INTO dim_product (product_name, category, sub_category)
SELECT DISTINCT product_name, category, sub_category
FROM raw_sales;
INSERT INTO dim_region (region, country)
SELECT DISTINCT region, country
FROM raw_sales;
INSERT INTO dim_date (order_date, year, month, day)
SELECT DISTINCT
  order_date,
  YEAR(order_date),
  MONTH(order_date),
  DAY(order_date)
FROM raw_sales;
INSERT INTO fact_sales (
  customer_id,
  product_id,
  region_id,
  date_id,
  sales,
  profit,
  quantity
)
SELECT
  c.customer_id,
  p.product_id,
  r.region_id,
  d.date_id,
  rs.sales,
  rs.profit,
  rs.quantity
FROM raw_sales rs
JOIN dim_customer c
  ON rs.customer_name = c.customer_name
 AND rs.segment = c.segment
JOIN dim_product p
  ON rs.product_name = p.product_name
JOIN dim_region r
  ON rs.region = r.region
 AND rs.country = r.country
JOIN dim_date d
  ON rs.order_date = d.order_date;
CREATE INDEX idx_fact_customer ON fact_sales(customer_id);
CREATE INDEX idx_fact_product ON fact_sales(product_id);
CREATE INDEX idx_fact_region ON fact_sales(region_id);
CREATE INDEX idx_fact_date ON fact_sales(date_id);
CREATE INDEX idx_fact_customer_alt ON fact_sales(customer_id);
SHOW INDEXES FROM fact_sales;
DROP INDEX idx_fact_customer ON fact_sales;
CREATE INDEX idx_fact_customer ON fact_sales(customer_id);
SELECT
  p.category,
  SUM(f.sales) AS total_sales
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.category;
SELECT
  r.region,
  SUM(f.sales) AS total_sales
FROM fact_sales f
JOIN dim_region r ON f.region_id = r.region_id
GROUP BY r.region;
SELECT
  d.year,
  d.month,
  SUM(f.sales) AS total_sales
FROM fact_sales f
JOIN dim_date d ON f.date_id = d.date_id
GROUP BY d.year, d.month
ORDER BY d.year, d.month;
-- Record count check
SELECT COUNT(*) FROM raw_sales;
SELECT COUNT(*) FROM fact_sales;
-- Foreign key NULL check
SELECT *
FROM fact_sales
WHERE customer_id IS NULL
   OR product_id IS NULL
   OR region_id IS NULL
   OR date_id IS NULL;
