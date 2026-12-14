
-- Combining important columns from orders and order_items table for RFM

SELECT
    o.customer_id,
    o.order_id,
    o.order_date,
    SUM(oi.quantity * oi.unit_price) AS order_revenue
INTO rfm_data
FROM clean_orders o
INNER JOIN clean_order_items oi
    ON o.order_id = oi.order_id
WHERE o.status = 'completed'
GROUP BY o.customer_id,
         o.order_id,
         o.order_date;

-- Combining important columns from all 4 tables for Customer Analysis
-- Create consolidated table for Power BI analysis

SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.status,
    o.payment_method,
    o.shipping_fee,

    oi.product_id,
    oi.quantity,
    oi.unit_price,
    oi.quantity * oi.unit_price AS item_revenue,

    p.product_name,
    p.category,
    p.unit_cost,

    c.signup_date,
    c.state,
    c.acquisition_channel
INTO combined_data
FROM clean_orders o
INNER JOIN clean_order_items oi
    ON o.order_id = oi.order_id
LEFT JOIN clean_products p
    ON oi.product_id = p.product_id
LEFT JOIN clean_customers c
    ON o.customer_id = c.customer_id;

select * from rfm_data
select * from combined_data

