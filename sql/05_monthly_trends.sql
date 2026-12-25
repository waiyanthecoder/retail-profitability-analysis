SELECT 
    date_trunc('month', order_date)::DATE AS order_month,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin,
    COUNT(DISTINCT order_id) AS total_orders,
    Count(DISTINCT customer_id) AS total_customers,
    ROUND(SUM(sales) / NULLIF(COUNT(DISTINCT order_id), 0), 2) AS avg_order_value
FROM orders
GROUP BY order_month
ORDER BY order_month;


-- Month-over-Month (MoM) Growth Analysis

WITH monthly_performance AS (
    SELECT
        DATE_TRUNC('month', order_date)::DATE AS order_month,
        SUM(sales) AS total_revenue,
        SUM(profit) AS total_profit,
        COUNT(DISTINCT order_id) AS total_orders
    FROM orders
    GROUP BY order_month
),

monthly_comparison AS (
    SELECT
        order_month,
        total_revenue,
        total_profit,
        total_orders,
        LAG(total_revenue) OVER (ORDER BY order_month) AS previous_revenue,
        LAG(total_profit) OVER (ORDER BY order_month) AS previous_profit,
        LAG(total_orders) OVER (ORDER BY order_month) AS previous_orders
    FROM monthly_performance
)

SELECT
    order_month,

    ROUND(
        (total_revenue - previous_revenue) * 100.0
        / NULLIF(previous_revenue, 0), 2
    ) AS revenue_growth_pct,

    CASE
        WHEN previous_profit > 0 THEN
            ROUND(
                (total_profit - previous_profit) * 100.0
                / previous_profit, 2
            )
        ELSE NULL
    END AS profit_growth_pct,

    ROUND(
        (total_orders - previous_orders) * 100.0
        / NULLIF(previous_orders, 0), 2
    ) AS order_growth_pct,

    ROUND(total_profit - previous_profit, 2)
    AS profit_change,

    CASE
        WHEN previous_profit IS NULL THEN 'No Previous Data'
        WHEN previous_profit < 0 AND total_profit > 0 THEN 'Loss to Profit'
        WHEN previous_profit > 0 AND total_profit < 0 THEN 'Profit to Loss'
        WHEN total_profit > previous_profit THEN 'Improved'
        WHEN total_profit < previous_profit THEN 'Declined'
        ELSE 'Unchanged'
    END AS profit_status

FROM monthly_comparison
ORDER BY order_month;


-- Three-month moving average analysis
WITH monthly_performance AS (
    SELECT
        DATE_TRUNC('month', order_date)::DATE AS order_month,
        SUM(sales) AS total_revenue,
        SUM(profit) AS total_profit
    FROM orders
    GROUP BY order_month
)
SELECT
    order_month,
    total_revenue,
    total_profit,
    ROUND(AVG(total_revenue) OVER (
        ORDER BY order_month
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS three_month_avg_revenue,
    ROUND(AVG(total_profit) OVER (
        ORDER BY order_month
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS three_month_avg_profit
FROM monthly_performance
ORDER BY order_month;



-- Seasonality analysis: average monthly performance across years

WITH monthly_performance AS (
    SELECT
        DATE_TRUNC('month', order_date)::DATE AS order_month,
        SUM(sales) AS total_revenue,
        SUM(profit) AS total_profit,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(quantity) AS total_units_sold
    FROM orders
    GROUP BY order_month
)

SELECT
    EXTRACT(MONTH FROM order_month) AS month_number,
    TO_CHAR(order_month, 'FMMonth') AS month_name,
    ROUND(AVG(total_revenue), 2) AS avg_monthly_revenue,
    ROUND(AVG(total_profit), 2) AS avg_monthly_profit,
    ROUND(AVG(total_orders), 2) AS avg_monthly_orders,
    ROUND(AVG(total_units_sold), 2) AS avg_monthly_units
FROM monthly_performance
GROUP BY month_number, month_name
ORDER BY month_number;