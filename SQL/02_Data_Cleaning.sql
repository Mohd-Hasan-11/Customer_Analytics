-- DATA CLEANING 

-- 1. Remove exact duplicate rows

WITH duplicates AS(
		SELECT *,
			ROW_NUMBER () OVER (PARTITION BY order_id,customer_id,order_date,status,payment_method,
								discount_code,shipping_fee ORDER BY order_date) AS RN
		FROM orders)
SELECT order_id,customer_id,order_date,status,payment_method,discount_code,shipping_fee
INTO dbo.clean_orders
FROM duplicates 
WHERE RN = 1;

-- 2. Standarised category column

SELECT product_id,product_name,LOWER(RTRIM(LTRIM(category))) AS category,list_price,unit_cost
INTO dbo.clean_products
FROM products;

-- 3. Missing unit_price investigation and cleaning
SELECT product_id, COUNT(*) AS Missing_Price_Count
FROM order_items
WHERE unit_price IS NULL                                        -- Affected product IDs
GROUP BY product_id
ORDER BY Missing_Price_Count DESC;

SELECT product_id, COUNT(*) AS Available_Records,
    MIN(unit_price) AS Minimum_Price,
    MAX(unit_price) AS Maximum_Price,
    AVG(unit_price) AS Average_Price
FROM order_items                                               -- Checking available unit price
WHERE unit_price IS NOT NULL 
AND product_id IN (SELECT DISTINCT product_id
    FROM order_items
    WHERE unit_price IS NULL)
GROUP BY product_id
ORDER BY product_id DESC;

SELECT oi.product_id, p.list_price,
    MIN(oi.unit_price) AS Min_Selling_Price,
    MAX(oi.unit_price) AS Max_Selling_Price
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
WHERE oi.unit_price IS NOT NULL                         -- Comparing unit price with product list price
AND oi.product_id IN 
 (SELECT DISTINCT product_id
    FROM order_items
    WHERE unit_price IS NULL)
GROUP BY oi.product_id,p.list_price
ORDER BY oi.product_id DESC;

SELECT YEAR(o.order_date) AS Order_Year, oi.product_id,
    MIN(oi.unit_price) AS Min_Price,
    MAX(oi.unit_price) AS Max_Price,
    COUNT(*) AS Total_Records
FROM order_items oi
JOIN clean_orders o
    ON oi.order_id = o.order_id                  -- Investigate prices by year
WHERE oi.unit_price IS NOT NULL
AND oi.product_id IN (
    SELECT DISTINCT product_id
    FROM order_items
    WHERE unit_price IS NULL)
GROUP BY YEAR(o.order_date), oi.product_id
ORDER BY oi.product_id DESC, Order_Year;

-- Filling missing values
SELECT *
INTO clean_order_items
FROM order_items;

UPDATE oi
SET unit_price = CASE
                     WHEN YEAR(o.order_date) = 2024
                     THEN p.list_price
                     WHEN YEAR(o.order_date) = 2025
                     THEN ROUND(p.list_price * 1.05, 2)                   -- Filled in missing value 
                  END
FROM clean_order_items oi
JOIN clean_orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
WHERE oi.unit_price IS NULL;

-- Create clean customers table
SELECT * 
INTO clean_customers
FROM customers;




