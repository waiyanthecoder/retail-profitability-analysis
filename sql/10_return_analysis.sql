-- Return analysis and revenue exposure

-- 1. Validate return records

SELECT
    COUNT(*) AS total_return_records,

    COUNT(DISTINCT order_id) AS unique_returned_orders,

    COUNT(*) - COUNT(DISTINCT order_id)
        AS duplicate_return_records,

    COUNT(*) FILTER (
        WHERE returned IS DISTINCT FROM 'Yes'
    ) AS unexpected_return_values

FROM returns;


-- 2. Identify unmatched return records

SELECT
    r.order_id
FROM returns AS r
LEFT JOIN orders AS o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;


-- 3. Create order-line return flags

CREATE OR REPLACE TEMP VIEW order_return_lines AS
SELECT
    o.*,

    CASE
        WHEN r.order_id IS NOT NULL THEN 1
        ELSE 0
    END AS return_flag

FROM orders AS o

LEFT JOIN (
    SELECT DISTINCT order_id
    FROM returns
    WHERE returned = 'Yes'
) AS r
    ON o.order_id = r.order_id;


-- 4. Validate joined order lines

SELECT
    COUNT(*) AS total_order_lines,

    COUNT(DISTINCT row_id) AS unique_row_ids,

    COUNT(DISTINCT order_id) AS unique_orders,

    SUM(return_flag) AS returned_order_lines,

    COUNT(DISTINCT order_id) FILTER (
        WHERE return_flag = 1
    ) AS returned_orders,

    ROUND(SUM(sales), 2) AS total_revenue,

    ROUND(SUM(profit), 2) AS total_profit

FROM order_return_lines;


-- 5. Validate order-level attributes

SELECT
    order_id,
    COUNT(DISTINCT order_date) AS order_dates,
    COUNT(DISTINCT region) AS regions,
    COUNT(DISTINCT ship_mode) AS shipping_modes,
    COUNT(DISTINCT segment) AS customer_segments

FROM order_return_lines

GROUP BY order_id

HAVING COUNT(DISTINCT order_date) > 1
    OR COUNT(DISTINCT region) > 1
    OR COUNT(DISTINCT ship_mode) > 1
    OR COUNT(DISTINCT segment) > 1;


-- 6. Create an order-level return summary

CREATE OR REPLACE TEMP VIEW order_return_summary AS
SELECT
    order_id,

    MIN(order_date) AS order_date,
    MIN(region) AS region,
    MIN(segment) AS segment,
    MIN(ship_mode) AS ship_mode,

    COUNT(*) AS order_lines,

    COUNT(DISTINCT product_id) AS unique_products,

    SUM(quantity) AS total_units,

    SUM(sales) AS total_revenue,

    SUM(profit) AS total_profit,

    MAX(discount) AS max_discount,

    MAX(
        CASE
            WHEN discount >= 0.30 THEN 1
            ELSE 0
        END
    ) AS high_discount_flag,

    MAX(return_flag) AS return_flag

FROM order_return_lines
GROUP BY order_id;


-- 7. Overall return performance

SELECT
    COUNT(*) AS total_orders,

    SUM(return_flag) AS returned_orders,

    COUNT(*) - SUM(return_flag)
        AS non_returned_orders,

    ROUND(
        AVG(return_flag) * 100.0, 2
    ) AS return_rate_pct,

    ROUND(
        SUM(total_revenue), 2
    ) AS total_revenue,

    ROUND(
        SUM(total_revenue) FILTER (
            WHERE return_flag = 1
        ), 2
    ) AS returned_order_revenue,

    ROUND(
        SUM(total_profit) FILTER (
            WHERE return_flag = 1
        ), 2
    ) AS returned_order_profit,

    ROUND(
        SUM(total_revenue) FILTER (
            WHERE return_flag = 1
        ) * 100.0
        / NULLIF(SUM(total_revenue), 0), 2
    ) AS revenue_exposure_pct

FROM order_return_summary;


-- 8. Annual return trends

SELECT
    EXTRACT(YEAR FROM order_date) AS order_year,

    COUNT(*) AS total_orders,

    SUM(return_flag) AS returned_orders,

    ROUND(
        AVG(return_flag) * 100.0, 2
    ) AS return_rate_pct,

    ROUND(
        SUM(total_revenue) FILTER (
            WHERE return_flag = 1
        ), 2
    ) AS returned_order_revenue,

    ROUND(
        SUM(total_revenue) FILTER (
            WHERE return_flag = 1
        ) * 100.0
        / NULLIF(SUM(total_revenue), 0), 2
    ) AS revenue_exposure_pct

FROM order_return_summary
GROUP BY order_year
ORDER BY order_year;


-- 9. Regional return analysis

SELECT
    region,

    COUNT(*) AS total_orders,

    SUM(return_flag) AS returned_orders,

    ROUND(
        AVG(return_flag) * 100.0, 2
    ) AS return_rate_pct,

    ROUND(
        SUM(total_revenue) FILTER (
            WHERE return_flag = 1
        ), 2
    ) AS returned_order_revenue,

    ROUND(
        SUM(total_profit) FILTER (
            WHERE return_flag = 1
        ), 2
    ) AS returned_order_profit,

    ROUND(
        SUM(return_flag) * 100.0
        / NULLIF(SUM(SUM(return_flag)) OVER (), 0), 2
    ) AS return_contribution_pct

FROM order_return_summary
GROUP BY region
ORDER BY return_rate_pct DESC;


-- 10. Return rates by customer segment

SELECT
    segment,

    COUNT(*) AS total_orders,

    SUM(return_flag) AS returned_orders,

    ROUND(
        AVG(return_flag) * 100.0, 2
    ) AS return_rate_pct,

    ROUND(
        SUM(total_revenue) FILTER (
            WHERE return_flag = 1
        ), 2
    ) AS returned_order_revenue

FROM order_return_summary
GROUP BY segment
ORDER BY return_rate_pct DESC;


-- 11. Return rates by shipping mode

SELECT
    ship_mode,

    COUNT(*) AS total_orders,

    SUM(return_flag) AS returned_orders,

    ROUND(
        AVG(return_flag) * 100.0, 2
    ) AS return_rate_pct,

    ROUND(
        SUM(total_revenue) FILTER (
            WHERE return_flag = 1
        ), 2
    ) AS returned_order_revenue

FROM order_return_summary
GROUP BY ship_mode
ORDER BY return_rate_pct DESC;


-- 12. Return association by product category

SELECT
    category,

    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(DISTINCT order_id) FILTER (
        WHERE return_flag = 1
    ) AS returned_orders,

    ROUND(
        COUNT(DISTINCT order_id) FILTER (
            WHERE return_flag = 1
        ) * 100.0
        / NULLIF(COUNT(DISTINCT order_id), 0), 2
    ) AS return_association_pct,

    ROUND(
        SUM(sales) FILTER (
            WHERE return_flag = 1
        ), 2
    ) AS associated_line_revenue

FROM order_return_lines
GROUP BY category
ORDER BY return_association_pct DESC;


-- 13. Return association by product sub-category

SELECT
    category,
    sub_category,

    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(DISTINCT order_id) FILTER (
        WHERE return_flag = 1
    ) AS returned_orders,

    ROUND(
        COUNT(DISTINCT order_id) FILTER (
            WHERE return_flag = 1
        ) * 100.0
        / NULLIF(COUNT(DISTINCT order_id), 0), 2
    ) AS return_association_pct,

    ROUND(
        SUM(sales) FILTER (
            WHERE return_flag = 1
        ), 2
    ) AS associated_line_revenue

FROM order_return_lines
GROUP BY category, sub_category
ORDER BY return_association_pct DESC;


-- 14. Return association by individual product
-- Include products appearing in at least 10 distinct orders

SELECT
    category,
    sub_category,
    product_id,
    product_name,

    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(DISTINCT order_id) FILTER (
        WHERE return_flag = 1
    ) AS returned_orders,

    ROUND(
        COUNT(DISTINCT order_id) FILTER (
            WHERE return_flag = 1
        ) * 100.0
        / NULLIF(COUNT(DISTINCT order_id), 0), 2
    ) AS return_association_pct

FROM order_return_lines

GROUP BY
    category,
    sub_category,
    product_id,
    product_name

HAVING COUNT(DISTINCT order_id) >= 10

ORDER BY
    return_association_pct DESC,
    total_orders DESC,
    product_id,
    product_name

LIMIT 10;


-- 15. Discount levels and return behavior

WITH discount_groups AS (
    SELECT
        *,

        CASE
            WHEN max_discount = 0
                THEN 'A. No discount'

            WHEN max_discount > 0
                AND max_discount < 0.30
                THEN 'B. Below 30%'

            WHEN max_discount >= 0.30
                THEN 'C. 30% and above'

            ELSE 'D. Review discount'

        END AS discount_band

    FROM order_return_summary
)

SELECT
    discount_band,

    COUNT(*) AS total_orders,

    SUM(return_flag) AS returned_orders,

    ROUND(
        AVG(return_flag) * 100.0, 2
    ) AS return_rate_pct,

    ROUND(
        AVG(total_revenue), 2
    ) AS avg_order_value,

    ROUND(
        SUM(total_revenue) FILTER (
            WHERE return_flag = 1
        ), 2
    ) AS returned_order_revenue

FROM discount_groups
GROUP BY discount_band
ORDER BY discount_band;


-- 16. Order size and return behavior

WITH order_size_groups AS (
    SELECT
        *,

        CASE
            WHEN order_lines = 1 THEN '1 line'
            WHEN order_lines = 2 THEN '2 lines'
            WHEN order_lines = 3 THEN '3 lines'
            ELSE '4 or more lines'
        END AS order_size

    FROM order_return_summary
)

SELECT
    order_size,

    COUNT(*) AS total_orders,

    SUM(return_flag) AS returned_orders,

    ROUND(
        AVG(return_flag) * 100.0, 2
    ) AS return_rate_pct,

    ROUND(
        AVG(total_revenue), 2
    ) AS avg_order_value

FROM order_size_groups
GROUP BY order_size
ORDER BY order_size;


-- 17. Customer return frequency
-- Exclude orders associated with multiple customer IDs

CREATE OR REPLACE TEMP VIEW customer_return_summary AS

WITH valid_customer_orders AS (
    SELECT
        order_id,
        MIN(customer_id) AS customer_id,
        MIN(customer_name) AS customer_name,
        MAX(return_flag) AS return_flag

    FROM order_return_lines
    GROUP BY order_id

    HAVING COUNT(DISTINCT customer_id) = 1
)

SELECT
    customer_id,
    customer_name,

    COUNT(*) AS total_orders,

    SUM(return_flag) AS returned_orders,

    ROUND(
        AVG(return_flag) * 100.0, 2
    ) AS return_rate_pct

FROM valid_customer_orders
GROUP BY customer_id, customer_name;


-- 18. Overall customer return behavior

SELECT
    COUNT(*) AS customers_with_valid_orders,

    COUNT(*) FILTER (
        WHERE returned_orders = 0
    ) AS customers_without_returns,

    COUNT(*) FILTER (
        WHERE returned_orders >= 1
    ) AS customers_with_returns,

    COUNT(*) FILTER (
        WHERE returned_orders >= 2
    ) AS repeat_return_customers,

    ROUND(
        COUNT(*) FILTER (
            WHERE returned_orders >= 1
        ) * 100.0
        / NULLIF(COUNT(*), 0), 2
    ) AS customer_return_pct

FROM customer_return_summary;


-- 19. Customers with repeated returns

SELECT
    customer_id,
    customer_name,
    total_orders,
    returned_orders,
    return_rate_pct

FROM customer_return_summary

WHERE returned_orders >= 2

ORDER BY
    returned_orders DESC,
    return_rate_pct DESC,
    customer_id;


-- 20. Compare returned and non-returned orders

SELECT
    CASE
        WHEN return_flag = 1 THEN 'Returned'
        ELSE 'Not Returned'
    END AS return_status,

    COUNT(*) AS total_orders,

    ROUND(AVG(total_revenue), 2) AS avg_order_value,

    ROUND(AVG(order_lines), 2) AS avg_order_lines,

    ROUND(AVG(total_units), 2) AS avg_units_per_order,

    ROUND(AVG(total_profit), 2) AS avg_recorded_profit,

    ROUND(
        SUM(total_profit) * 100.0
        / NULLIF(SUM(total_revenue), 0), 2
    ) AS recorded_profit_margin

FROM order_return_summary
GROUP BY return_status
ORDER BY return_status;


-- Remove temporary views

DROP VIEW customer_return_summary;
DROP VIEW order_return_summary;
DROP VIEW order_return_lines;