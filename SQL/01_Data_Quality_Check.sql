CREATE DATABASE Customer_Analytics;
USE Customer_Analytics;

-- DATA AUDIT (run against the imported source tables before cleaning)


-- 1. Tables name and data types
SELECT Table_Name,Column_Name,Data_Type,Is_Nullable
FROM INFORMATION_SCHEMA.COLUMNS
WHERE Table_Name in ('customers','orders','order_items','products')
ORDER BY Table_Name,Ordinal_Position;

-- 2. Row checks
SELECT 'customers' AS Table_name, COUNT(*) AS Total_rows FROM customers
UNION ALL 
SELECT 'orders', COUNT(*) FROM orders
UNION ALL                                                                 -- Total_rows
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL 
SELECT 'products', COUNT(*) FROM products;

-- 3. Data range and order status distribution
SELECT MIN(order_date) AS First_Order_Date, MAX(order_date) AS Last_Order_Date
FROM orders;

SELECT status, COUNT(*) AS Total_Rows FROM orders
GROUP BY status ORDER BY Total_Rows;

-- 4. Duplicate rows (investigate before deciding whether to remove)
SELECT order_id,COUNT(*) AS Duplicate_Count
FROM orders                                               -- Orders_table
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT order_id,customer_id,order_date,status,
        payment_method,discount_code,shipping_fee,
COUNT(*) AS Exact_Duplicates FROM orders                                  -- exact duplicates checking (orders_table)
GROUP BY order_id,customer_id,order_date,status,
            payment_method,discount_code,shipping_fee
HAVING COUNT(*) > 1; 

SELECT order_id, product_id,quantity,unit_price,
    COUNT(*) AS Duplicate_Count FROM order_items                      -- Order_Items_table
GROUP BY order_id,product_id,quantity,unit_price
HAVING COUNT(*) > 1;

SELECT product_id,COUNT(*) AS Duplicate_Count
FROM products                                                        -- Products_table
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT customer_id,COUNT(*) AS Duplicate_Count
FROM customers                                                       -- Customers_table
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- 5. Null checks for important columns
SELECT
    SUM(CASE WHEN order_id is NULL THEN 1 ELSE 0 END) AS Null_Order_id,
    SUM(CASE WHEN customer_id is NULL THEN 1 ELSE 0 END) AS Null_Customer_id,   -- ORDERS TABLE
    SUM(CASE WHEN order_date is NULL THEN 1 ELSE 0 END) AS Null_Order_Date,
    SUM(CASE WHEN status is NULL THEN 1 ELSE 0 END) AS Null_Status
FROM orders;

SELECT
    SUM(CASE WHEN order_id is NULL THEN 1 ELSE 0 END) AS Null_Order_id,
    SUM(CASE WHEN product_id is NULL THEN 1 ELSE 0 END) AS Null_product_id,   -- ORDER_ITEMS TABLE
    SUM(CASE WHEN quantity is NULL THEN 1 ELSE 0 END) AS Null_Quantity,
    SUM(CASE WHEN unit_price is NULL THEN 1 ELSE 0 END) AS Null_Unit_price
FROM order_items;

SELECT
    SUM(CASE WHEN product_id is NULL THEN 1 ELSE 0 END) AS Null_Product_id,
    SUM(CASE WHEN product_name is NULL THEN 1 ELSE 0 END) AS Null_product_Name,   -- PRODUCTS TABLE
    SUM(CASE WHEN category is NULL THEN 1 ELSE 0 END) AS Null_Category
FROM products;

SELECT 
    SUM(CASE WHEN customer_id is NULL THEN 1 ELSE 0 END) AS Null_Product_id,
    SUM(CASE WHEN state is NULL THEN 1 ELSE 0 END) AS Null_State                  -- CUSTOMERS TABLE
FROM customers;

-- 6. Invalid numeric values
SELECT * FROM order_items
WHERE quantity <= 0 or unit_price <= 0;

-- 7. Payment methods and Product categories
SELECT payment_method, COUNT(*) AS Order_Rows
FROM orders
GROUP BY payment_method;

SELECT category, COUNT(*) AS Product_rows
FROM products
GROUP BY category
ORDER BY LOWER(TRIM(category)), category;
