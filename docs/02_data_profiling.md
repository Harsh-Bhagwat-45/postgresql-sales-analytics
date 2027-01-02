
# Data Understanding & Profiling

## 1. Objective

The purpose of this phase was to understand the available Gold
Layer data, check its quality, and identify any limitations
before starting business analysis.

## 2. Data Source & Schema Understanding

The following Gold Layer views are used in this project:

| View | Total Records | Columns |
|---|---:|---:|
| gold.dim_customers | 18,484 | 10 |
| gold.dim_products | 295 | 11 |
| gold.fact_sales | 60,398 | 9 |

I explored the available views, columns, data types, and the
purpose of each view before starting the analysis.

## 3. Data Grain & Relationship Validation

The fact_sales view contains one product sales line within
an order.

| Validation | Result |
|---|---|
| Total sales records | 60,398 |
| Distinct orders | 27,659 |
| Duplicate order-product combinations | 0 |
| Duplicate dimension keys | 0 |
| NULL dimension keys | 0 |
| Unmatched customer records | 0 |
| Unmatched product records | 0 |

### Product Count Difference

During row count validation, I found that the Silver product
master contains 397 records, but the Gold product dimension
contains only 295 records.

After checking the Gold view definition, I found that only
current product records are included using the following condition:

`product_end_date IS NULL`

The remaining 102 records are historical product versions.

All sales records in the Gold Layer have matching product
and customer keys.

## 4. Dimension Data Profiling

### 4.1 Customer Dimension

| Attribute | Finding |
|---|---|
| Birth date | 16 NULL values |
| Gender | 15 Unknown values |
| Country | 337 Unknown values |
| Marital status | No missing information found |
| Blank strings | 0 |

The customer base has 9,341 male customers, 9,128 female
customers, and 15 customers with unknown gender information.

The United States has the highest customer count (7,482),
followed by Australia (3,591).

These counts represent customer distribution, not sales
or revenue contribution.

### 4.2 Product Dimension

| Attribute | Finding |
|---|---|
| Current product cost | 2 NULL values |
| Product line | 17 NULL values |
| Categories | 4 |
| Subcategories | 37 |
| Product lines | 4 non-NULL values |
| Blank strings | 0 |

Product distribution:

| Category | Product Count | Percentage |
|---|---:|---:|
| Components | 134 | 45.42% |
| Bikes | 97 | 32.88% |
| Clothing | 35 | 11.86% |
| Accessories | 29 | 9.83% |

Components has the highest number of products in the catalog.
This does not mean it has the highest sales.

### 4.3 Missing Product Cost Investigation

Two products have missing current product costs.

I joined these products with fact_sales to check their sales
and understand the impact of the missing costs.

Both products have zero recorded orders, revenue, and quantity.

**Conclusion:** The missing costs do not directly affect the
available historical sales-based analysis.

### 4.4 Missing Product Line Investigation

I found 17 products with missing product lines.

All these products belong to the Components category and
are spread across seven specific subcategories.

This pattern suggests that product line may not apply to
some components, but the actual business rule is not confirmed.

After checking their sales records, I found that none of
these 17 products has recorded sales.

**Conclusion:** The missing product lines have no direct
impact on the available sales data, but they affect product
catalog classification.

### 4.5 Mapping Consistency

I checked whether category codes, subcategories, and categories
are consistently mapped.

| Mapping | Conflicting Records/Groups |
|---|---:|
| Category code to subcategory | 0 |
| Subcategory to category code | 0 |
| Subcategory to category | 0 |

No mapping conflicts were found.

## 5. Date & Time Profiling

### 5.1 Date Range

| Date Column | Minimum | Maximum | NULLs |
|---|---|---|---:|
| order_date | 2010-12-29 | 2014-01-28 | 3 |
| ship_date | 2011-01-05 | 2014-02-04 | 0 |
| due_date | 2011-01-10 | 2014-02-09 | 0 |
| birth_date | 1916-02-10 | 1986-06-25 | 16 |
| customer_create_date | 2025-10-06 | 2026-01-27 | 0 |
| product_start_date | 2003-07-01 | 2013-07-01 | 0 |

The sales data covers 1,126 elapsed days.

The years 2010 and 2014 contain incomplete yearly data.
This needs to be considered during yearly performance comparisons.

### 5.2 Missing Order Date Investigation

During year-wise profiling, I found three sales records
belonging to two orders with missing order dates.

The total revenue of these records is 34.

I checked all other sales lines of the affected orders to
find whether a valid order date was available.

However, all lines of these orders have missing order dates.

**Decision:** Include these records in overall sales metrics,
but exclude them from order-date-based trend analysis.

### 5.3 Sales Date Consistency

I checked the date sequence and calculated the difference
between the available sales dates.

| Validation | Result |
|---|---|
| Date sequence violations | 0 |
| Order date to ship date | 7 days for 60,395 records |
| Missing shipping duration | 3 records |
| Ship date to due date | 5 days for 60,398 records |

The duration pattern is consistent across the available records.

Although missing order dates could be estimated using this
pattern, the actual dates are not confirmed.

No missing dates were replaced.

### 5.4 Customer Creation Date Mismatch

The customer creation dates are from 2025 to 2026, while
the sales data is from 2010 to 2014.

These dates may represent record creation in the system
rather than original customer registration.

The exact meaning is not confirmed.

**Decision:** Do not use this column for registration-based
customer acquisition analysis.

### 5.5 Product Start Date Investigation

I found 26,656 sales records where the order date is earlier
than the recorded product start date.

To understand this issue, I selected one affected product
and checked its historical records in the Silver Layer.

Product: Sport-100 Helmet - Red  
Product code: HL-U509-R

| Product ID | Start Date | End Date |
|---|---|---|
| 212 | 2011-07-01 | 2012-06-30 |
| 213 | 2012-07-01 | 2013-06-30 |
| 214 | 2013-07-01 | NULL |

The product was sold on 28 December 2012, when version 213
was valid.

However, the Gold Layer contains the current version 214,
which starts on 1 July 2013.

This explains the date mismatch for the selected product.
The remaining affected records were not individually investigated.

**Decision:** The current product start date should not be
treated as the original product launch date.

## 6. Numerical Data Profiling

### 6.1 Numerical Summary

| Measure | Minimum | Maximum | Average |
|---|---:|---:|---:|
| Sales amount | 2 | 3,578 | 486.05 |
| Quantity | 1 | 10 | 1.00 |
| Unit price | 2 | 3,578 | 486.04 |
| Current product cost | 1 | 2,171 | 434.01 |

No zero or negative values were found in the available
non-NULL numerical values.

### 6.2 Numerical Completeness

| Measure | NULL Records |
|---|---:|
| Sales amount | 0 |
| Quantity | 0 |
| Unit price | 0 |
| Current product cost | 2 |

### 6.3 Calculation Validation

I validated the following calculation:

`Sales Amount = Quantity × Unit Price`

No inconsistent sales calculations were found.

Current product cost may not represent the actual cost
at the time of a historical sale.

Therefore, actual historical profit cannot be calculated
reliably using the current product cost alone.

## 7. Analytical Readiness Assessment

### 7.1 Business Requirements

| ID | Business Requirement | Status |
|---|---|---|
| BR-01 | Overall Business Performance | Supported |
| BR-02 | Sales Trends & Growth | Supported with limitations |
| BR-03 | Customer Performance | Supported |
| BR-04 | Product Performance | Supported with limitations |
| BR-05 | Geographic Performance | Supported with limitations |
| BR-06 | Customer Purchasing Behaviour | Supported |
| BR-07 | Business Problem Investigation | Supported |
| BR-08 | Business Recommendations | Supported |

Business findings and recommendations will depend on the
available data and its limitations.

### 7.2 Data Limitations

| Limitation | Decision |
|---|---|
| Missing order dates | Exclude from time-based trends |
| Incomplete years | Compare equivalent time periods |
| Missing birth dates | Exclude from age calculations |
| Unknown country and gender | Keep as Unknown |
| Missing product attributes | Consider during product analysis |
| Customer creation date mismatch | Avoid registration-based acquisition analysis |
| Current product versions | Limit historical product analysis |
| Current product cost | Avoid actual historical profit claims |
| Actual delivery date unavailable | Delivery performance cannot be confirmed |

## 8. SQL Scripts

- [Schema and Grain Validation](../scripts/02_data_profiling.sql)
- [Dimension Profiling](../scripts/02_03_dimension_profiling.sql)
- [Date and Numerical Profiling](../scripts/02_04_05_date_and_numerical_profiling.sql)

## 9. Conclusion

Through this phase, I understood the structure of the Gold
Layer, validated the relationships and sales measures,
and identified important data limitations.

The available data supports the main business requirements,
with some limitations in historical and time-based analysis.

No source data was modified during this phase.

The data is ready for the next phase:
Business Metrics & KPI Framework.
