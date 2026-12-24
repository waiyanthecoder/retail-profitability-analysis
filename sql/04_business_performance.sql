SELECT
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2)
        AS profit_margin,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(sales) / NULLIF(COUNT(DISTINCT order_id), 0), 2)
        AS avg_order_value,
    ROUND(SUM(sales) / NULLIF(COUNT(DISTINCT customer_id), 0), 2)
        AS revenue_per_customer
FROM orders;


-- Yearly business performance
Select 
    Extract(year from order_date) as order_year,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2)
        AS profit_margin,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales) / NULLIF(COUNT(DISTINCT order_id), 0), 2)
        AS avg_order_value,
    ROUND(SUM(sales) / NULLIF(COUNT(DISTINCT customer_id), 0), 2)
        AS revenue_per_customer
FROM orders
GROUP BY order_year
ORDER BY order_year;

WITH yearly_performance AS (
    SELECT
        Extract(year from order_date) as order_year,
        SUM(sales) AS total_revenue,
        SUM(profit) AS total_profit,
        Count(DISTINCT order_id) AS total_orders
    FROM orders
    GROUP BY order_year
), yearly_comparison AS (
    SELECT
    order_year,
    total_revenue,
    LAG(total_revenue) OVER (ORDER BY order_year) AS previous_revenue,
    total_profit,
    LAG(total_profit) OVER (ORDER BY order_year) AS previous_profit,
    total_orders,
    LAG(total_orders) OVER (ORDER BY order_year) AS previous_orders
FROM yearly_performance
)
SELECT
    order_year,
    ROUND(
        (total_revenue - previous_revenue) * 100.0
        / NULLIF(previous_revenue, 0), 2
    ) AS revenue_growth_pct,

    ROUND(
        (total_profit - previous_profit) * 100.0
        / NULLIF(previous_profit, 0), 2
    ) AS profit_growth_pct,

    ROUND(
        (total_orders - previous_orders) * 100.0
        / NULLIF(previous_orders, 0), 2
    ) AS order_growth_pct

FROM yearly_comparison
ORDER BY order_year;

