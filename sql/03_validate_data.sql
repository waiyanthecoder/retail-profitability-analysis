SELECT
    COUNT(row_id) AS total_records,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNT(DISTINCT product_id) AS unique_products,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders;

SELECT
    order_id,
    product_id,
    count(*) as occurrence_count
FROM orders
GROUP BY order_id, product_id
HAVING count(*) > 1
ORDER BY occurrence_count DESC, order_id;


SELECT
    order_id,
    product_id,
    sales,
    quantity,
    discount,
    profit,
    COUNT(*) AS occurrence_count,
    ARRAY_AGG(row_id ORDER BY row_id) AS row_ids
FROM orders
GROUP BY
    order_id,
    order_date,
    ship_date,
    ship_mode,
    customer_id,
    customer_name,
    segment,
    country_region,
    city,
    state_province,
    postal_code,
    region,
    product_id,
    category,
    sub_category,
    product_name,
    sales,
    quantity,
    discount,
    profit
HAVING COUNT(*) > 1
ORDER BY order_id;


SELECT
    r.order_id
FROM returns r
LEFT JOIN orders o ON r.order_id = o.order_id
WHERE o.order_id IS NULL;


SELECT
    count(Distinct o.order_id) as non_returned_orders
FROM orders o
LEFT JOIN returns r ON o.order_id = r.order_id
WHERE r.order_id IS NULL;

SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT r.order_id) AS returned_orders,
    COUNT(DISTINCT o.order_id) - COUNT(DISTINCT r.order_id) AS non_returned_orders,
    ROUND(COUNT(DISTINCT r.order_id) * 100.0 / NULLIF(COUNT(DISTINCT o.order_id), 0), 2) AS return_rate
FROM orders o
LEFT JOIN returns r ON o.order_id = r.order_id;


-- Identify product IDs associated with multiple product names

SELECT
    product_id,
    COUNT(DISTINCT product_name) AS unique_product_names,
    ARRAY_AGG(DISTINCT product_name) AS product_names
FROM orders
GROUP BY product_id
HAVING COUNT(DISTINCT product_name) > 1
ORDER BY product_id;