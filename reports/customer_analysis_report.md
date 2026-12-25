# Customer Segmentation and Profitability Analysis

## 1. Objective

Evaluate customer purchasing behavior, identify profitable and
unprofitable customer groups, and develop targeted customer
retention and re-engagement recommendations.

The analysis addresses the following business questions:

- Which customer segments generate the highest revenue and profit?
- What percentage of customers are unprofitable?
- How frequently do customers make purchases?
- Which customers contribute the most to profitability?
- Which historically valuable customers should be prioritized
  for re-engagement?

## 2. Methodology

The analysis covers 804 customers between 2023 and 2026.

Customer-level performance was evaluated using the following
metrics:

- Total revenue
- Total profit
- Profit margin
- Purchase frequency
- Average order value
- Average discount
- Purchase recency

RFM (Recency, Frequency and Monetary) analysis was applied to
classify customers according to their historical purchasing
behavior.

| Metric | Definition | Preferred Direction |
|---|---|---|
| Recency | Days since the most recent purchase | Lower |
| Frequency | Number of distinct orders | Higher |
| Monetary | Total recorded customer revenue | Higher |

Each dimension was assigned a score between 1 and 5 using
percentile-based rankings in PostgreSQL.

December 31, 2026 was selected as the reference date, one day
after the final recorded order.

Customers with identical metric values received the same score.
As a result, scoring groups may contain different numbers of
customers.

## 3. Overall Customer Performance

| Metric | Result |
|---|---:|
| Total customers | 804 |
| Total revenue | $2,326,534.35 |
| Total profit | $292,296.81 |
| Overall profit margin | 12.56% |
| Average revenue per customer | $2,893.70 |
| Average profit per customer | $363.55 |
| Average orders per customer | 6.36 |

The business generated approximately $2.33 million in revenue
across 804 customers during the four-year observation period.

Each customer generated an average of $2,893.70 in revenue
and $363.55 in recorded profit.

## 4. Customer Segment Performance

The original dataset classifies customers into three segments:
Consumer, Corporate and Home Office.

| Segment | Customers | Revenue | Profit | Profit Margin |
|---|---:|---:|---:|---:|
| Consumer | 416 | $1,170,659.79 | $136,371.45 | 11.65% |
| Corporate | 239 | $715,806.13 | $94,249.64 | 13.17% |
| Home Office | 149 | $440,068.43 | $61,675.73 | 14.02% |

### Consumer

The Consumer segment generated the highest revenue and total
profit, contributing approximately half of overall company revenue.

However, it recorded the lowest profit margin among the three
customer segments at 11.65%.

Further investigation into discount usage, product preferences
and purchasing behavior could identify opportunities to improve
profitability.

### Corporate

The Corporate segment generated $715,806.13 in revenue and
$94,249.64 in profit.

Its profit margin of 13.17% exceeded the overall company
profit margin of 12.56%.

### Home Office

Home Office recorded the highest profit margin at 14.02%,
despite having the smallest customer base.

This segment presents an opportunity to investigate whether
customer acquisition and expansion could generate additional
profit at a sustainable cost.

## 5. Customer Profitability Analysis

Customers were classified according to their combined profit
across all recorded transactions.

| Classification | Customers | Percentage |
|---|---:|---:|
| Profitable customers | 645 | 80.22% |
| Unprofitable customers | 159 | 19.78% |
| Break-even customers | 0 | 0.00% |
| Total | 804 | 100.00% |

### Financial Impact

| Metric | Result |
|---|---:|
| Revenue from unprofitable customers | $392,726.54 |
| Combined profit from profitable customers | $363,841.90 |
| Combined losses from unprofitable customers | -$71,545.09 |
| Actual company profit | $292,296.81 |

Approximately one in five customers generated negative total
profit during the analysis period.

Unprofitable customers collectively generated $392,726.54 in
revenue while contributing $71,545.09 in losses.

These findings highlight the importance of evaluating customer
profitability alongside purchasing frequency and spending.

## 6. Individual Customer Performance

### Top Five Most Profitable Customers

| Customer | Segment | Orders | Revenue | Profit | Margin |
|---|---|---:|---:|---:|---:|
| Tamara Chand | Corporate | 5 | $19,052.22 | $8,981.32 | 47.14% |
| Raymond Buch | Consumer | 6 | $15,117.34 | $6,976.10 | 46.15% |
| Sanjit Chand | Consumer | 9 | $14,142.33 | $5,757.41 | 40.71% |
| Hunter Lopez | Consumer | 6 | $12,873.30 | $5,622.43 | 43.68% |
| Adrian Barton | Consumer | 10 | $14,473.57 | $5,444.81 | 37.62% |

Tamara Chand generated the highest individual customer profit
of $8,981.32 across five orders, achieving a profit margin
of 47.14%.

### Most Profitable vs. Least Profitable Customer

| Metric | Tamara Chand | Cindy Stewart |
|---|---:|---:|
| Customer segment | Corporate | Consumer |
| Total orders | 5 | 6 |
| Total revenue | $19,052.22 | $5,690.06 |
| Total profit | $8,981.32 | -$6,626.39 |
| Profit margin | 47.14% | -116.46% |
| Average discount | 11.67% | 20.00% |

Cindy Stewart recorded the largest individual customer loss
of $6,626.39 despite placing six orders.

The comparison demonstrates that higher purchasing frequency
does not necessarily translate into greater profitability.

Product selection, discount levels and transaction costs should
be investigated before determining the underlying causes of
individual customer losses.

## 7. Customer Purchasing Frequency

| Customer Type | Customers | Percentage |
|---|---:|---:|
| One-time customers | 12 | 1.49% |
| Repeat customers | 792 | 98.51% |
| Total customers | 804 | 100.00% |

Customers placed an average of 6.36 distinct orders during
the observation period.

Approximately 98.51% of customers made more than one purchase
between 2023 and 2026.

This metric represents repeat purchasing behavior across the
entire observation period. Measuring annual customer retention
would require a separate cohort-based analysis.

## 8. RFM Customer Segmentation

### 8.1 Classification Rules

Customers were classified into five behavioral segments using
their Recency, Frequency and Monetary scores.

The following classification rules were evaluated in order.

| Customer Group | Classification Rule |
|---|---|
| Champions | R >= 4, F >= 4 and M >= 4 |
| At Risk | R <= 2, F >= 4 and M >= 4 |
| Recent Repeat Customers | R >= 4 and F >= 3 |
| Inactive Customers | R <= 2 |
| Other Customers | Remaining customers |

Customers meeting multiple conditions were assigned to the
first applicable segment.

### 8.2 Customer Distribution

| RFM Segment | Customers | Customer Percentage |
|---|---:|---:|
| Inactive Customers | 282 | 35.07% |
| Other Customers | 250 | 31.09% |
| Recent Repeat Customers | 143 | 17.79% |
| Champions | 88 | 10.95% |
| At Risk | 41 | 5.10% |
| Total | 804 | 100.00% |

Inactive Customers represented the largest behavioral segment,
accounting for 35.07% of the customer base.

Champions and At Risk customers together represented 16.05%
of total customers.

### 8.3 Financial Performance by RFM Segment

| Segment | Revenue | Profit | Profit Margin |
|---|---:|---:|---:|
| Inactive Customers | $562,641.82 | $73,209.92 | 13.01% |
| Other Customers | $643,240.36 | $66,233.80 | 10.30% |
| Champions | $481,568.27 | $65,346.52 | 13.57% |
| Recent Repeat Customers | $401,213.63 | $46,883.17 | 11.69% |
| At Risk | $237,870.28 | $40,623.41 | 17.08% |

### 8.4 Average Customer Performance

| Segment | Revenue per Customer | Profit per Customer | Avg. Orders | Avg. Recency (Days) |
|---|---:|---:|---:|---:|
| At Risk | $5,801.71 | $990.81 | 9.41 | 187.71 |
| Champions | $5,472.37 | $742.57 | 10.10 | 26.48 |
| Recent Repeat Customers | $2,805.69 | $327.85 | 7.37 | 25.92 |
| Other Customers | $2,572.96 | $264.94 | 5.64 | 57.29 |
| Inactive Customers | $1,995.18 | $259.61 | 4.88 | 319.67 |

The At Risk segment recorded the highest historical revenue
and profit per customer.

Champions recorded the highest average order frequency,
while Recent Repeat Customers had the lowest average
number of days since their last purchase.

## 9. Customer Segment Insights

### 9.1 Champions

The 88 Champions generated $481,568.27 in revenue and
$65,346.52 in profit.

These customers demonstrated relatively strong recency,
frequency and monetary scores.

Champions placed an average of 10.10 orders and had an
average recency of approximately 26 days.

However, ten customers in this segment generated negative
total profit.

Retention incentives should therefore consider individual
customer profitability before additional discounts or
rewards are offered.

### 9.2 At Risk

The At Risk segment contained 41 customers and generated
$40,623.41 in historical profit.

This segment recorded the highest profit margin of 17.08%
and the highest average profit per customer of $990.81.

Customers in this segment had an average recency of
approximately 188 days.

Of these customers, 36 generated positive total profit
and represent potential candidates for targeted
re-engagement campaigns.

### 9.3 Recent Repeat Customers

The Recent Repeat Customers segment contained 143 customers
and generated $401,213.63 in revenue.

These customers demonstrated relatively recent purchasing
activity and moderate to high purchasing frequency.

Targeted product recommendations and customer engagement
initiatives could encourage further purchases.

### 9.4 Inactive Customers

The Inactive Customers segment contained 282 customers,
representing 35.07% of the total customer base.

These customers generated $73,209.92 in historical profit
but had an average recency of approximately 320 days.

Further investigation is required to determine whether
their purchasing behavior reflects customer attrition,
seasonal purchasing or longer purchase cycles.

### 9.5 Other Customers

The remaining 250 customers generated $643,240.36 in
revenue and $66,233.80 in profit.

This segment recorded the lowest profit margin among
the five RFM groups at 10.30%.

Additional segmentation based on product preferences,
discount usage and purchasing patterns could help identify
more targeted business opportunities.

## 10. Profitability Within RFM Segments

| Segment | Total Customers | Unprofitable Customers | Unprofitable Rate |
|---|---:|---:|---:|
| Champions | 88 | 10 | 11.36% |
| At Risk | 41 | 5 | 12.20% |
| Recent Repeat Customers | 143 | 27 | 18.88% |
| Other Customers | 250 | 51 | 20.40% |
| Inactive Customers | 282 | 66 | 23.40% |
| Total | 804 | 159 | 19.78% |

Every RFM segment contained customers who generated
negative total profit.

Even customers with strong purchasing frequency and
high spending can contribute to financial losses.

Combining RFM segmentation with profitability analysis
provides additional information for customer targeting
and marketing decisions.

## 11. Business Recommendations

### 11.1 Prioritize Profitable Champions

Focus customer retention initiatives on the 78 profitable
Champions.

Potential strategies include personalized product
recommendations, priority customer support and loyalty
benefits with controlled costs.

### 11.2 Re-engage Profitable At Risk Customers

Develop targeted re-engagement campaigns for the 36
historically profitable At Risk customers.

Evaluate campaign effectiveness using incremental profit,
repeat purchases and campaign costs.

### 11.3 Investigate Unprofitable Customers

Review the purchasing behavior of the 159 customers
who generated negative total profit.

Investigate the following factors:

- Discount usage
- Product preferences
- Loss-making transactions
- Purchasing frequency
- Order value
- Return history

Avoid automatically excluding customers based solely
on historical losses.

### 11.4 Improve Consumer Segment Profitability

Investigate why the Consumer segment recorded the lowest
profit margin despite generating the highest revenue.

Evaluate product mix, promotional effectiveness and
discount sensitivity across customer segments.

### 11.5 Monitor Customer Behavior

Regularly update customer segmentation to identify
changes in purchasing behavior.

Monitor the following performance indicators:

- Active customer count
- Customer purchase frequency
- Repeat purchase rate
- Average order value
- Profit per customer
- Customer reactivation rate
- Movement between RFM segments

## 12. Data Quality and Limitations

### 12.1 Order and Customer Relationships

Two order IDs were associated with multiple customer IDs.

| Order ID | Distinct Customer IDs |
|---|---:|
| CA-2025-121465 | 4 |
| CA-2026-130494 | 4 |

The original order and customer identifiers were retained
to preserve the source data.

As a result, summing customer-level distinct order counts
produces 5,117 orders, compared with 5,111 distinct order
IDs across the complete dataset.

Company-wide order counts should therefore be calculated
directly from distinct order IDs.

### 12.2 RFM Classification Limitations

RFM classifications are based on relative purchasing
behavior and analyst-defined scoring rules.

An At Risk classification does not establish that a
customer has permanently stopped purchasing.

The classification thresholds should be reviewed and
evaluated against future purchasing behavior before
being used for operational decision-making.

### 12.3 Financial Limitations

The dataset does not include complete information about
customer acquisition costs, marketing expenses or
customer service costs.

Recorded customer profit represents historical transaction
profitability within the available dataset.

A complete customer lifetime value analysis would require
additional cost information, retention estimates and
future purchasing assumptions.

### 12.4 Observation Period

Customers have different first purchase dates and may
have different lengths of purchasing history.

Customers acquired earlier in the observation period
have more opportunities to accumulate revenue and orders.

This should be considered when interpreting frequency
and monetary scores.

## 13. Conclusion

The analysis identified substantial differences between
customer spending, purchasing behavior and profitability.

Although 98.51% of customers made repeat purchases,
19.78% generated negative total profit.

The Consumer segment generated the highest overall revenue
and profit, while Home Office achieved the highest profit
margin among the original customer segments.

RFM analysis identified 88 Champions and 41 At Risk
customers. The At Risk segment recorded the highest
historical profit per customer, highlighting a potential
opportunity for targeted re-engagement.

Combining behavioral segmentation with customer-level
profitability can support more informed retention,
marketing and pricing decisions.

## 14. Technical Approach

The analysis was conducted using PostgreSQL.

SQL techniques applied include:

- Customer-level aggregation
- Conditional aggregation using FILTER
- Temporary views
- Window functions
- PERCENT_RANK()
- RANK()
- CASE WHEN classification
- Date arithmetic
- Relative scoring
- Customer profitability analysis
- RFM segmentation
- Data relationship validation

## Related Analysis

- [Business Performance Analysis](business_performance_report.md)
- [Monthly Trends and Seasonality](monthly_trends_report.md)
- [Product Profitability Analysis](product_profitability_report.md)
- [Discount Effectiveness Analysis](discount_effectiveness_report.md)
- [Customer Analysis SQL](../sql/08_customer_analysis.sql)

## Data Source

Tableau Sample Superstore dataset.

The dataset contains fictional retail transaction data
for the United States and Canada covering 2023–2026.