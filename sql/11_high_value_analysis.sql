-- High-value sales and statistical outlier analysis

-- 1. Calculate sales quartiles and IQR boundaries

CREATE OR REPLACE TEMP VIEW sales_thresholds AS

WITH sales_quartiles AS (
    SELECT
        (
            PERCENTILE_CONT(0.25)
            WITHIN GROUP (ORDER BY sales)
        )::NUMERIC AS q1,

        (
            PERCENTILE_CONT(0.50)
            WITHIN GROUP (ORDER BY sales)
        )::NUMERIC AS median_sales,

        (
            PERCENTILE_CONT(0.75)
            WITHIN GROUP (ORDER BY sales)
        )::NUMERIC AS q3

    FROM orders
)

SELECT
    q1,
    median_sales,
    q3,

    q3 - q1 AS iqr,

    q1 - 1.5 * (q3 - q1) AS lower_bound,

    q3 + 1.5 * (q3 - q1) AS upper_bound

FROM sales_quartiles;


-- 2. Display statistical thresholds

SELECT
    ROUND(q1, 2) AS q1,
    ROUND(median_sales, 2) AS median_sales,
    ROUND(q3, 2) AS q3,
    ROUND(iqr, 2) AS iqr,
    ROUND(lower_bound, 2) AS lower_bound,
    ROUND(upper_bound, 2) AS upper_bound

FROM sales_thresholds;


-- 3. Classify individual order lines

CREATE OR REPLACE TEMP VIEW classified_sales AS

SELECT
    o.*,

    CASE
        WHEN o.sales > t.upper_bound
            THEN 'High Value'

        WHEN o.sales < t.lower_bound
            THEN 'Low Outlier'

        ELSE 'Regular'

    END AS sales_classification,

    CASE
        WHEN o.sales > t.upper_bound THEN 1
        ELSE 0
    END AS high_value_flag

FROM orders AS o
CROSS JOIN sales_thresholds AS t;


-- 4. Validate outlier classification

SELECT
    COUNT(*) AS total_order_lines,

    COUNT(*) FILTER (
        WHERE sales_classification = 'High Value'
    ) AS high_value_lines,

    COUNT(*) FILTER (
        WHERE sales_classification = 'Regular'
    ) AS regular_lines,

    COUNT(*) FILTER (
        WHERE sales_classification = 'Low Outlier'
    ) AS low_outlier_lines,

    ROUND(
        AVG(high_value_flag) * 100.0, 2
    ) AS high_value_line_pct

FROM classified_sales;


-- 5. Compare financial performance by sales classification

SELECT
    sales_classification,

    COUNT(*) AS total_order_lines,

    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(DISTINCT customer_id) AS total_customers,

    SUM(quantity) AS total_units,

    ROUND(
        COUNT(*) * 100.0
        / SUM(COUNT(*)) OVER (), 2
    ) AS order_line_share_pct,

    ROUND(SUM(sales), 2) AS total_revenue,

    ROUND(SUM(profit), 2) AS total_profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(sales), 0), 2
    ) AS profit_margin,

    ROUND(
        SUM(sales) * 100.0
        / NULLIF(SUM(SUM(sales)) OVER (), 0), 2
    ) AS revenue_contribution_pct,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(SUM(profit)) OVER (), 0), 2
    ) AS profit_contribution_pct,

    ROUND(
        AVG(discount) * 100.0, 2
    ) AS avg_discount_pct,

    COUNT(*) FILTER (
        WHERE profit < 0
    ) AS loss_making_lines,

    ROUND(
        COUNT(*) FILTER (WHERE profit < 0)
        * 100.0 / NULLIF(COUNT(*), 0), 2
    ) AS loss_making_line_pct

FROM classified_sales
GROUP BY sales_classification
ORDER BY total_revenue DESC;


-- 6. High-value sales performance by category

SELECT
    category,

    COUNT(*) AS high_value_lines,

    COUNT(DISTINCT customer_id) AS total_customers,

    ROUND(SUM(sales), 2) AS total_revenue,

    ROUND(SUM(profit), 2) AS total_profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(sales), 0), 2
    ) AS profit_margin,

    ROUND(
        AVG(discount) * 100.0, 2
    ) AS avg_discount_pct,

    COUNT(*) FILTER (
        WHERE profit < 0
    ) AS loss_making_lines,

    ROUND(
        COUNT(*) FILTER (WHERE profit < 0)
        * 100.0 / NULLIF(COUNT(*), 0), 2
    ) AS loss_making_line_pct,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(SUM(profit)) OVER (), 0), 2
    ) AS high_value_profit_share_pct

FROM classified_sales
WHERE high_value_flag = 1
GROUP BY category
ORDER BY total_profit DESC;


-- 7. High-value sales performance by sub-category

SELECT
    category,
    sub_category,

    COUNT(*) AS high_value_lines,

    ROUND(SUM(sales), 2) AS total_revenue,

    ROUND(SUM(profit), 2) AS total_profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(sales), 0), 2
    ) AS profit_margin,

    ROUND(
        AVG(discount) * 100.0, 2
    ) AS avg_discount_pct,

    RANK() OVER (
        ORDER BY SUM(profit) DESC
    ) AS profit_rank

FROM classified_sales
WHERE high_value_flag = 1
GROUP BY category, sub_category
ORDER BY profit_rank;


-- 8. Annual high-value sales contribution

SELECT
    EXTRACT(YEAR FROM order_date) AS order_year,

    COUNT(*) AS total_order_lines,

    SUM(high_value_flag) AS high_value_lines,

    ROUND(
        AVG(high_value_flag) * 100.0, 2
    ) AS high_value_line_pct,

    ROUND(
        SUM(sales) FILTER (
            WHERE high_value_flag = 1
        ), 2
    ) AS high_value_revenue,

    ROUND(
        SUM(profit) FILTER (
            WHERE high_value_flag = 1
        ), 2
    ) AS high_value_profit,

    ROUND(
        SUM(sales) FILTER (
            WHERE high_value_flag = 1
        ) * 100.0
        / NULLIF(SUM(sales), 0), 2
    ) AS revenue_contribution_pct,

    ROUND(
        SUM(profit) FILTER (
            WHERE high_value_flag = 1
        ) * 100.0
        / NULLIF(SUM(profit), 0), 2
    ) AS profit_contribution_pct

FROM classified_sales
GROUP BY order_year
ORDER BY order_year;


-- 9. Regional high-value sales performance

SELECT
    region,

    COUNT(*) AS high_value_lines,

    ROUND(SUM(sales), 2) AS total_revenue,

    ROUND(SUM(profit), 2) AS total_profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(sales), 0), 2
    ) AS profit_margin,

    ROUND(
        AVG(discount) * 100.0, 2
    ) AS avg_discount_pct,

    COUNT(*) FILTER (
        WHERE profit < 0
    ) AS loss_making_lines

FROM classified_sales
WHERE high_value_flag = 1
GROUP BY region
ORDER BY total_profit DESC;


-- 10. High-value customer performance

CREATE OR REPLACE TEMP VIEW high_value_customers AS

SELECT
    customer_id,
    customer_name,
    segment,

    COUNT(*) AS high_value_lines,

    COUNT(DISTINCT order_id) AS high_value_orders,

    SUM(sales) AS high_value_revenue,

    SUM(profit) AS high_value_profit,

    SUM(profit) * 100.0
        / NULLIF(SUM(sales), 0) AS profit_margin

FROM classified_sales
WHERE high_value_flag = 1
GROUP BY customer_id, customer_name, segment;


-- 11. Top 10 customers by high-value profit

SELECT
    customer_id,
    customer_name,
    segment,
    high_value_lines,
    high_value_orders,

    ROUND(high_value_revenue, 2) AS high_value_revenue,

    ROUND(high_value_profit, 2) AS high_value_profit,

    ROUND(profit_margin, 2) AS profit_margin,

    RANK() OVER (
        ORDER BY high_value_profit DESC
    ) AS profit_rank

FROM high_value_customers
ORDER BY high_value_profit DESC, customer_id
LIMIT 10;


-- 12. High-value customer concentration

WITH ranked_customers AS (
    SELECT
        *,

        ROW_NUMBER() OVER (
            ORDER BY high_value_revenue DESC, customer_id
        ) AS revenue_rank,

        ROW_NUMBER() OVER (
            ORDER BY high_value_profit DESC, customer_id
        ) AS profit_rank

    FROM high_value_customers
)

SELECT
    COUNT(*) AS total_high_value_customers,

    ROUND(
        COUNT(*) * 100.0
        / NULLIF(
            (SELECT COUNT(DISTINCT customer_id) FROM orders),
            0
        ), 2
    ) AS customer_coverage_pct,

    ROUND(
        SUM(high_value_revenue) FILTER (
            WHERE revenue_rank <= 10
        ), 2
    ) AS top_10_customer_revenue,

    ROUND(
        SUM(high_value_revenue) FILTER (
            WHERE revenue_rank <= 10
        ) * 100.0
        / NULLIF(SUM(high_value_revenue), 0), 2
    ) AS top_10_revenue_share_pct,

    ROUND(
        SUM(high_value_profit) FILTER (
            WHERE profit_rank <= 10
        ), 2
    ) AS top_10_customer_profit,

    ROUND(
        SUM(high_value_profit) FILTER (
            WHERE profit_rank <= 10
        ) * 100.0
        / NULLIF(SUM(high_value_profit), 0), 2
    ) AS top_10_profit_share_pct

FROM ranked_customers;


-- 13. Compare discount effectiveness for high-value lines

SELECT
    CASE
        WHEN discount = 0 THEN 'A. No discount'
        WHEN discount > 0 AND discount < 0.30
            THEN 'B. Below 30%'
        WHEN discount >= 0.30
            THEN 'C. 30% and above'
        ELSE 'D. Review discount'
    END AS discount_band,

    COUNT(*) AS high_value_lines,

    ROUND(SUM(sales), 2) AS total_revenue,

    ROUND(SUM(profit), 2) AS total_profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(sales), 0), 2
    ) AS profit_margin,

    ROUND(
        COUNT(*) FILTER (WHERE profit < 0)
        * 100.0 / NULLIF(COUNT(*), 0), 2
    ) AS loss_making_line_pct

FROM classified_sales
WHERE high_value_flag = 1
GROUP BY discount_band
ORDER BY discount_band;


-- 14. Compare return exposure at the order level

WITH order_classification AS (
    SELECT
        order_id,

        MAX(high_value_flag) AS contains_high_value_line,

        SUM(sales) AS order_revenue,

        SUM(profit) AS order_profit

    FROM classified_sales
    GROUP BY order_id
),

return_comparison AS (
    SELECT
        o.*,

        CASE
            WHEN r.order_id IS NOT NULL THEN 1
            ELSE 0
        END AS return_flag

    FROM order_classification AS o

    LEFT JOIN (
        SELECT DISTINCT order_id
        FROM returns
        WHERE returned = 'Yes'
    ) AS r

        ON o.order_id = r.order_id
)

SELECT
    CASE
        WHEN contains_high_value_line = 1
            THEN 'Contains High-Value Line'
        ELSE 'Regular Lines Only'
    END AS order_classification,

    COUNT(*) AS total_orders,

    SUM(return_flag) AS returned_orders,

    ROUND(
        AVG(return_flag) * 100.0, 2
    ) AS return_rate_pct,

    ROUND(
        SUM(order_revenue) FILTER (
            WHERE return_flag = 1
        ), 2
    ) AS associated_order_revenue,

    ROUND(
        SUM(order_revenue) FILTER (
            WHERE return_flag = 1
        ) * 100.0
        / NULLIF(SUM(order_revenue), 0), 2
    ) AS revenue_exposure_pct

FROM return_comparison
GROUP BY order_classification
ORDER BY return_rate_pct DESC;


-- 15. Top 10 largest loss-making high-value order lines

SELECT
    row_id,
    order_id,
    order_date,
    category,
    sub_category,
    product_name,

    ROUND(sales, 2) AS revenue,

    ROUND(profit, 2) AS profit,

    ROUND(discount * 100.0, 2) AS discount_pct,

    ROUND(
        profit * 100.0 / NULLIF(sales, 0), 2
    ) AS profit_margin

FROM classified_sales
WHERE high_value_flag = 1
    AND profit < 0
ORDER BY profit ASC, row_id
LIMIT 10;


-- Remove temporary views

DROP VIEW high_value_customers;
DROP VIEW classified_sales;
DROP VIEW sales_thresholds;