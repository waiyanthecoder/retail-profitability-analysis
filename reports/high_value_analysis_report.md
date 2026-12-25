# High-Value Sales and Outlier Analysis

## 1. Objective

Identify unusually high-value order lines and evaluate
their contribution to revenue, profitability, customer
concentration and return exposure.

The analysis also validates the statistical findings
previously calculated in Excel using PostgreSQL.

## 2. Methodology

The Interquartile Range (IQR) method was applied to the
sales distribution across 10,194 order lines.

The following statistical boundaries were calculated:

- IQR = Q3 - Q1
- Lower Bound = Q1 - 1.5 × IQR
- Upper Bound = Q3 + 1.5 × IQR

PostgreSQL's PERCENTILE_CONT function was used to
calculate continuous percentiles.

Order lines exceeding the upper boundary were classified
as high-value observations.

A single threshold was calculated across the entire
2023–2026 observation period to support consistent
historical comparisons.

## 3. Statistical Summary

| Metric | Result |
|---|---:|
| First quartile (Q1) | $17.22 |
| Median (Q2) | $53.91 |
| Third quartile (Q3) | $209.50 |
| Interquartile range | $192.28 |
| Lower boundary | -$271.20 |
| Upper boundary | $497.92 |

Order lines with recorded sales exceeding $497.92
were classified as high-value observations.

### Outlier Distribution

| Classification | Order Lines | Percentage |
|---|---:|---:|
| High value | 1,183 | 11.60% |
| Regular | 9,011 | 88.40% |
| Lower outliers | 0 | 0.00% |
| Total | 10,194 | 100.00% |

The statistical calculations were consistent with the
previous Excel data quality assessment.

## 4. Financial Impact of High-Value Sales

| Metric | High Value | Regular |
|---|---:|---:|
| Order lines | 1,183 | 9,011 |
| Revenue | $1,493,526.04 | $833,008.31 |
| Profit | $190,448.34 | $101,848.47 |
| Revenue contribution | 64.20% | 35.80% |
| Profit contribution | 65.16% | 34.84% |
| Profit margin | 12.75% | 12.23% |
| Loss-making lines | 263 | 1,638 |

High-value order lines represented only 11.60% of
all recorded order lines but generated 64.20% of
total revenue and 65.16% of total profit.

The high-value group achieved a profit margin of
12.75%, exceeding the regular group's margin by
approximately 0.52 percentage points.

Removing these observations would substantially
understate the company's historical financial
performance.

The high-value observations were therefore retained
for further analysis.

## 5. High-Value Performance by Product Category

| Category | High-Value Lines | Revenue | Profit | Margin |
|---|---:|---:|---:|---:|
| Technology | 402 | $609,436.66 | $110,721.77 | 18.17% |
| Office Supplies | 304 | $382,710.15 | $57,942.62 | 15.14% |
| Furniture | 477 | $501,379.23 | $21,783.94 | 4.34% |

### Technology

Technology generated the highest high-value revenue
and profit among the three product categories.

Its profit margin of 18.17% indicates relatively
strong profitability within the high-value group.

### Office Supplies

Office Supplies recorded a high-value profit margin
of 15.14%.

Despite generating less high-value revenue than
Furniture, Office Supplies generated substantially
more profit.

### Furniture

Furniture recorded the largest number of high-value
order lines but the lowest profit margin.

Among 477 high-value Furniture order lines, 167
generated negative profit.

Approximately 35.01% of high-value Furniture lines
were therefore loss-making.

These findings reinforce the need to investigate
Furniture pricing and discount practices.

## 6. High-Value Customer Concentration

| Metric | Result |
|---|---:|
| Total customers | 804 |
| Customers purchasing high-value lines | 583 |
| Customer coverage | 72.51% |
| Top 10 customer revenue | $139,604.43 |
| Top 10 revenue contribution | 9.35% |
| Top 10 customer profit | $48,888.04 |
| Top 10 profit contribution | 25.67% |

Approximately 72.51% of customers purchased at least
one high-value order line during the observation period.

The ten highest-ranked customers by high-value revenue
accounted for 9.35% of high-value revenue.

The ten highest-ranked customers by high-value profit
accounted for 25.67% of high-value profit.

Revenue and profit rankings were calculated independently.

These findings indicate greater concentration in
high-value profit contribution than in high-value
revenue contribution.

Management should monitor the purchasing behavior
and profitability of customers contributing
disproportionately to high-value profit.

## 7. High-Value Order Return Exposure

Orders were classified according to whether they
contained at least one high-value order line.

| Metric | High-Value Orders | Regular Orders |
|---|---:|---:|
| Total orders | 1,039 | 4,072 |
| Returned orders | 79 | 217 |
| Return rate | 7.60% | 5.33% |
| Associated order revenue | $133,095.77 | $47,408.51 |

Orders containing at least one high-value line
recorded a return rate approximately 2.27 percentage
points higher than orders containing regular lines only.

These orders were associated with approximately
$133,095.77 in recorded revenue linked to returns.

Further investigation into order size, product
characteristics and fulfillment practices could help
identify potential return prevention opportunities.

The available return records do not identify which
individual items were returned.

## 8. Business Recommendations

### Retain High-Value Transactions

Preserve valid high-value observations in financial
and operational analyses.

Their substantial contribution to revenue and profit
makes them important for accurate business reporting.

### Prioritize Profitable High-Value Categories

Monitor inventory availability and pricing strategies
for profitable high-value Technology and Office
Supplies products.

### Improve Furniture Profitability

Investigate high-value Furniture transactions with
negative profit.

Review discount levels, supplier costs and individual
product performance before expanding promotional
activities.

### Monitor Customer Concentration

Evaluate the purchasing behavior of customers
contributing significantly to high-value profit.

Develop customer retention initiatives that protect
profitability and reduce excessive dependence on
individual customers.

### Investigate Return Exposure

Review orders containing high-value products to
identify potential opportunities to improve product
information, packaging and fulfillment accuracy.

Collect detailed return information to support more
precise financial impact assessments.

### Monitor Statistical Thresholds

Recalculate sales distribution thresholds when new
transaction data becomes available.

Document threshold changes to maintain transparency
in historical comparisons.

## 9. Data Quality and Limitations

Statistical outliers do not automatically represent
incorrect transactions.

The IQR method identifies observations that are
unusually large relative to the sales distribution.

The $497.92 threshold is specific to the historical
dataset and may change as purchasing patterns evolve.

The classification is based on order-line sales.
An individual high-value line may represent multiple
units of a product.

High-value order lines and high-value orders represent
different levels of aggregation.

An order containing a high-value line may also contain
several regular order lines.

Return exposure was calculated at the order level.
The dataset does not identify returned products,
returned quantities or actual refund amounts.

Customer-level analysis retains the original customer
identifiers and is subject to the previously identified
order and customer relationship inconsistencies.

## 10. Cross-Tool Validation

The statistical and financial calculations were
independently reproduced using Excel and PostgreSQL.

| Metric | Excel | PostgreSQL |
|---|---:|---:|
| Q1 | $17.22 | $17.22 |
| Median | $53.91 | $53.91 |
| Q3 | $209.50 | $209.50 |
| IQR | $192.28 | $192.28 |
| Upper boundary | $497.92 | $497.92 |
| High-value lines | 1,183 | 1,183 |
| Revenue contribution | 64.20% | 64.20% |
| Profit contribution | 65.16% | 65.16% |
| High-value profit margin | 12.75% | 12.75% |

The matching results support the consistency of
the analytical calculations across both tools.

## 11. Conclusion

High-value order lines generated almost two-thirds
of total company revenue and profit despite representing
only 11.60% of recorded order lines.

Technology generated the strongest high-value
profitability, while Furniture continued to experience
comparatively weak margins.

High-value orders also demonstrated greater observed
return exposure.

The findings support retaining high-value transactions,
monitoring customer concentration and improving pricing
and fulfillment decisions for financially significant
orders.

## 12. Technical Approach

The analysis was conducted using PostgreSQL and
validated against previous Excel calculations.

Technical methods included:

- PERCENTILE_CONT
- WITHIN GROUP
- Interquartile range calculations
- Statistical outlier detection
- Temporary views
- CROSS JOIN
- LEFT JOIN
- Common Table Expressions
- Conditional aggregation
- CASE WHEN classification
- RANK and ROW_NUMBER
- Customer concentration analysis
- Order-level return analysis

## Related Analysis

- [Data Quality Report](data_quality_report.md)
- [Business Performance Analysis](business_performance_report.md)
- [Product Profitability Analysis](product_profitability_report.md)
- [Discount Effectiveness Analysis](discount_effectiveness_report.md)
- [Customer Analysis](customer_analysis_report.md)
- [Regional Analysis](regional_analysis_report.md)
- [Return Analysis](return_analysis_report.md)
- [High-Value Analysis SQL](../sql/11_high_value_analysis.sql)

## Data Source

Tableau Sample Superstore dataset containing fictional
retail transactions from 2023 to 2026.