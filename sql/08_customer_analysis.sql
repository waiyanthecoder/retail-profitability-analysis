-- Customer segmentation and profitability analysis

-- 1. Validate customer and order relationships
SELECT
    order_id,
    COUNT(DISTINCT customer_id) AS customer_count,
    ARRAY_AGG(DISTINCT customer_id) AS customer_ids
FROM orders
GROUP BY order_id
HAVING COUNT(DISTINCT customer_id) > 1
ORDER BY order_id;


-- 2. Customer segment performance
SELECT
    segment,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,

    ROUND(
        SUM(profit) * 100.0 / NULLIF(SUM(sales), 0), 2
    ) AS profit_margin,

    ROUND(
        SUM(sales) / NULLIF(COUNT(DISTINCT customer_id), 0), 2
    ) AS revenue_per_customer,

    ROUND(
        SUM(profit) / NULLIF(COUNT(DISTINCT customer_id), 0), 2
    ) AS profit_per_customer,

    ROUND(
        SUM(sales) * 100.0 / SUM(SUM(sales)) OVER (), 2
    ) AS revenue_contribution_pct,

    ROUND(
        SUM(profit) * 100.0 / SUM(SUM(profit)) OVER (), 2
    ) AS profit_contribution_pct

FROM orders
GROUP BY segment
ORDER BY total_profit DESC;


-- 3. Create customer-level performance metrics
CREATE OR REPLACE TEMP VIEW customer_performance AS
SELECT
    customer_id,
    customer_name,
    segment,

    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,

    (SELECT MAX(order_date) + 1 FROM orders)
        - MAX(order_date) AS recency_days,

    COUNT(DISTINCT order_id) AS order_frequency,

    SUM(quantity) AS total_units_sold,
    SUM(sales) AS total_revenue,
    SUM(profit) AS total_profit,

    SUM(profit) * 100.0
        / NULLIF(SUM(sales), 0) AS profit_margin,

    SUM(sales)
        / NULLIF(COUNT(DISTINCT order_id), 0) AS avg_order_value,

    AVG(discount) * 100.0 AS avg_discount_pct

FROM orders
GROUP BY
    customer_id,
    customer_name,
    segment;


-- 4. Overall customer profitability
SELECT
    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE total_profit > 0
    ) AS profitable_customers,

    COUNT(*) FILTER (
        WHERE total_profit < 0
    ) AS unprofitable_customers,

    COUNT(*) FILTER (
        WHERE total_profit = 0
    ) AS break_even_customers,

    ROUND(
        COUNT(*) FILTER (WHERE total_profit < 0)
        * 100.0 / NULLIF(COUNT(*), 0), 2
    ) AS unprofitable_customer_pct,

    ROUND(
        SUM(total_profit) FILTER (
            WHERE total_profit > 0
        ), 2
    ) AS positive_customer_profit,

    ROUND(
        SUM(total_profit) FILTER (
            WHERE total_profit < 0
        ), 2
    ) AS total_customer_losses,

    ROUND(SUM(total_profit), 2) AS actual_profit

FROM customer_performance;


-- 5. Top 10 most profitable customers
SELECT
    customer_id,
    customer_name,
    segment,
    order_frequency,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(profit_margin, 2) AS profit_margin,
    ROUND(avg_order_value, 2) AS avg_order_value,
    ROUND(avg_discount_pct, 2) AS avg_discount_pct,

    RANK() OVER (
        ORDER BY total_profit DESC
    ) AS profit_rank

FROM customer_performance
ORDER BY total_profit DESC, customer_id
LIMIT 10;


-- 6. Top 10 loss-making customers
SELECT
    customer_id,
    customer_name,
    segment,
    order_frequency,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(profit_margin, 2) AS profit_margin,
    ROUND(avg_discount_pct, 2) AS avg_discount_pct,

    RANK() OVER (
        ORDER BY total_profit ASC
    ) AS loss_rank

FROM customer_performance
WHERE total_profit < 0
ORDER BY total_profit ASC, customer_id
LIMIT 10;


-- 7. Customer purchasing frequency
SELECT
    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE order_frequency = 1
    ) AS one_time_customers,

    COUNT(*) FILTER (
        WHERE order_frequency > 1
    ) AS repeat_customers,

    ROUND(
        COUNT(*) FILTER (WHERE order_frequency > 1)
        * 100.0 / NULLIF(COUNT(*), 0), 2
    ) AS repeat_customer_pct,

    ROUND(AVG(order_frequency), 2) AS avg_orders_per_customer,

    ROUND(AVG(total_revenue), 2) AS avg_customer_revenue,

    ROUND(AVG(total_profit), 2) AS avg_customer_profit

FROM customer_performance;


-- 8. Calculate Recency, Frequency and Monetary scores
CREATE OR REPLACE TEMP VIEW customer_rfm_scores AS
SELECT
    *,

    LEAST(
        5,
        FLOOR(
            PERCENT_RANK() OVER (
                ORDER BY recency_days DESC
            ) * 5
        )::INT + 1
    ) AS recency_score,

    LEAST(
        5,
        FLOOR(
            PERCENT_RANK() OVER (
                ORDER BY order_frequency
            ) * 5
        )::INT + 1
    ) AS frequency_score,

    LEAST(
        5,
        FLOOR(
            PERCENT_RANK() OVER (
                ORDER BY total_revenue
            ) * 5
        )::INT + 1
    ) AS monetary_score

FROM customer_performance;


-- 9. Classify customers using RFM scores
CREATE OR REPLACE TEMP VIEW customer_segmentation AS
SELECT
    *,

    recency_score + frequency_score
        + monetary_score AS total_rfm_score,

    CASE
        WHEN recency_score >= 4
            AND frequency_score >= 4
            AND monetary_score >= 4
            THEN 'Champions'

        WHEN recency_score <= 2
            AND frequency_score >= 4
            AND monetary_score >= 4
            THEN 'At Risk'

        WHEN recency_score >= 4
            AND frequency_score >= 3
            THEN 'Recent Repeat Customers'

        WHEN recency_score <= 2
            THEN 'Inactive Customers'

        ELSE 'Other Customers'

    END AS rfm_segment

FROM customer_rfm_scores;


-- 10. Display individual customer RFM scores
SELECT
    customer_id,
    customer_name,
    recency_days,
    order_frequency,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_profit, 2) AS total_profit,
    recency_score,
    frequency_score,
    monetary_score,
    total_rfm_score,
    rfm_segment

FROM customer_segmentation
ORDER BY total_rfm_score DESC, total_profit DESC
LIMIT 20;


-- 11. Analyze financial performance by RFM segment
SELECT
    rfm_segment,
    COUNT(*) AS total_customers,

    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS customer_percentage,

    ROUND(SUM(total_revenue), 2) AS total_revenue,
    ROUND(SUM(total_profit), 2) AS total_profit,

    ROUND(
        SUM(total_profit) * 100.0
        / NULLIF(SUM(total_revenue), 0), 2
    ) AS profit_margin,

    ROUND(AVG(total_revenue), 2) AS revenue_per_customer,

    ROUND(AVG(total_profit), 2) AS profit_per_customer,

    ROUND(AVG(order_frequency), 2) AS avg_order_frequency,

    ROUND(AVG(recency_days), 2) AS avg_recency_days,

    COUNT(*) FILTER (
        WHERE total_profit < 0
    ) AS unprofitable_customers

FROM customer_segmentation
GROUP BY rfm_segment
ORDER BY total_profit DESC;


-- 12. Identify profitable customers for re-engagement
SELECT
    customer_id,
    customer_name,
    segment,
    recency_days,
    order_frequency,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(profit_margin, 2) AS profit_margin

FROM customer_segmentation
WHERE rfm_segment = 'At Risk'
    AND total_profit > 0
ORDER BY total_profit DESC, customer_id
LIMIT 10;


-- 13. Identify high-spending but unprofitable customers
SELECT
    customer_id,
    customer_name,
    rfm_segment,
    order_frequency,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(avg_discount_pct, 2) AS avg_discount_pct

FROM customer_segmentation
WHERE monetary_score >= 4
    AND total_profit < 0
ORDER BY total_profit ASC, customer_id
LIMIT 10;


-- Remove temporary views
DROP VIEW customer_segmentation;
DROP VIEW customer_rfm_scores;
DROP VIEW customer_performance;