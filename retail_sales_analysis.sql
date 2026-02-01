/*
Project: Retail Sales Analysis
Database: MySQL
*/

-- create database and table

CREATE DATABASE retail_sales_project;

DROP TABLE IF EXISTS retail_sales;
CREATE TABLE retail_sales (
    transactions_id INT PRIMARY KEY,
    sale_date DATE,
    sale_time TIME,
    customer_id INT,
    gender VARCHAR(15),
    age INT,
    category VARCHAR(15),
    quantiy INT,
    price_per_unit FLOAT,
    cogs FLOAT,
    total_sale FLOAT
);


-- check total records

SELECT COUNT(*)
FROM retail_sales;


-- check null values

SELECT *
FROM retail_sales
WHERE transactions_id IS NULL
   OR sale_date IS NULL
   OR sale_time IS NULL
   OR gender IS NULL
   OR category IS NULL
   OR quantiy IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;


SET SQL_SAFE_UPDATES = 0;

DELETE
FROM retail_sales
WHERE transactions_id IS NULL
   OR sale_date IS NULL
   OR sale_time IS NULL
   OR gender IS NULL
   OR category IS NULL
   OR quantiy IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;


-- data exploration

-- total sales count

SELECT COUNT(*) AS total_sales
FROM retail_sales;


-- total customers

SELECT COUNT(DISTINCT customer_id) AS total_customers
FROM retail_sales;


-- categories

SELECT COUNT(DISTINCT category) AS total_categories
FROM retail_sales;

SELECT DISTINCT category
FROM retail_sales;


-- business questions

-- sales on a specific date

SELECT *
FROM retail_sales
WHERE sale_date = '2022-11-05';


-- clothing category sales with quantity > 3 in Nov 2022

SELECT *
FROM retail_sales
WHERE category = 'Clothing'
  AND quantiy > 3
  AND sale_date BETWEEN '2022-11-01' AND '2022-11-30';


-- total sales by category

SELECT 
    category,
    SUM(total_sale) AS net_sales,
    COUNT(*) AS total_orders
FROM retail_sales
GROUP BY category;


-- average age by category

SELECT 
    category,
    AVG(age) AS avg_age
FROM retail_sales
GROUP BY category;


-- transactions with sales greater than 1000

SELECT *
FROM retail_sales
WHERE total_sale > 1000;


-- transactions by gender and category

SELECT 
    category,
    gender,
    COUNT(*) AS total_transactions
FROM retail_sales
GROUP BY category, gender
ORDER BY category;


-- best selling month (avg sales) in each year

SELECT year, month, avg_sales
FROM (
    SELECT 
        YEAR(sale_date) AS year,
        MONTH(sale_date) AS month,
        AVG(total_sale) AS avg_sales,
        RANK() OVER (
            PARTITION BY YEAR(sale_date)
            ORDER BY AVG(total_sale) DESC
        ) AS rn
    FROM retail_sales
    GROUP BY year, month
) t
WHERE rn = 1;


-- top 5 customers by total sales

SELECT 
    customer_id,
    SUM(total_sale) AS total_sales
FROM retail_sales
GROUP BY customer_id
ORDER BY total_sales DESC
LIMIT 5;


-- unique customers per category

SELECT 
    category,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM retail_sales
GROUP BY category;


-- orders by shift (morning, afternoon, evening)

WITH hourly_sale AS (
    SELECT *,
           CASE
               WHEN HOUR(sale_time) < 12 THEN 'morning'
               WHEN HOUR(sale_time) BETWEEN 12 AND 17 THEN 'afternoon'
               ELSE 'evening'
           END AS shift
    FROM retail_sales
)
SELECT 
    shift,
    COUNT(*) AS total_orders
FROM hourly_sale
GROUP BY shift;
