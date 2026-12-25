SELECT
    category,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) *100.0 / NULLIF(SUM(sales), 0), 2) AS profit_margin,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS total_units_sold,
    COUNT(DISTINCT product_id) AS unique_products,
    ROUND(AVG(discount) * 100.0, 2) AS avg_discount_pct
FROM orders
GROUP BY category
ORDER BY total_profit DESC;


-- Sub-category profitability and performance ranking
WITH subcategory_performance AS (
    SELECT
        category,
        sub_category,
        SUM(sales) AS total_revenue,
        SUM(profit) AS total_profit,
        SUM(profit) * 100.0 / NULLIF(SUM(sales), 0) AS profit_margin,
        SUM(quantity) AS total_units_sold,
        AVG(discount) * 100.0 AS avg_discount_pct
    FROM orders
    GROUP BY category, sub_category
)

SELECT
    category,
    sub_category,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(profit_margin, 2) AS profit_margin,
    total_units_sold,
    ROUND(avg_discount_pct, 2) AS avg_discount_pct,

    RANK() OVER (
        ORDER BY total_revenue DESC
    ) AS revenue_rank,

    RANK() OVER (
        ORDER BY total_profit DESC
    ) AS profit_rank,

    RANK() OVER (
        ORDER BY profit_margin DESC NULLS LAST
    ) AS margin_rank,
    RANK() OVER (
        PARTITION BY category
        ORDER BY total_profit DESC
    ) AS category_profit_rank

FROM subcategory_performance
ORDER BY category,category_profit_rank;


-- Top 10 loss-making products
WITH product_performance AS (
    SELECT
        category,
        sub_category,
        product_id,
        product_name,
        SUM(sales) AS total_revenue,
        SUM(profit) AS total_profit,
        SUM(quantity) AS total_units_sold,
        COUNT(DISTINCT order_id) AS total_orders,
        AVG(discount) * 100.0 AS avg_discount_pct
    FROM orders
    GROUP BY
        category,
        sub_category,
        product_id,
        product_name
)
SELECT
    category,
    sub_category,
    product_id,
    product_name,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(
        total_profit * 100.0 / NULLIF(total_revenue, 0),
        2
    ) AS profit_margin,
    total_units_sold,
    total_orders,
    ROUND(avg_discount_pct, 2) AS avg_discount_pct,
    RANK() OVER (
        ORDER BY total_profit ASC
    ) AS loss_rank
FROM product_performance
WHERE total_profit < 0
ORDER BY total_profit ASC, product_id, product_name
LIMIT 10;


-- Financial impact of loss-making products
WITH product_performance AS (
    SELECT
        category,
        sub_category,
        product_id,
        product_name,
        SUM(sales) AS total_revenue,
        SUM(profit) AS total_profit
    FROM orders
    GROUP BY
        category,
        sub_category,
        product_id,
        product_name
), product_ranking AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            ORDER BY total_profit ASC,
                     product_id,
                     product_name
        ) AS loss_rank
    FROM product_performance
)
SELECT
    COUNT(*) AS total_products,

    COUNT(*) FILTER (
        WHERE total_profit > 0
    ) AS profitable_products,

    COUNT(*) FILTER (
        WHERE total_profit < 0
    ) AS loss_making_products,

    COUNT(*) FILTER (
        WHERE total_profit = 0
    ) AS break_even_products,

    ROUND(
        COUNT(*) FILTER (WHERE total_profit < 0)
        * 100.0 / NULLIF(COUNT(*), 0), 2
    ) AS loss_making_product_pct,

    ROUND(
        SUM(total_profit), 2
    ) AS actual_profit,

    ROUND(
        SUM(total_profit) FILTER (
            WHERE total_profit > 0
        ), 2
    ) AS profitable_products_profit,

    ROUND(
        SUM(total_profit) FILTER (
            WHERE total_profit < 0
        ), 2
    ) AS total_product_losses,

    ROUND(
        SUM(total_profit) FILTER (
            WHERE total_profit < 0
            AND loss_rank <= 10
        ), 2
    ) AS top_10_product_losses,

    ROUND(
        SUM(total_profit) FILTER (
            WHERE total_profit < 0
            AND loss_rank <= 10
        ) * 100.0
        / NULLIF(
            SUM(total_profit) FILTER (
                WHERE total_profit < 0
            ), 0
        ), 2
    ) AS top_10_loss_contribution_pct

FROM product_ranking;



-- Pareto analysis: concentration of positive product profit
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
),profitable_products AS (
    SELECT *
    FROM product_performance
    WHERE total_profit > 0
),cumulative_profit AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            ORDER BY total_profit DESC, product_id, product_name
        ) AS product_rank,

        SUM(total_profit) OVER (
            ORDER BY total_profit DESC, product_id, product_name
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_profit,

        SUM(total_profit) OVER () AS overall_positive_profit,

        COUNT(*) OVER () AS total_profitable_products

    FROM profitable_products
)
SELECT
    product_rank,
    category,
    sub_category,
    product_name,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(running_profit, 2) AS cumulative_profit,

    ROUND(
        running_profit * 100.0
        / NULLIF(overall_positive_profit, 0), 2
    ) AS cumulative_profit_pct,

    ROUND(
        product_rank * 100.0
        / NULLIF(total_profitable_products, 0), 2
    ) AS cumulative_product_pct
FROM cumulative_profit
ORDER BY product_rank
LIMIT 20;



-- Pareto analysis: identify the 80% profit threshold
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
    HAVING SUM(profit) > 0
),cumulative_profit AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            ORDER BY total_profit DESC, product_id, product_name
        ) AS product_rank,

        SUM(total_profit) OVER (
            ORDER BY total_profit DESC, product_id, product_name
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_profit,

        SUM(total_profit) OVER () AS overall_positive_profit,

        COUNT(*) OVER () AS total_profitable_products

    FROM product_performance
)
SELECT
    total_profitable_products,

    product_rank AS products_reaching_80_pct,

    ROUND(
        product_rank * 100.0
        / total_profitable_products, 2
    ) AS product_percentage,

    ROUND(running_profit, 2) AS cumulative_profit,

    ROUND(overall_positive_profit, 2) AS overall_positive_profit,

    ROUND(
        running_profit * 100.0
        / overall_positive_profit, 2
    ) AS cumulative_profit_pct

FROM cumulative_profit
WHERE running_profit >= overall_positive_profit * 0.80
ORDER BY product_rank
LIMIT 1;


-- Pareto analysis: concentration of product losses
WITH product_losses AS (
    SELECT
        category,
        sub_category,
        product_id,
        product_name,
        ABS(SUM(profit)) AS total_loss
    FROM orders
    GROUP BY
        category,
        sub_category,
        product_id,
        product_name
    HAVING SUM(profit) < 0
),
cumulative_losses AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            ORDER BY total_loss DESC, product_id, product_name
        ) AS product_rank,

        SUM(total_loss) OVER (
            ORDER BY total_loss DESC, product_id, product_name
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_loss,
        SUM(total_loss) OVER () AS overall_loss,
        COUNT(*) OVER () AS total_loss_making_products

    FROM product_losses
)
SELECT
    total_loss_making_products,

    product_rank AS products_reaching_80_pct,

    ROUND(
        product_rank * 100.0
        / total_loss_making_products, 2
    ) AS product_percentage,

    ROUND(running_loss, 2) AS cumulative_loss,

    ROUND(overall_loss, 2) AS total_loss,

    ROUND(
        running_loss * 100.0
        / overall_loss, 2
    ) AS cumulative_loss_pct

FROM cumulative_losses
WHERE running_loss >= overall_loss * 0.80
ORDER BY product_rank
LIMIT 1;