# Regional and Geographic Profitability Analysis

## 1. Objective

Evaluate geographical differences in revenue, profitability
and discount practices across regional markets.

The analysis aims to identify underperforming locations,
investigate geographical concentrations of losses and
support regional business improvement strategies.

## 2. Methodology

Transaction data was analyzed across four geographical levels:

- Country
- Region
- State or province
- City

The Orders and People tables were joined using the region
column to associate regional markets with their managers.

City-level analysis included country, state or province,
and city name to distinguish locations sharing identical
city names.

High-discount transactions were defined as order lines
receiving discounts of 30% or higher, following the findings
from the discount effectiveness analysis.

## 3. Regional Performance

| Region | Regional Manager | Revenue | Profit | Margin |
|---|---|---:|---:|---:|
| West | Sadie Pawthorne | $739,813.61 | $110,798.82 | 14.98% |
| East | Chuck Magee | $691,828.17 | $94,883.26 | 13.71% |
| South | Fred Suzuki | $391,721.91 | $46,749.43 | 11.93% |
| Central | Roxanne Rodriguez | $503,170.67 | $39,865.31 | 7.92% |

### West

West generated the highest revenue, total profit and
profit margin among all four regions.

The region achieved a profit margin of 14.98%, exceeding
the overall company margin of 12.56%.

### East

East generated $691,828.17 in revenue and $94,883.26
in profit.

Despite strong overall performance, certain states within
the region recorded substantial losses.

### South

South generated the lowest regional revenue but achieved
higher total profit than Central.

Its historical performance warrants further investigation
due to the significant decline in profitability during 2026.

### Central

Central generated $503,170.67 in revenue but recorded
the lowest total profit and profit margin.

Its profit margin of 7.92% was 4.64 percentage points
below the overall company margin.

Central should be prioritized for further investigation
into pricing, discount practices and product performance.

## 4. Regional Profitability Trends

| Region | 2025 Margin | 2026 Margin | Change (pp) |
|---|---:|---:|---:|
| West | 12.87% | 17.59% | +4.72 |
| East | 11.27% | 15.74% | +4.46 |
| Central | 13.48% | 5.12% | -8.36 |
| South | 18.91% | 7.20% | -11.71 |

Percentage-point changes were calculated before rounding
the individual yearly margins.

West and East experienced improvements in profitability
during 2026.

Central and South experienced substantial margin declines,
with South recording the largest deterioration at
11.71 percentage points.

These regional differences help explain why overall
company profitability declined despite revenue growth.

## 5. Regional Discount Exposure

| Region | High-Discount Line Rate | High-Discount Profit |
|---|---:|---:|
| Central | 27.71% | -$52,444.23 |
| East | 16.04% | -$42,681.28 |
| South | 10.56% | -$24,880.48 |
| West | 3.63% | -$16,014.69 |

Central recorded the highest proportion of high-discount
order lines and the lowest overall profit margin.

West recorded the lowest proportion of high-discount
order lines and the highest overall profit margin.

These findings are consistent with the negative
association between high discounts and profitability
identified in the previous analysis.

Additional investigation is required to determine the
effects of product mix, customer behavior and regional
pricing differences.

## 6. State and Province Profitability

The analysis identified 59 distinct state and province
locations across the dataset.

Twelve locations generated negative aggregate profit,
representing approximately 20.34% of the locations analyzed.

Combined losses among these locations reached $98,373.62.

### Most Profitable States

| State | Revenue | Profit | Margin |
|---|---:|---:|---:|
| California | $457,687.63 | $76,381.39 | 16.69% |
| New York | $310,876.27 | $74,038.55 | 23.82% |

California generated the highest total profit among
all states and provinces.

New York achieved a higher profit margin than California
despite generating lower total revenue.

### Five Largest Loss-Making States

| State | Revenue | Profit | Margin |
|---|---:|---:|---:|
| Texas | $170,188.05 | -$25,729.36 | -15.12% |
| Ohio | $78,258.14 | -$16,971.38 | -21.69% |
| Pennsylvania | $116,511.91 | -$15,559.96 | -13.35% |
| Illinois | $80,166.10 | -$12,607.89 | -15.73% |
| North Carolina | $55,603.16 | -$7,490.91 | -13.47% |

Texas generated the largest total loss despite recording
more than $170,000 in revenue.

Texas, Ohio and Pennsylvania collectively accounted for
approximately 59.22% of combined losses among unprofitable
states and provinces.

These three markets represent priority locations for
pricing and profitability investigations.

## 7. City-Level Profitability

The analysis identified 616 distinct geographical city
combinations.

Of these locations, 140 generated negative aggregate
profit, representing approximately 22.73% of cities analyzed.

Combined losses among unprofitable cities reached
$105,039.21.

### Most Profitable Cities

| City | State | Revenue | Profit | Margin |
|---|---|---:|---:|---:|
| New York City | New York | $256,368.16 | $62,036.98 | 24.20% |
| Los Angeles | California | $175,851.34 | $30,440.76 | 17.31% |

### Five Largest Loss-Making Cities

| City | State | Revenue | Profit | Margin |
|---|---|---:|---:|---:|
| Philadelphia | Pennsylvania | $109,077.01 | -$13,837.77 | -12.69% |
| Houston | Texas | $64,504.76 | -$10,153.55 | -15.74% |
| San Antonio | Texas | $21,843.53 | -$7,299.05 | -33.42% |
| Lancaster | Ohio | $8,202.63 | -$7,149.62 | -87.16% |
| Chicago | Illinois | $48,539.54 | -$6,654.57 | -13.71% |

Philadelphia recorded the largest city-level loss.

Lancaster, Ohio recorded a particularly low profit margin
among the five largest loss-making cities.

Its results were based on only 31 order lines, so individual
transactions should be reviewed before recommending broader
market changes.

### Additional Regional Performance Findings

In 2026, South experienced revenue growth of 31.30%
while total profit declined by 50.01%.

Its profit margin decreased from 18.91% to 7.20%,
representing an 11.71 percentage-point decline.

Central also experienced a substantial deterioration
in profitability. Revenue declined by only 0.51%,
while profit decreased by 62.21%.

These findings highlight the importance of monitoring
profitability alongside revenue growth.

### Product Categories Driving Geographic Losses

The largest loss-making product category differed
across geographical markets.

| State | Category | Total Profit | Average Discount |
|---|---|---:|---:|
| Texas | Office Supplies | -$18,584.64 | 39.87% |
| Ohio | Technology | -$12,649.94 | 33.92% |
| Illinois | Furniture | -$9,076.29 | 46.83% |
| Pennsylvania | Furniture | -$7,196.72 | 27.68% |
| North Carolina | Technology | -$3,583.30 | 22.35% |

Office Supplies generated the largest category-level
loss in Texas, accounting for approximately 72.23%
of the state's net loss.

Technology generated the largest category-level loss
in Ohio, while Furniture was the primary loss-making
category in Illinois and Pennsylvania.

These differences suggest that profitability improvement
initiatives should consider local product demand,
discount practices and pricing conditions.

### Country-Level Performance

| Country | Orders | Revenue | Profit | Margin |
|---|---:|---:|---:|---:|
| United States | 5,009 | $2,297,200.86 | $286,397.02 | 12.47% |
| Canada | 102 | $29,333.49 | $5,899.79 | 20.11% |

Canada recorded a higher profit margin than the
United States.

However, Canada accounted for only 102 orders.
The smaller sample size limits the conclusions that
can be drawn about potential market expansion.

Further evaluation of customer demand, operating
costs and market conditions would be required before
recommending additional investment.

## 8. Business Recommendations

### Prioritize Central and South

Investigate the substantial decline in profit margins
during 2026.

Review product-level performance, customer purchasing
patterns and discount practices across both regions.

### Review Regional Discount Policies

Evaluate whether existing discount approval practices
are appropriate for each regional market.

Central should receive particular attention due to its
high exposure to discounts of 30% or more.

### Investigate High-Loss States

Prioritize Texas, Ohio and Pennsylvania when allocating
resources for profitability improvement.

Conduct further analysis at the product, customer and
transaction levels.

### Evaluate Successful Regional Practices

Investigate pricing strategies, customer characteristics
and product preferences in West and East.

Assess whether successful practices can be adapted to
underperforming markets.

### Monitor Geographic Profitability

Track the following indicators regularly:

- Regional revenue growth
- Regional profit margin
- High-discount transaction rate
- State-level profitability
- City-level profitability
- Geographic loss concentration
- Year-over-year margin changes

## 9. Limitations

Regional performance may be influenced by factors that
are unavailable in the dataset, including:

- Regional operating costs
- Local competition
- Shipping and distribution expenses
- Market size
- Regional marketing expenditure
- Differences in product availability

Regional manager assignments provide business context.
The results do not establish individual management
performance or responsibility for regional losses.

State-level and city-level losses use different levels
of aggregation and contain overlapping transactions.
These loss amounts should not be added together.

Historical losses also do not represent guaranteed
recoverable profit.

## 10. Conclusion

Geographic performance varies considerably across
the business.

West achieved the highest overall revenue, profit
and profit margin, while Central recorded the lowest
profit margin and highest exposure to high discounts.

Central and South experienced substantial profitability
declines during 2026.

Texas, Ohio and Pennsylvania accounted for approximately
59.22% of aggregate losses among unprofitable states
and provinces.

These findings support targeted geographical investigations
and more detailed reviews of regional discount practices.

## 11. Technical Approach

The analysis was conducted using PostgreSQL.

SQL techniques applied include:

- LEFT JOIN
- Temporary views
- Geographic aggregation
- Conditional aggregation
- Window functions
- PARTITION BY
- LAG()
- RANK()
- COALESCE()
- Cumulative percentage calculations
- Year-over-year performance comparisons

## Related Analysis

- [Business Performance Analysis](business_performance_report.md)
- [Product Profitability Analysis](product_profitability_report.md)
- [Discount Effectiveness Analysis](discount_effectiveness_report.md)
- [Customer Analysis](customer_analysis_report.md)
- [Regional Analysis SQL](../sql/09_regional_analysis.sql)

## Data Source

Tableau Sample Superstore dataset containing fictional
retail transactions from 2023 to 2026.