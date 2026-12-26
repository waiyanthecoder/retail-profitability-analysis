# Retail Profitability Analysis & Discount Strategy Optimization

An end-to-end retail analytics project investigating profitability, discount effectiveness, customer behavior and regional performance across the United States and Canada.

**Author:** Htet Wai Yan  
**Tools:** Excel | Python | PostgreSQL | Tableau | Git  
**Analysis Period:** 2023–2026  
**Project Status:** Completed

[View Interactive Tableau Dashboard](https://public.tableau.com/app/profile/htet.wai.yan6670/viz/Retail_Profitability_Analysis_17983137194770/01-ExecutiveOverview) · [Download Tableau Workbook](dashboard/Retail_Profitability_Analysis.twbx) · [Explore SQL Analysis](sql/) · [Read Analytical Reports](reports/)

---

## Executive Summary

The business generated **$2.33 million in revenue** and **$292,296.81 in profit**, achieving an overall profit margin of **12.56%** across 5,111 orders.

Despite strong revenue growth, the analysis identified significant profitability risks associated with high discounts, underperforming products and geographic loss concentration.

The most significant finding was that order lines with discounts of 30% or higher generated a combined loss of **$136,020.69**.

Business scenario modeling suggests that reducing discounts by 10 percentage points on these transactions could increase profit by approximately **$73,122**, assuming unchanged demand and costs.

The analysis also identified opportunities to improve Furniture profitability, recover product-level losses and reconnect with historically valuable customers.

### Key Performance Indicators

| Metric | Value |
|---|---:|
| Total Revenue | $2,326,534.35 |
| Total Profit | $292,296.81 |
| Profit Margin | 12.56% |
| Total Orders | 5,111 |
| Total Customers | 804 |
| Total Units Sold | 38,654 |
| Average Order Value | $455.20 |
| Revenue per Customer | $2,893.70 |
| Order Return Rate | 5.79% |

---

## Interactive Dashboards

The Tableau workbook contains three interactive dashboards that allow users to explore business performance through different analytical perspectives.

[Open the interactive Tableau workbook](https://public.tableau.com/app/profile/htet.wai.yan6670/viz/Retail_Profitability_Analysis_17983137194770/01-ExecutiveOverview)

### 01. Executive Overview

![Executive Overview](images/executive_overview.png)

Provides a high-level overview of business performance.

- Financial and operational KPIs
- Monthly revenue and profit trends
- Revenue and profit margin by product category
- Regional performance comparison
- Interactive year, region and customer segment filters

### 02. Product & Profitability Analysis

![Product and Profitability Analysis](images/product_profitability.png)

Identifies profitable products, loss-making products and pricing opportunities.

- Product profitability KPIs
- Top 10 profitable products
- Top 10 loss-making products
- Sub-category profitability
- Discount effectiveness
- High-value sales contribution
- Interactive category, region and year filters

### 03. Customer & Regional Analysis

![Customer and Regional Analysis](images/customer_regional.png)

Examines customer value, purchasing behavior, geographic performance and returns.

- Customer profitability KPIs
- RFM customer segmentation
- Top 10 customers by profit
- Regional profitability
- State and province performance
- Return rates by shipping mode
- Interactive segment, region and year filters

---

## Business Problem

Revenue growth alone does not guarantee sustainable profitability. Excessive discounts, loss-making products, inefficient pricing and customer returns can reduce the financial benefits of increasing sales.

This project investigates how a retail business could improve profitability while maintaining customer demand and identifying commercially valuable growth opportunities.

### Business Questions

1. How have revenue, profit and profit margin changed over time?
2. Which products and categories generate the highest profits and losses?
3. How are discounts associated with profitability?
4. Which customer groups contribute the most business value?
5. Which regions and states require management attention?
6. How much revenue is associated with returned orders?
7. How dependent is the business on high-value transactions?
8. How could alternative pricing and discount strategies affect profitability?

---

## Dataset

The project uses Tableau's Sample Superstore dataset, representing fictional retail transactions across the United States and Canada.

| Dataset | Records | Description |
|---|---:|---|
| Orders | 10,194 | Order-level product lines, sales, discounts and profit |
| Returns | 296 | Returned order identifiers |
| People | 4 | Regional manager assignments |

### Dataset Characteristics

| Attribute | Details |
|---|---|
| Order Date Range | January 2023 – December 2026 |
| Countries | United States and Canada |
| Regions | Central, East, South and West |
| Product Categories | Furniture, Office Supplies and Technology |
| Customer Segments | Consumer, Corporate and Home Office |
| Unique Customers | 804 |
| Unique Orders | 5,111 |
| Unique Product IDs | 1,862 |
| Product ID and Name Combinations | 1,894 |

### Data Model

The Orders table serves as the central transactional table.

| Primary Table | Related Table | Relationship Key |
|---|---|---|
| Orders | Returns | Order ID |
| Orders | People | Region |

An order can contain multiple product lines. Distinct order counts are therefore used when calculating order-level metrics.

Product-level analysis uses product identifiers together with product names, categories and sub-categories to distinguish products that share the same identifier.

---

## Tools and Technologies

| Tool | Purpose |
|---|---|
| Microsoft Excel | Initial data exploration, data quality assessment and statistical analysis |
| Python | Automated data preparation and validation |
| Pandas | Data transformation, cleaning and CSV generation |
| PostgreSQL | Relational database management and business analysis |
| Tableau | Interactive dashboards and visual analytics |
| Git and GitHub | Version control and project documentation |
| VS Code | Development environment |

---

## Analytical Workflow

### 1. Data Exploration and Quality Assessment

Initial exploration was performed in Excel to understand the dataset structure, identify quality issues and evaluate potential analytical risks.

The assessment included:

- Missing values and whitespace detection
- Duplicate record investigation
- Data type consistency
- Order and shipping date validation
- Postal code consistency
- Outlier detection using the interquartile range
- Revenue and profit reconciliation

Repeated order and product combinations were investigated before making removal decisions. Records with unique row identifiers were retained to avoid removing potentially legitimate purchases without sufficient evidence.

[Read the Data Quality Assessment Report](reports/data_quality_report.md)

### 2. Automated Data Preparation

A Python pipeline was developed to prepare the raw Excel workbook for database analysis and visualization.

The pipeline performs the following operations:

- Reads the Orders, Returns and People worksheets
- Standardizes column names
- Converts and validates date fields
- Preserves postal codes as text
- Restores missing leading zeros in US postal codes
- Validates unique row identifiers
- Checks shipping and order date consistency
- Reconciles financial totals
- Exports cleaned CSV datasets
- Verifies exported files through round-trip validation

A total of 438 postal codes requiring correction were identified during preparation.

[View Python Data Preparation Script](scripts/prepare_data.py)

### 3. PostgreSQL Analysis

The cleaned datasets were imported into PostgreSQL using a relational schema with primary keys, foreign keys, appropriate data types and validation constraints.

The SQL analysis incorporates:

- Common table expressions (CTEs)
- Window functions
- Aggregate functions
- Conditional aggregation
- Temporary views
- Ranking and percentile calculations
- Pareto analysis
- RFM segmentation
- Interquartile range analysis
- Year-over-year growth calculations
- Moving averages
- Business scenario modeling
- Demand sensitivity analysis

### 4. Tableau Visualization

Three interactive dashboards were developed using the prepared datasets.

Dashboard measures were reconciled against PostgreSQL outputs, including revenue, profit, customer counts, product profitability, return rates and customer segmentation.

Interactive filters were tested across different years, regions, categories and customer segments.

---

## Key Findings

### 1. Revenue growth outpaced profit growth in 2026

| Year | Revenue | Profit | Profit Margin |
|---|---:|---:|---:|
| 2023 | $494,040.21 | $51,684.30 | 10.46% |
| 2024 | $472,993.03 | $62,020.97 | 13.11% |
| 2025 | $613,933.58 | $82,665.20 | 13.46% |
| 2026 | $745,567.53 | $95,926.35 | 12.87% |

Between 2025 and 2026:

- Revenue increased by 21.44%.
- Profit increased by 16.04%.
- Order volume increased by 28.58%.
- Profit margin declined by 0.59 percentage points.

Although 2026 recorded the highest revenue and profit, the decline in margin indicates that profitability did not improve at the same rate as revenue.

**Business implication**

Management should monitor profit margins alongside revenue growth, particularly when evaluating promotional campaigns and sales incentives.

[Business Performance Report](reports/business_performance_report.md) | [Monthly Trends Report](reports/monthly_trends_report.md)

### 2. Furniture generated substantial revenue but limited profit

| Category | Revenue | Profit Margin |
|---|---:|---:|
| Technology | $839,893.28 | 17.45% |
| Furniture | $754,747.76 | 2.61% |
| Office Supplies | $731,893.31 | 17.22% |

Furniture generated the second-highest revenue but achieved the lowest profit margin.

The Tables sub-category recorded a net loss of $17,753.21, making it a priority for further investigation.

Product-level analysis identified:

- 1,584 profitable products
- 304 loss-making products
- 6 break-even products
- $77,634.00 in combined net product losses

The 10 largest loss-making products accounted for 37.95% of total net product losses.

**Business implication**

Management could prioritize pricing, discount and cost reviews for products responsible for the largest losses.

[Product Profitability Report](reports/product_profitability_report.md)

### 3. High discounts were strongly associated with negative profitability

| Discount Band | Profit |
|---|---:|
| No Discount | $326,718.59 |
| Above 0% to Below 30% | $101,598.91 |
| 30% and Above | -$136,020.69 |

The high-discount group contained 1,415 order lines and generated $364,760.15 in revenue.

To reduce the influence of differences in product mix, products sold in both lower and higher discount ranges were compared.

| Comparison | Result |
|---|---:|
| Products observed in both discount ranges | 628 |
| Products with lower margins at higher discounts | 627 |
| Percentage with lower margins | 99.84% |
| Products with at least three lines in each range | 139 |
| Percentage with lower margins in this subset | 100.00% |

The relationship remained consistent under the stricter sample-size requirement.

The 30% threshold was selected from observed historical profitability patterns. It represents a descriptive threshold for investigation.

**Business implication**

Introduce additional approval requirements for discounts of 30% or higher and test alternative pricing policies on selected products.

[Discount Effectiveness Report](reports/discount_effectiveness_report.md)

### 4. High-value transactions generated a disproportionate share of revenue

High-value order lines were identified using the interquartile range (IQR) method.

```text
IQR = Q3 - Q1

Upper Bound = Q3 + (1.5 × IQR)
```

The calculated upper threshold was $497.92.

| Metric | High-Value Order Lines |
|---|---:|
| Number of Order Lines | 1,183 |
| Share of Order Lines | 11.60% |
| Revenue | $1,493,526.04 |
| Revenue Contribution | 64.20% |
| Profit Contribution | 65.16% |
| Profit Margin | 12.75% |

Only 11.60% of order lines generated approximately two-thirds of total revenue and profit.

These transactions were retained because they represent commercially significant sales activity.

**Business implication**

Protect high-value customer relationships and monitor the profitability, discount exposure and return behavior of large transactions.

[High-Value Sales Report](reports/high_value_analysis_report.md)

### 5. Customer segmentation identified retention opportunities

RFM analysis was used to evaluate customers across three behavioral dimensions.

| Metric | Definition |
|---|---|
| Recency | Days since the customer's most recent purchase |
| Frequency | Number of distinct orders |
| Monetary | Total customer revenue |

Customers were scored using percentile-based rankings and classified into five behavioral cohorts.

| RFM Cohort | Customers | Customer Share |
|---|---:|---:|
| Inactive Customers | 282 | 35.07% |
| Other Customers | 250 | 31.09% |
| Recent Repeat Customers | 143 | 17.79% |
| Champions | 88 | 10.95% |
| At Risk | 41 | 5.10% |
| **Total** | **804** | **100.00%** |

The 41 At Risk customers historically generated $237,870.28 in revenue and $40,623.41 in profit, achieving a combined margin of 17.08%.

Customer profitability analysis also identified 159 unprofitable customers with combined net losses of $71,545.09.

**Business implication**

Prioritize personalized re-engagement campaigns for historically profitable At Risk customers and investigate the purchasing patterns of consistently unprofitable customers.

[Customer Analysis Report](reports/customer_analysis_report.md)

### 6. Regional performance revealed geographic profitability risks

| Region | Profit | Profit Margin |
|---|---:|---:|
| West | $110,798.82 | 14.98% |
| East | $94,883.26 | 13.71% |
| South | $46,749.43 | 11.93% |
| Central | $39,865.31 | 7.92% |

The Central region recorded the lowest profit margin despite generating more revenue than the South.

The largest state-level losses were concentrated in:

| State | Net Profit |
|---|---:|
| Texas | -$25,729.36 |
| Ohio | -$16,971.38 |
| Pennsylvania | -$15,559.96 |
| Illinois | -$12,607.89 |
| North Carolina | -$7,490.91 |

**Business implication**

Investigate regional pricing policies, product mix and discount exposure, beginning with the largest loss-making markets.

[Regional Analysis Report](reports/regional_analysis_report.md)

### 7. Returned orders represented significant revenue exposure

| Metric | Value |
|---|---:|
| Total Orders | 5,111 |
| Returned Orders | 296 |
| Order Return Rate | 5.79% |
| Revenue Associated with Returned Orders | $180,504.28 |
| Revenue Exposure | 7.76% |

Returned orders represented 5.79% of all orders but accounted for 7.76% of recorded revenue.

Return rates also varied by shipping mode.

| Shipping Mode | Return Rate |
|---|---:|
| Same Day | 7.14% |
| First Class | 6.79% |
| Second Class | 5.60% |
| Standard Class | 5.48% |

The dataset does not provide return reasons, refunded quantities or actual refund amounts. Revenue associated with returned orders is treated as financial exposure.

**Business implication**

Investigate return causes by shipping method, product category and order value before implementing changes to fulfillment policies.

[Return Analysis Report](reports/return_analysis_report.md)

---

## Business Scenario Modeling

Historical financial data was used to evaluate potential profitability improvement opportunities under alternative business assumptions.

### Scenario 1. Recover a portion of product losses

The 304 loss-making products generated combined net losses of $77,634.00.

| Loss Recovery | Additional Profit | Projected Profit | Projected Margin |
|---|---:|---:|---:|
| 10% | $7,763.40 | $300,060.21 | 12.90% |
| 25% | $19,408.50 | $311,705.31 | 13.40% |
| 50% | $38,817.00 | $331,113.82 | 14.23% |

Recovering 25% of historical product losses could improve overall profit by approximately 6.64%, assuming unchanged revenue.

### Scenario 2. Improve Furniture profitability

Furniture currently operates at a profit margin of 2.61%.

| Target Furniture Margin | Additional Profit | Projected Company Margin |
|---|---:|---:|
| 5% | $18,007.39 | 13.34% |
| 8% | $40,649.83 | 14.31% |
| 10% | $55,744.78 | 14.96% |

Achieving an 8% Furniture margin could generate approximately $40,650 in additional profit at unchanged revenue.

### Scenario 3. Reduce excessive discounts

The analysis models reductions in discount rates for order lines originally discounted by 30% or more.

| Discount Reduction | Additional Revenue | Projected Profit | Projected Margin |
|---|---:|---:|---:|
| 0 percentage points | $0.00 | $292,296.81 | 12.56% |
| 5 percentage points | $36,560.92 | $328,857.73 | 13.92% |
| 10 percentage points | $73,121.84 | $365,418.65 | 15.23% |

These estimates assume unchanged sales quantities and costs.

### Scenario 4. Evaluate demand sensitivity

Reducing discounts may affect purchasing demand. A sensitivity analysis was conducted to evaluate how changes in demand could affect projected profitability.

| Discount Reduction | Demand Decline | Profit Change | Projected Profit |
|---|---:|---:|---:|
| 5 pp | 0% | +$36,560.92 | $328,857.73 |
| 5 pp | 10% | -$3,571.19 | $288,725.63 |
| 5 pp | 20% | -$43,703.29 | $248,593.52 |
| 10 pp | 0% | +$73,121.84 | $365,418.65 |
| 10 pp | 10% | +$29,333.64 | $321,630.46 |
| 10 pp | 20% | -$14,454.56 | $277,842.26 |

*pp = percentage points.*

Under the assumption that total costs remain fixed, the estimated break-even demand declines for affected transactions are:

- 9.11% for a five-percentage-point discount reduction.
- 16.70% for a ten-percentage-point discount reduction.

These scenarios demonstrate the importance of testing customer price sensitivity before implementing widespread pricing changes.

Scenario results are independent estimates and should not be added together because the affected transactions may overlap.

[Business Scenario Report](reports/business_scenario_report.md)

---

## Business Recommendations

| Priority | Recommendation | Supporting Evidence | Suggested KPI |
|---|---|---|---|
| High | Introduce approval controls for large discounts | $136K in combined high-discount losses | High-discount profit margin |
| High | Review the largest loss-making products | Top 10 account for 37.95% of product losses | Net product losses |
| High | Improve Furniture pricing and cost management | 2.61% category margin | Furniture profit margin |
| High | Investigate underperforming geographic markets | Central region margin of 7.92% | Regional profit margin |
| Medium | Re-engage historically valuable customers | 41 At Risk customers generated $40.6K in historical profit | Customer reactivation rate |
| Medium | Protect high-value transactions | 64.20% of total revenue | High-value profit contribution |
| Medium | Investigate return drivers | $180.5K in revenue exposure | Order return rate |

### Recommended Implementation Approach

1. Establish baseline profitability and discount performance metrics.
2. Select high-loss products for a controlled pricing pilot.
3. Compare demand, revenue and profit against an appropriate control group.
4. Monitor customer retention and return behavior.
5. Expand successful interventions after evaluating their financial impact.

---

## SQL Analysis and Documentation

The project contains 12 SQL scripts covering database preparation, exploratory analysis and business scenario modeling.

| No. | Analysis | SQL Script | Report |
|---:|---|---|---|
| 01 | Database Schema | [SQL](sql/01_create_tables.sql) | — |
| 02 | Data Import | [SQL](sql/02_import_data.sql) | — |
| 03 | Data Validation | [SQL](sql/03_validate_data.sql) | [Report](reports/data_quality_report.md) |
| 04 | Business Performance | [SQL](sql/04_business_performance.sql) | [Report](reports/business_performance_report.md) |
| 05 | Monthly Trends | [SQL](sql/05_monthly_trends.sql) | [Report](reports/monthly_trends_report.md) |
| 06 | Product Profitability | [SQL](sql/06_product_profitability.sql) | [Report](reports/product_profitability_report.md) |
| 07 | Discount Effectiveness | [SQL](sql/07_discount_effectiveness.sql) | [Report](reports/discount_effectiveness_report.md) |
| 08 | Customer Analysis | [SQL](sql/08_customer_analysis.sql) | [Report](reports/customer_analysis_report.md) |
| 09 | Regional Analysis | [SQL](sql/09_regional_analysis.sql) | [Report](reports/regional_analysis_report.md) |
| 10 | Return Analysis | [SQL](sql/10_return_analysis.sql) | [Report](reports/return_analysis_report.md) |
| 11 | High-Value Sales | [SQL](sql/11_high_value_analysis.sql) | [Report](reports/high_value_analysis_report.md) |
| 12 | Business Scenarios | [SQL](sql/12_business_scenarios.sql) | [Report](reports/business_scenario_report.md) |

---

## Project Structure

```text
retail-profitability-analysis/
│
├── dashboard/
│   └── Retail_Profitability_Analysis.twbx
│
├── images/
│   ├── executive_overview.png
│   ├── product_profitability.png
│   └── customer_regional.png
│
├── reports/
│   ├── business_performance_report.md
│   ├── business_scenario_report.md
│   ├── customer_analysis_report.md
│   ├── data_quality_report.md
│   ├── discount_effectiveness_report.md
│   ├── high_value_analysis_report.md
│   ├── monthly_trends_report.md
│   ├── product_profitability_report.md
│   ├── regional_analysis_report.md
│   └── return_analysis_report.md
│
├── scripts/
│   └── prepare_data.py
│
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_import_data.sql
│   ├── 03_validate_data.sql
│   ├── 04_business_performance.sql
│   ├── 05_monthly_trends.sql
│   ├── 06_product_profitability.sql
│   ├── 07_discount_effectiveness.sql
│   ├── 08_customer_analysis.sql
│   ├── 09_regional_analysis.sql
│   ├── 10_return_analysis.sql
│   ├── 11_high_value_analysis.sql
│   └── 12_business_scenarios.sql
│
├── .gitignore
├── requirements.txt
└── README.md
```

---

## Reproducing the Analysis

### Option 1. Explore the dashboard

The simplest way to explore the project is through the published Tableau dashboard.

[View Interactive Dashboard](https://public.tableau.com/app/profile/htet.wai.yan6670/viz/Retail_Profitability_Analysis_17983137194770/01-ExecutiveOverview)

Alternatively, download the packaged Tableau workbook from the `dashboard` directory and open it using Tableau Desktop or Tableau Public.

### Option 2. Reproduce the Python and SQL analysis

#### Prerequisites

- Python 3
- PostgreSQL 17 or a compatible version
- PostgreSQL command-line client (`psql`)
- Git
- Tableau Public or Tableau Desktop for visualization

The following commands use Windows PowerShell.

#### 1. Set up the Python environment

Open a terminal in the repository root.

```powershell
python -m venv .venv

.\.venv\Scripts\Activate.ps1

python -m pip install -r requirements.txt
```

#### 2. Prepare the source dataset

The raw Excel and intermediate CSV files are excluded from the tracked repository.

Obtain a compatible Tableau Sample Superstore workbook containing the Orders, Returns and People worksheets.

Prepare the source file according to the input path specified in `scripts/prepare_data.py`.

The dataset version used in this analysis contains 10,194 order lines covering 2023–2026. Other releases of Sample Superstore may produce different results.

Run the preparation pipeline.

```powershell
python scripts/prepare_data.py
```

Expected CSV output:

```text
data/processed/
├── orders.csv
├── returns.csv
└── people.csv
```

#### 3. Create the PostgreSQL database

Using a PostgreSQL account with database creation privileges, create a new database.

```powershell
createdb -U postgres -h localhost retail_profitability
```

#### 4. Create tables and import data

Run the following commands from the repository root using a fresh database.

```powershell
psql -U postgres -h localhost -d retail_profitability -v ON_ERROR_STOP=1 -f sql/01_create_tables.sql

psql -U postgres -h localhost -d retail_profitability -v ON_ERROR_STOP=1 -f sql/02_import_data.sql
```

#### 5. Validate the imported data

```powershell
psql -U postgres -h localhost -d retail_profitability -v ON_ERROR_STOP=1 -f sql/03_validate_data.sql
```

Expected baseline validation results:

| Metric | Expected Value |
|---|---:|
| Order Lines | 10,194 |
| Unique Orders | 5,111 |
| Unique Customers | 804 |
| Unique Product IDs | 1,862 |
| Total Revenue | $2,326,534.35 |
| Total Profit | $292,296.81 |

#### 6. Execute the analytical scripts

Run scripts 04–12 individually or execute the following PowerShell loop.

```powershell
Get-ChildItem sql -Filter "*.sql" |
    Where-Object {
        $_.Name -match '^(0[4-9]|1[0-2])_'
    } |
    Sort-Object Name |
    ForEach-Object {
        Write-Host "Running $($_.Name)"

        psql -U postgres -h localhost `
            -d retail_profitability `
            -v ON_ERROR_STOP=1 `
            -f $_.FullName

        if ($LASTEXITCODE -ne 0) {
            throw "Execution failed for $($_.Name)"
        }
    }
```

The corresponding findings and interpretations are documented in the `reports` directory.

---

## Assumptions and Limitations

The following considerations should be taken into account when interpreting the findings.

- The Sample Superstore dataset contains fictional retail transactions.
- Historical associations between discounts and profitability do not establish causation.
- The 30% discount threshold was selected through historical analysis and may differ across products and markets.
- Product-level analysis uses a combination of product ID, product name, category and sub-category because some product IDs are associated with multiple product names.
- Return records identify returned orders but do not specify individual returned items, refund amounts or return reasons.
- Two order IDs were associated with multiple customer IDs, creating limitations for customer-level return attribution.
- RFM segmentation reflects historical purchasing behavior and does not predict future customer activity.
- The Tableau RFM cohorts use full-period scoring thresholds calibrated to the analyzed dataset.
- The high-value sales classification uses a full-period IQR threshold.
- Scenario modeling depends on assumptions about demand, costs and customer responses to pricing changes.
- Actual implementation costs, competitive conditions and customer price elasticity are unavailable.
- Minor differences in displayed totals may occur due to rounding.

---

## Skills Demonstrated

### Data Preparation and Management

- Data cleaning and transformation
- Automated data preparation
- Data quality assessment
- Relational database design
- Data validation and reconciliation

### SQL and Statistical Analysis

- Advanced SQL queries
- Window functions and CTEs
- Customer segmentation
- Pareto analysis
- Statistical outlier detection
- Time-series analysis
- Profitability analysis
- Scenario and sensitivity analysis

### Business Intelligence

- KPI development
- Interactive Tableau dashboard design
- Data storytelling
- Business performance monitoring
- Decision support and recommendations

### Technical Documentation

- Git version control
- Reproducible analytical workflows
- Business reporting
- Repository organization

---

## Future Improvements

- Develop customer retention and cohort analysis.
- Estimate price elasticity using suitable experimental or observational data.
- Evaluate customer lifetime value.
- Introduce forecast models for monthly sales and profit.
- Incorporate detailed return reasons and refund information when available.
- Automate recurring dashboard data refreshes.

---

## Data Source

Tableau Sample Superstore dataset.

The dataset is used for educational and portfolio purposes. All business findings and recommendations relate to the fictional retail environment represented in the dataset.

---

## Author

**Htet Wai Yan**

Informatics Student at Telkom University, Indonesia

- [GitHub](https://github.com/waiyanthecoder)
- [Tableau Public](https://public.tableau.com/app/profile/htet.wai.yan6670)
- [Interactive Retail Profitability Dashboard](https://public.tableau.com/app/profile/htet.wai.yan6670/viz/Retail_Profitability_Analysis_17983137194770/01-ExecutiveOverview)