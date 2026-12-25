-- Regional and geographic profitability analysis

-- 1. Validate regional manager assignments

SELECT DISTINCT
    o.region
FROM orders AS o
LEFT JOIN people AS p
    ON o.region = p.region
WHERE p.region IS NULL;


-- 2. Create a regional sales analysis view

CREATE OR REPLACE TEMP VIEW regional_sales AS
SELECT
    o.*,
    p.regional_manager
FROM orders AS o
LEFT JOIN people AS p
    ON o.region = p.region;


-- 3. Validate the joined dataset

SELECT
    COUNT(*) AS total_order_lines,
    COUNT(DISTINCT row_id) AS unique_row_ids,
    COUNT(DISTINCT region) AS total_regions,
    COUNT(DISTINCT regional_manager) AS total_managers,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit
FROM regional_sales;


-- 4. Regional business performance

SELECT
    region,
    regional_manager,

    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity) AS total_units_sold,

    ROUND(SUM(sales), 2) AS total_revenue,

    ROUND(SUM(profit), 2) AS total_profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(sales), 0), 2
    ) AS profit_margin,

    ROUND(
        AVG(discount) * 100.0, 2
    ) AS avg_discount_pct,

    ROUND(
        SUM(sales)
        / NULLIF(COUNT(DISTINCT order_id), 0), 2
    ) AS avg_order_value,

    ROUND(
        SUM(sales) * 100.0
        / NULLIF(SUM(SUM(sales)) OVER (), 0), 2
    ) AS revenue_contribution_pct,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(SUM(profit)) OVER (), 0), 2
    ) AS profit_contribution_pct,

    RANK() OVER (
        ORDER BY SUM(profit) DESC
    ) AS profit_rank

FROM regional_sales
GROUP BY region, regional_manager
ORDER BY profit_rank;


-- 5. Year-over-year regional performance

WITH yearly_regional_performance AS (
    SELECT
        region,
        EXTRACT(YEAR FROM order_date) AS order_year,
        SUM(sales) AS total_revenue,
        SUM(profit) AS total_profit,

        SUM(profit) * 100.0
            / NULLIF(SUM(sales), 0) AS profit_margin

    FROM regional_sales
    GROUP BY region, order_year
),

regional_comparison AS (
    SELECT
        *,

        LAG(total_revenue) OVER (
            PARTITION BY region
            ORDER BY order_year
        ) AS previous_revenue,

        LAG(total_profit) OVER (
            PARTITION BY region
            ORDER BY order_year
        ) AS previous_profit,

        LAG(profit_margin) OVER (
            PARTITION BY region
            ORDER BY order_year
        ) AS previous_margin

    FROM yearly_regional_performance
)

SELECT
    region,
    order_year,

    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(profit_margin, 2) AS profit_margin,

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
        profit_margin - previous_margin, 2
    ) AS margin_change_pp

FROM regional_comparison
ORDER BY region, order_year;


-- 6. Profitability by country

SELECT
    country_region,

    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,

    SUM(quantity) AS total_units_sold,

    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(sales), 0), 2
    ) AS profit_margin,

    ROUND(
        AVG(discount) * 100.0, 2
    ) AS avg_discount_pct

FROM regional_sales
GROUP BY country_region
ORDER BY total_profit DESC;


-- 7. Create state and province performance view

CREATE OR REPLACE TEMP VIEW state_performance AS
SELECT
    country_region,
    state_province,

    COUNT(*) AS total_order_lines,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,

    SUM(quantity) AS total_units_sold,
    SUM(sales) AS total_revenue,
    SUM(profit) AS total_profit,

    SUM(profit) * 100.0
        / NULLIF(SUM(sales), 0) AS profit_margin,

    AVG(discount) * 100.0 AS avg_discount_pct,

    COUNT(*) FILTER (
        WHERE discount >= 0.30
    ) AS high_discount_lines,

    COALESCE(
        SUM(profit) FILTER (
            WHERE discount >= 0.30
        ), 0
    ) AS high_discount_profit

FROM regional_sales
GROUP BY country_region, state_province;


-- 8. Top 10 most profitable states and provinces

SELECT
    country_region,
    state_province,
    total_orders,

    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(profit_margin, 2) AS profit_margin,
    ROUND(avg_discount_pct, 2) AS avg_discount_pct,

    RANK() OVER (
        ORDER BY total_profit DESC
    ) AS profit_rank

FROM state_performance
ORDER BY total_profit DESC, state_province
LIMIT 10;


-- 9. States and provinces generating losses

SELECT
    country_region,
    state_province,
    total_orders,

    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(profit_margin, 2) AS profit_margin,
    ROUND(avg_discount_pct, 2) AS avg_discount_pct,

    ROUND(
        high_discount_lines * 100.0
        / NULLIF(total_order_lines, 0), 2
    ) AS high_discount_line_pct,

    ROUND(
        high_discount_profit, 2
    ) AS high_discount_profit,

    RANK() OVER (
        ORDER BY total_profit ASC
    ) AS loss_rank

FROM state_performance
WHERE total_profit < 0
ORDER BY total_profit ASC, state_province;


-- 10. Financial impact of loss-making states

SELECT
    COUNT(*) AS total_states_provinces,

    COUNT(*) FILTER (
        WHERE total_profit > 0
    ) AS profitable_states,

    COUNT(*) FILTER (
        WHERE total_profit < 0
    ) AS loss_making_states,

    COUNT(*) FILTER (
        WHERE total_profit = 0
    ) AS break_even_states,

    ROUND(
        COUNT(*) FILTER (WHERE total_profit < 0)
        * 100.0 / NULLIF(COUNT(*), 0), 2
    ) AS loss_making_state_pct,

    ROUND(
        SUM(total_profit) FILTER (
            WHERE total_profit > 0
        ), 2
    ) AS positive_state_profit,

    ROUND(
        SUM(total_profit) FILTER (
            WHERE total_profit < 0
        ), 2
    ) AS total_state_losses,

    ROUND(
        SUM(total_profit), 2
    ) AS actual_profit

FROM state_performance;


-- 11. Geographic concentration of state-level losses

WITH ranked_state_losses AS (
    SELECT
        country_region,
        state_province,
        ABS(total_profit) AS total_loss,

        SUM(ABS(total_profit)) OVER (
            ORDER BY total_profit ASC,
                     country_region,
                     state_province
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_loss,

        SUM(ABS(total_profit)) OVER () AS overall_loss

    FROM state_performance
    WHERE total_profit < 0
)

SELECT
    country_region,
    state_province,
    ROUND(total_loss, 2) AS total_loss,

    ROUND(
        total_loss * 100.0
        / NULLIF(overall_loss, 0), 2
    ) AS loss_contribution_pct,

    ROUND(
        cumulative_loss * 100.0
        / NULLIF(overall_loss, 0), 2
    ) AS cumulative_loss_pct

FROM ranked_state_losses
ORDER BY total_loss DESC, country_region, state_province;


-- 12. Create city-level performance view

CREATE OR REPLACE TEMP VIEW city_performance AS
SELECT
    country_region,
    state_province,
    city,

    COUNT(*) AS total_order_lines,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,

    SUM(sales) AS total_revenue,
    SUM(profit) AS total_profit,

    SUM(profit) * 100.0
        / NULLIF(SUM(sales), 0) AS profit_margin,

    AVG(discount) * 100.0 AS avg_discount_pct

FROM regional_sales
GROUP BY country_region, state_province, city;


-- 13. Top 10 most profitable cities

SELECT
    country_region,
    state_province,
    city,
    total_orders,
    total_customers,

    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(profit_margin, 2) AS profit_margin,

    RANK() OVER (
        ORDER BY total_profit DESC
    ) AS profit_rank

FROM city_performance
ORDER BY total_profit DESC, state_province, city
LIMIT 10;


-- 14. Top 10 loss-making cities

SELECT
    country_region,
    state_province,
    city,
    total_order_lines,
    total_orders,

    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(profit_margin, 2) AS profit_margin,
    ROUND(avg_discount_pct, 2) AS avg_discount_pct,

    RANK() OVER (
        ORDER BY total_profit ASC
    ) AS loss_rank

FROM city_performance
WHERE total_profit < 0
ORDER BY total_profit ASC, state_province, city
LIMIT 10;


-- 15. Overall city profitability

SELECT
    COUNT(*) AS total_cities,

    COUNT(*) FILTER (
        WHERE total_profit > 0
    ) AS profitable_cities,

    COUNT(*) FILTER (
        WHERE total_profit < 0
    ) AS loss_making_cities,

    ROUND(
        COUNT(*) FILTER (WHERE total_profit < 0)
        * 100.0 / NULLIF(COUNT(*), 0), 2
    ) AS loss_making_city_pct,

    ROUND(
        SUM(total_profit) FILTER (
            WHERE total_profit < 0
        ), 2
    ) AS total_city_losses

FROM city_performance;


-- 16. Regional exposure to high discounts

SELECT
    region,

    COUNT(*) AS total_order_lines,

    COUNT(*) FILTER (
        WHERE discount >= 0.30
    ) AS high_discount_lines,

    ROUND(
        COUNT(*) FILTER (WHERE discount >= 0.30)
        * 100.0 / NULLIF(COUNT(*), 0), 2
    ) AS high_discount_line_pct,

    ROUND(
        COALESCE(
            SUM(profit) FILTER (
                WHERE discount >= 0.30
            ), 0
        ), 2
    ) AS high_discount_profit,

    ROUND(
        SUM(profit) FILTER (
            WHERE discount < 0.30
        ), 2
    ) AS low_discount_profit,

    ROUND(
        SUM(profit), 2
    ) AS total_profit

FROM regional_sales
GROUP BY region
ORDER BY high_discount_line_pct DESC;


-- 17. Product categories contributing to state-level losses

WITH state_category_performance AS (
    SELECT
        country_region,
        state_province,
        category,

        SUM(sales) AS total_revenue,
        SUM(profit) AS total_profit,

        AVG(discount) * 100.0 AS avg_discount_pct

    FROM regional_sales
    GROUP BY country_region, state_province, category
),

ranked_categories AS (
    SELECT
        *,

        RANK() OVER (
            PARTITION BY country_region, state_province
            ORDER BY total_profit ASC
        ) AS loss_rank

    FROM state_category_performance
    WHERE total_profit < 0
)

SELECT
    r.country_region,
    r.state_province,
    r.category,

    ROUND(r.total_revenue, 2) AS total_revenue,
    ROUND(r.total_profit, 2) AS total_profit,
    ROUND(r.avg_discount_pct, 2) AS avg_discount_pct,

    r.loss_rank

FROM ranked_categories AS r
JOIN state_performance AS s
    ON r.country_region = s.country_region
    AND r.state_province = s.state_province

WHERE r.loss_rank = 1
    AND s.total_profit < 0

ORDER BY r.total_profit ASC;


-- Remove temporary views

DROP VIEW city_performance;
DROP VIEW state_performance;
DROP VIEW regional_sales;