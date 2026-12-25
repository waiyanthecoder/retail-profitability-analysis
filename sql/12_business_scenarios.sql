-- Business scenario modeling and profit improvement analysis

-- 1. Establish historical financial performance

CREATE OR REPLACE TEMP VIEW financial_baseline AS

SELECT
    SUM(sales) AS total_revenue,

    SUM(profit) AS total_profit,

    SUM(profit) * 100.0
        / NULLIF(SUM(sales), 0) AS profit_margin,

    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(DISTINCT customer_id) AS total_customers,

    SUM(quantity) AS total_units_sold

FROM orders;


SELECT
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(profit_margin, 2) AS profit_margin,
    total_orders,
    total_customers,
    total_units_sold

FROM financial_baseline;


-- 2. Validate discount assumptions before price reconstruction

SELECT
    COUNT(*) AS total_order_lines,

    COUNT(*) FILTER (
        WHERE discount IS NULL
            OR discount < 0
            OR discount >= 1
    ) AS invalid_discount_records,

    COUNT(*) FILTER (
        WHERE discount >= 0.30 AND discount < 1
    ) AS eligible_high_discount_lines,

    ROUND(MIN(discount) * 100.0, 2) AS minimum_discount_pct,

    ROUND(MAX(discount) * 100.0, 2) AS maximum_discount_pct

FROM orders;


-- 3. Calculate historical product-level losses

CREATE OR REPLACE TEMP VIEW product_loss_baseline AS

WITH product_performance AS (
    SELECT
        category,
        sub_category,
        product_id,
        product_name,
        SUM(profit) AS total_profit

    FROM orders

    GROUP BY
        category,
        sub_category,
        product_id,
        product_name
)

SELECT
    COUNT(*) AS loss_making_products,

    ABS(SUM(total_profit)) AS total_product_losses

FROM product_performance
WHERE total_profit < 0;


-- 4. Scenario A: Recover a proportion of product losses
-- Assume unchanged revenue and no additional implementation costs

WITH recovery_scenarios AS (
    SELECT *
    FROM (
        VALUES
            (0.00),
            (0.10),
            (0.25),
            (0.50)
    ) AS s(recovery_rate)
)

SELECT
    ROUND(s.recovery_rate * 100, 2)
        AS recovery_rate_pct,

    p.loss_making_products,

    ROUND(p.total_product_losses, 2)
        AS historical_product_losses,

    ROUND(b.total_profit, 2)
        AS historical_profit,

    ROUND(
        p.total_product_losses * s.recovery_rate, 2
    ) AS additional_profit,

    ROUND(
        b.total_profit
        + p.total_product_losses * s.recovery_rate,
        2
    ) AS projected_profit,

    ROUND(
        (
            b.total_profit
            + p.total_product_losses * s.recovery_rate
        ) * 100.0
        / NULLIF(b.total_revenue, 0),
        2
    ) AS projected_margin_pct,

    ROUND(
        p.total_product_losses
        * s.recovery_rate
        * 100.0
        / NULLIF(b.total_profit, 0),
        2
    ) AS profit_improvement_pct

FROM financial_baseline AS b
CROSS JOIN product_loss_baseline AS p
CROSS JOIN recovery_scenarios AS s

ORDER BY s.recovery_rate;


-- 5. Establish Furniture financial baseline

CREATE OR REPLACE TEMP VIEW furniture_baseline AS

SELECT
    SUM(sales) AS furniture_revenue,

    SUM(profit) AS furniture_profit,

    SUM(profit) * 100.0
        / NULLIF(SUM(sales), 0) AS furniture_margin

FROM orders
WHERE category = 'Furniture';


-- 6. Scenario B: Improve Furniture profitability
-- Assume Furniture revenue remains constant

WITH margin_scenarios AS (
    SELECT *
    FROM (
        VALUES
            (0.05),
            (0.08),
            (0.10)
    ) AS s(target_margin)
)

SELECT
    ROUND(f.furniture_revenue, 2)
        AS furniture_revenue,

    ROUND(f.furniture_profit, 2)
        AS current_furniture_profit,

    ROUND(f.furniture_margin, 2)
        AS current_margin_pct,

    ROUND(s.target_margin * 100.0, 2)
        AS target_margin_pct,

    ROUND(
        f.furniture_revenue * s.target_margin,
        2
    ) AS projected_furniture_profit,

    ROUND(
        f.furniture_revenue * s.target_margin
        - f.furniture_profit,
        2
    ) AS additional_profit,

    ROUND(
        b.total_profit
        - f.furniture_profit
        + f.furniture_revenue * s.target_margin,
        2
    ) AS projected_company_profit,

    ROUND(
        (
            b.total_profit
            - f.furniture_profit
            + f.furniture_revenue * s.target_margin
        ) * 100.0
        / NULLIF(b.total_revenue, 0),
        2
    ) AS projected_company_margin_pct

FROM financial_baseline AS b
CROSS JOIN furniture_baseline AS f
CROSS JOIN margin_scenarios AS s

ORDER BY s.target_margin;


-- 7. Reconstruct estimated pre-discount sales
-- Assumption: recorded sales are after discounts

CREATE OR REPLACE TEMP VIEW high_discount_baseline AS

SELECT
    row_id,
    order_id,
    category,
    sub_category,
    product_id,
    sales,
    profit,
    quantity,
    discount,

    sales / NULLIF(1 - discount, 0)
        AS estimated_original_sales,

    sales - profit
        AS implied_cost

FROM orders
WHERE discount >= 0.30
    AND discount < 1;


-- 8. Validate high-discount financial baseline

SELECT
    COUNT(*) AS high_discount_lines,

    ROUND(SUM(sales), 2)
        AS recorded_revenue,

    ROUND(SUM(profit), 2)
        AS recorded_profit,

    ROUND(SUM(estimated_original_sales), 2)
        AS estimated_original_sales,

    ROUND(
        SUM(estimated_original_sales) - SUM(sales),
        2
    ) AS estimated_discount_amount,

    ROUND(SUM(implied_cost), 2)
        AS implied_total_cost

FROM high_discount_baseline;


-- 9. Scenario C: Reduce high discounts
-- Only transactions discounted by at least 30% are affected
-- Assume unchanged demand and unchanged costs

WITH discount_scenarios AS (
    SELECT *
    FROM (
        VALUES
            (0.00),
            (0.05),
            (0.10)
    ) AS s(discount_reduction)
),

scenario_results AS (
    SELECT
        s.discount_reduction,

        SUM(h.sales) AS current_revenue,

        SUM(h.profit) AS current_profit,

        SUM(
            h.estimated_original_sales
            * (1 - (h.discount - s.discount_reduction))
        ) AS projected_revenue,

        SUM(h.implied_cost) AS total_cost

    FROM high_discount_baseline AS h
    CROSS JOIN discount_scenarios AS s

    GROUP BY s.discount_reduction
)

SELECT
    ROUND(s.discount_reduction * 100, 2)
        AS discount_reduction_pp,

    ROUND(s.current_revenue, 2)
        AS current_high_discount_revenue,

    ROUND(s.projected_revenue, 2)
        AS projected_high_discount_revenue,

    ROUND(
        s.projected_revenue - s.current_revenue,
        2
    ) AS additional_revenue,

    ROUND(
        s.projected_revenue - s.total_cost,
        2
    ) AS projected_high_discount_profit,

    ROUND(
        b.total_profit
        + s.projected_revenue
        - s.current_revenue,
        2
    ) AS projected_company_profit,

    ROUND(
        (
            b.total_profit
            + s.projected_revenue
            - s.current_revenue
        ) * 100.0
        / NULLIF(
            b.total_revenue
            + s.projected_revenue
            - s.current_revenue,
            0
        ),
        2
    ) AS projected_company_margin_pct

FROM scenario_results AS s
CROSS JOIN financial_baseline AS b

ORDER BY s.discount_reduction;


-- 10. Scenario D: Discount and demand sensitivity
-- Conservative stress test:
-- affected sales volume declines while total costs remain fixed

WITH discount_scenarios AS (
    SELECT *
    FROM (
        VALUES
            (0.05),
            (0.10)
    ) AS s(discount_reduction)
),

demand_scenarios AS (
    SELECT *
    FROM (
        VALUES
            (0.00),
            (0.10),
            (0.20)
    ) AS d(demand_decline)
),

scenario_results AS (
    SELECT
        s.discount_reduction,
        d.demand_decline,

        SUM(h.sales) AS current_revenue,

        SUM(
            h.estimated_original_sales
            * (1 - (h.discount - s.discount_reduction))
            * (1 - d.demand_decline)
        ) AS projected_revenue

    FROM high_discount_baseline AS h

    CROSS JOIN discount_scenarios AS s
    CROSS JOIN demand_scenarios AS d

    GROUP BY
        s.discount_reduction,
        d.demand_decline
)

SELECT
    ROUND(s.discount_reduction * 100, 2)
        AS discount_reduction_pp,

    ROUND(s.demand_decline * 100, 2)
        AS demand_decline_pct,

    ROUND(
        b.total_revenue
        - s.current_revenue
        + s.projected_revenue,
        2
    ) AS projected_company_revenue,

    ROUND(
        s.projected_revenue - s.current_revenue,
        2
    ) AS profit_change,

    ROUND(
        b.total_profit
        - s.current_revenue
        + s.projected_revenue,
        2
    ) AS projected_company_profit,

    ROUND(
        (
            b.total_profit
            - s.current_revenue
            + s.projected_revenue
        ) * 100.0
        / NULLIF(
            b.total_revenue
            - s.current_revenue
            + s.projected_revenue,
            0
        ),
        2
    ) AS projected_margin_pct,

    CASE
        WHEN s.projected_revenue > s.current_revenue
            THEN 'Profit Improvement'

        WHEN s.projected_revenue < s.current_revenue
            THEN 'Profit Decline'

        ELSE 'No Change'

    END AS scenario_result

FROM scenario_results AS s
CROSS JOIN financial_baseline AS b

ORDER BY
    s.discount_reduction,
    s.demand_decline;


-- 11. Calculate break-even demand decline
-- Assume total costs remain unchanged

WITH discount_scenarios AS (
    SELECT *
    FROM (
        VALUES
            (0.05),
            (0.10)
    ) AS s(discount_reduction)
),

projected_sales AS (
    SELECT
        s.discount_reduction,

        SUM(h.sales) AS current_revenue,

        SUM(
            h.estimated_original_sales
            * (1 - (h.discount - s.discount_reduction))
        ) AS projected_revenue

    FROM high_discount_baseline AS h
    CROSS JOIN discount_scenarios AS s

    GROUP BY s.discount_reduction
)

SELECT
    ROUND(discount_reduction * 100, 2)
        AS discount_reduction_pp,

    ROUND(current_revenue, 2)
        AS current_revenue,

    ROUND(projected_revenue, 2)
        AS projected_revenue,

    ROUND(
        (
            1 - current_revenue
            / NULLIF(projected_revenue, 0)
        ) * 100.0,
        2
    ) AS break_even_demand_decline_pct

FROM projected_sales
ORDER BY discount_reduction;


-- 12. Potential benefit of discount reductions by category
-- Assume unchanged demand and costs

SELECT
    category,

    COUNT(*) AS affected_order_lines,

    ROUND(SUM(sales), 2)
        AS current_revenue,

    ROUND(SUM(profit), 2)
        AS current_profit,

    ROUND(
        SUM(estimated_original_sales) * 0.05,
        2
    ) AS potential_profit_gain_5pp,

    ROUND(
        SUM(estimated_original_sales) * 0.10,
        2
    ) AS potential_profit_gain_10pp

FROM high_discount_baseline
GROUP BY category
ORDER BY potential_profit_gain_10pp DESC;


-- Remove temporary views

DROP VIEW high_discount_baseline;
DROP VIEW furniture_baseline;
DROP VIEW product_loss_baseline;
DROP VIEW financial_baseline;