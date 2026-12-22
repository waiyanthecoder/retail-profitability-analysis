# Data Quality Assessment Report

## 1. Dataset Overview

- Dataset: Sample Superstore
- Source: Tableau
- Total order lines: 10,194
- Original columns: 21
- Unique orders: 5,111
- Unique customers: 804
- Unique product IDs: 1,862

## 2. Missing Value Assessment

### Methodology

Excel COUNTBLANK, TRIM, LEN and SUMPRODUCT functions
were used to identify empty cells and cells containing
only ordinary spaces.

### Findings

- Blank cells: 0
- Space-only cells: 0

### Decision

No missing value treatment was required for the checks
performed on the Orders table.

## 3. Duplicate Record Assessment

### Methodology

Row ID uniqueness was validated using UNIQUE and ROWS.

Potential duplicate transactions were identified using
COUNTIFS with Order ID and Product ID as matching criteria.

Flagged records were then compared across the remaining
business attributes.

### Findings

- Duplicate Row ID occurrences: 0
- Records flagged for investigation: 22
- Potential duplicate pairs: 2

| Pair | Row IDs | Classification |
|------|---------|----------------|
| 1 | 391, 392 | Potential duplicate |
| 2 | 1699, 1700 | Potential duplicate |

### Decision

All records were retained because identical business
attributes may represent legitimate repeated purchases.

Removing records without sufficient evidence could
understate sales and distort profitability metrics.

The potential duplicates were documented for further
verification.

### Remaining Records

10,194 order lines.