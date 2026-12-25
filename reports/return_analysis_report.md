# Return Analysis and Revenue Exposure

## 1. Objective

Evaluate order return behavior, identify geographical and
transactional patterns associated with returns, and assess
the financial exposure of returned orders.

The analysis investigates return behavior across years,
regions, product categories, discount levels and order sizes.

## 2. Methodology

The analysis combines the Orders and Returns tables using
the order ID.

The Orders table contains 10,194 order lines representing
5,111 distinct orders.

The Returns table contains 296 distinct returned order IDs.

A binary return flag was created for each order line.
Order-level aggregation was then performed to prevent
multi-product orders from inflating return counts.

The order return rate was calculated by dividing the number
of distinct returned orders by the total number of distinct
orders.

Revenue exposure represents the recorded sales value of
orders associated with a return.

## 3. Overall Return Performance

| Metric | Result |
|---|---:|
| Total orders | 5,111 |
| Returned orders | 296 |
| Non-returned orders | 4,815 |
| Order return rate | 5.79% |
| Order lines associated with returns | 800 |
| Revenue associated with returned orders | $180,504.28 |
| Recorded profit associated with returned orders | $23,232.36 |
| Revenue exposure | 7.76% |

Returned orders represented 5.79% of total orders and
7.76% of total recorded revenue.

This indicates that returned orders had a higher average
order value than the overall order average.

The financial exposure associated with these orders
warrants further investigation into return reasons
and refund amounts.

## 4. Annual Return Trends

| Year | Total Orders | Returned Orders | Return Rate |
|---|---:|---:|---:|
| 2023 | 995 | 53 | 5.33% |
| 2024 | 1,053 | 61 | 5.79% |
| 2025 | 1,340 | 77 | 5.75% |
| 2026 | 1,723 | 105 | 6.09% |

The number of returned orders increased from 53 in
2023 to 105 in 2026.

The return rate increased by 0.76 percentage points
over the same period.

Although business growth contributed to the increase
in return volume, the higher return rate suggests that
return behavior should also be monitored independently
of sales growth.

## 5. Regional Return Performance

| Region | Total Orders | Returns | Return Rate | Associated Revenue |
|---|---:|---:|---:|---:|
| West | 1,635 | 189 | 11.56% | $107,483.06 |
| Central | 1,179 | 39 | 3.31% | $14,006.98 |
| East | 1,475 | 44 | 2.98% | $41,705.14 |
| South | 822 | 24 | 2.92% | $17,309.10 |

West recorded the highest return rate at 11.56%.

The region accounted for approximately 63.85% of
all returned orders.

Despite generating the highest recorded regional profit,
West demonstrated disproportionately high return activity.

Potential explanations include differences in product mix,
customer purchasing behavior, fulfillment processes and
regional return practices.

Further investigation is required to establish the
underlying causes.

## 6. Product Category Return Association

| Category | Total Orders | Returned Orders | Return Association |
|---|---:|---:|---:|
| Technology | 1,560 | 123 | 7.88% |
| Furniture | 1,819 | 136 | 7.48% |
| Office Supplies | 3,812 | 234 | 6.14% |

Technology recorded the highest percentage of orders
associated with returns.

Office Supplies recorded the largest absolute number
of associated returned orders due to its larger
order volume.

An order can contain products from multiple categories.
Category-level returned order counts therefore overlap
and should not be summed.

### Sub-Category Findings

| Sub-Category | Orders | Returned Orders | Return Association |
|---|---:|---:|---:|
| Machines | 114 | 13 | 11.40% |
| Tables | 314 | 30 | 9.55% |
| Appliances | 459 | 40 | 8.71% |

Machines, Tables and Appliances recorded the highest
return association rates among product sub-categories.

These categories should be investigated through
additional product-level return records and customer
feedback.

## 7. Discount Levels and Return Behavior

Orders were classified according to the maximum
discount applied to any individual order line.

| Maximum Discount | Orders | Returns | Return Rate |
|---|---:|---:|---:|
| No discount | 2,107 | 100 | 4.75% |
| Above 0% to below 30% | 1,965 | 143 | 7.28% |
| 30% and above | 1,039 | 53 | 5.10% |

Orders receiving moderate discounts recorded the
highest return rate.

High-discount orders recorded a lower return rate
than moderately discounted orders.

These results do not demonstrate a consistent increase
in return rates as discount levels rise.

Further analysis controlling for regional differences,
product categories and order sizes would be required
to evaluate the relationship more precisely.

## 8. Order Size and Return Behavior

Order size was measured using the number of order
lines associated with each order ID.

| Order Size | Total Orders | Returns | Return Rate |
|---|---:|---:|---:|
| 1 line | 2,593 | 90 | 3.47% |
| 2 lines | 1,242 | 84 | 6.76% |
| 3 lines | 612 | 49 | 8.01% |
| 4 or more lines | 664 | 73 | 10.99% |

Return rates increased consistently with the number
of order lines.

Orders containing four or more lines recorded a
return rate approximately 3.17 times that of
single-line orders.

Larger orders provide more opportunities for individual
items to be returned.

Additional item-level return information is required
to determine whether larger orders experience higher
per-item return rates.

## 9. Customer Return Behavior

Two order IDs were associated with multiple customer
IDs and were excluded from customer-specific return
analysis.

This resulted in 800 customers with eligible orders.

| Metric | Result |
|---|---:|
| Customers with eligible orders | 800 |
| Customers without returns | 553 |
| Customers with at least one return | 247 |
| Customers with repeated returns | 43 |
| Customer return percentage | 30.88% |

Approximately 30.88% of eligible customers were
associated with at least one returned order during
the observation period.

A total of 43 customers were associated with
multiple returned orders.

Repeated returns should be evaluated alongside customer
purchase frequency, product preferences and overall
profitability.

Customers with more purchases naturally have more
opportunities to return orders.

### Financial Characteristics of Returned Orders

| Metric | Non-Returned Orders | Returned Orders |
|---|---:|---:|
| Average order value | $445.70 | $609.81 |
| Average order lines | 1.95 | 2.70 |
| Average units per order | 7.39 | 10.31 |
| Average recorded profit | $55.88 | $78.49 |
| Recorded profit margin | 12.54% | 12.87% |

Returned orders recorded an average order value
approximately 36.82% higher than non-returned orders.

They also contained more order lines and higher average
quantities.

These findings suggest that return prevention efforts
could benefit from closer examination of larger and
higher-value orders.

### Shipping Mode and Return Behavior

| Shipping Mode | Total Orders | Returns | Return Rate |
|---|---:|---:|---:|
| Same Day | 266 | 19 | 7.14% |
| First Class | 795 | 54 | 6.79% |
| Second Class | 982 | 55 | 5.60% |
| Standard Class | 3,068 | 168 | 5.48% |

Same Day shipping recorded the highest observed
return rate, while Standard Class recorded the lowest.

Further investigation into customer expectations,
product characteristics and fulfillment processes
would be required to explain these differences.

### Annual Revenue Exposure

| Year | Return Rate | Revenue Exposure |
|---|---:|---:|
| 2023 | 5.33% | 5.91% |
| 2024 | 5.79% | 8.39% |
| 2025 | 5.75% | 5.88% |
| 2026 | 6.09% | 10.13% |

Revenue exposure increased from 5.88% in 2025
to 10.13% in 2026.

Returned orders in 2026 were associated with
$75,502.06 in recorded revenue.

The increase in financial exposure warrants closer
monitoring of high-value orders and return behavior.

Actual financial losses cannot be determined without
information about returned quantities and refunds.

## 10. Business Recommendations

### Investigate Regional Return Patterns

Prioritize West for further investigation due to its
high return rate and contribution to total returns.

Review regional fulfillment processes, delivery
conditions, customer feedback and product preferences.

### Improve Return Data Collection

Collect additional information for each return:

- Returned product ID
- Returned quantity
- Return reason
- Return date
- Refund amount
- Return shipping cost
- Product condition
- Restocking cost

These fields would enable more accurate product-level
and financial return analysis.

### Review High-Association Product Categories

Investigate Machines, Tables and Appliances using
product quality records and customer feedback.

Review product descriptions, packaging and customer
expectations where sufficient evidence is available.

### Monitor Larger Orders

Evaluate packaging, order accuracy and fulfillment
processes for orders containing multiple items.

Compare item-level return rates when more detailed
return data becomes available.

### Evaluate Customer Return Behavior

Monitor customers with repeated returns while accounting
for their overall purchasing frequency and profitability.

Avoid assuming that repeated returns automatically
indicate unprofitable or inappropriate customer behavior.

## 11. Data Quality and Limitations

The Returns table identifies returned orders using
order IDs.

The dataset does not identify the specific products
returned within each order.

Consequently, an order containing multiple products
may be associated with a partial or complete return.

The $180,504.28 in associated revenue represents
revenue exposure. The actual refunded amount cannot
be determined from the available data.

Similarly, recorded profit associated with returned
orders cannot be interpreted as confirmed profit loss.

Two order IDs were associated with multiple customers:

- CA-2025-121465
- CA-2026-130494

These records were excluded from customer-specific
return analysis and retained in company-wide order
analysis.

The dataset also lacks return dates, refund amounts,
return reasons and reverse logistics expenses.

Annual return rates are therefore grouped by the
original order year. Recent orders may have had
less time to generate recorded returns.

## 12. Conclusion

The company recorded an overall order return rate
of 5.79%, with returned orders representing 7.76%
of total recorded revenue.

West accounted for approximately 63.85% of all
returned orders and recorded the highest regional
return rate.

Return rates also increased with order size, reaching
10.99% among orders containing four or more lines.

The findings support targeted investigation into
regional return patterns, fulfillment processes and
product-level return behavior.

More detailed return data would improve the reliability
of financial impact assessments and support more
precise operational recommendations.

## 13. Technical Approach

The analysis was conducted using PostgreSQL.

SQL techniques applied include:

- LEFT JOIN
- Temporary views
- Common Table Expressions
- Binary return flags
- Conditional aggregation
- CASE WHEN classification
- COALESCE
- COUNT DISTINCT
- Order-level aggregation
- Customer-level aggregation
- Data relationship validation

## Related Analysis

- [Business Performance Analysis](business_performance_report.md)
- [Product Profitability Analysis](product_profitability_report.md)
- [Discount Effectiveness Analysis](discount_effectiveness_report.md)
- [Customer Analysis](customer_analysis_report.md)
- [Regional Analysis](regional_analysis_report.md)
- [Return Analysis SQL](../sql/10_return_analysis.sql)

## Data Source

Tableau Sample Superstore dataset containing fictional
retail transactions from 2023 to 2026.