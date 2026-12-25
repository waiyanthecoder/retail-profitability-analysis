-- 1. Profitability by individual discount rate
SELECT
    ROUND(100 * discount, 2) AS discount_pct,
    COUNT(*) AS order_lines,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,
    ROUND(100 * SUM(profit) / NULLIF(SUM(sales), 0), 2) AS margin_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE profit < 0) / COUNT(*), 2) AS loss_line_pct
FROM orders
GROUP BY discount
ORDER BY discount;

-- 2. Revenue and profitability by discount band
CREATE OR REPLACE TEMP VIEW orders_with_discount_bands AS
SELECT o.*,
    CASE
        WHEN discount = 0 THEN 'A. No discount'
        WHEN discount > 0 AND discount < 0.30 THEN 'B. Above 0% to below 30%'
        WHEN discount BETWEEN 0.30 AND 1 THEN 'C. 30% and above'
        ELSE 'D. Review discount'
    END AS band
FROM orders AS o;

SELECT
    band, COUNT(*) AS order_lines,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS line_share_pct,
    SUM(quantity) AS units,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,
    ROUND(100 * SUM(profit) / NULLIF(SUM(sales), 0), 2) AS margin_pct,
    COUNT(*) FILTER (WHERE profit < 0) AS loss_lines,
    ROUND(100.0 * COUNT(*) FILTER (WHERE profit < 0) / COUNT(*), 2) AS loss_line_pct
FROM orders_with_discount_bands
GROUP BY band
ORDER BY band;

-- 3. Discount effectiveness across product categories
SELECT
    category, band, COUNT(*) AS order_lines,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,
    ROUND(100 * SUM(profit) / NULLIF(SUM(sales), 0), 2) AS margin_pct
FROM orders_with_discount_bands
GROUP BY category, band
ORDER BY category, band;

-- 4. Loss-making sub-categories at discounts of 30% or higher
SELECT
    category, sub_category, COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS orders_in_group,
    ROUND(100 * AVG(discount), 2) AS avg_line_discount_pct,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,
    ROUND(100 * SUM(profit) / NULLIF(SUM(sales), 0), 2) AS margin_pct
FROM orders_with_discount_bands
WHERE discount BETWEEN 0.30 AND 1
GROUP BY category, sub_category
HAVING SUM(profit) < 0
ORDER BY SUM(profit), category, sub_category;

-- 5. Compare each product with itself across two discount ranges.
CREATE OR REPLACE TEMP VIEW matched_product_discount AS
WITH product_totals AS (
    SELECT category, sub_category, product_id, product_name,
        COUNT(*) FILTER (WHERE discount < 0.30) AS low_lines,
        COUNT(*) FILTER (WHERE discount >= 0.30) AS high_lines,
        SUM(profit) FILTER (WHERE discount < 0.30) AS low_profit,
        SUM(sales) FILTER (WHERE discount < 0.30) AS low_sales,
        SUM(profit) FILTER (WHERE discount >= 0.30) AS high_profit,
        SUM(sales) FILTER (WHERE discount >= 0.30) AS high_sales
    FROM orders_with_discount_bands
    WHERE discount BETWEEN 0 AND 1
    GROUP BY category, sub_category, product_id, product_name
)
SELECT *,
    100 * low_profit / low_sales AS low_margin,
    100 * high_profit / high_sales AS high_margin
FROM product_totals
WHERE low_sales > 0 AND high_sales > 0;

-- 5. Same-product profitability comparison across discount ranges
SELECT
    threshold.min_lines_per_range,
    COUNT(*) AS matched_products,
    COUNT(*) FILTER (WHERE high_margin < low_margin) AS lower_margin_products,
    ROUND(100.0 * COUNT(*) FILTER (WHERE high_margin < low_margin)
          / NULLIF(COUNT(*), 0), 2) AS lower_margin_pct,
    ROUND(AVG(high_margin - low_margin), 2) AS avg_margin_change_pp
FROM matched_product_discount
CROSS JOIN (VALUES (1), (3)) AS threshold(min_lines_per_range)
WHERE low_lines >= threshold.min_lines_per_range
  AND high_lines >= threshold.min_lines_per_range
GROUP BY threshold.min_lines_per_range
ORDER BY threshold.min_lines_per_range;

-- 6. Yearly comparison of high-discount profitability
SELECT
    EXTRACT(YEAR FROM order_date) AS order_year,
    ROUND(100 * SUM(profit) / NULLIF(SUM(sales), 0), 2) AS margin_pct,
    ROUND(100 * SUM(sales) FILTER (WHERE discount >= 0.30)
          / NULLIF(SUM(sales), 0), 2) AS high_discount_revenue_pct,
    ROUND(SUM(profit) FILTER (WHERE discount >= 0.30), 2) AS high_discount_profit,
    ROUND(100 * SUM(profit) FILTER (WHERE discount >= 0.30)
          / NULLIF(SUM(sales) FILTER (WHERE discount >= 0.30), 0), 2) AS high_margin_pct,
    ROUND(100 * SUM(profit) FILTER (WHERE discount < 0.30)
          / NULLIF(SUM(sales) FILTER (WHERE discount < 0.30), 0), 2) AS low_margin_pct
FROM orders_with_discount_bands
WHERE order_date >= DATE '2025-01-01' AND order_date < DATE '2027-01-01'
GROUP BY order_year
ORDER BY order_year;

DROP VIEW matched_product_discount;
DROP VIEW orders_with_discount_bands;
