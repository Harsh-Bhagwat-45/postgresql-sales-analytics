# Business Requirements

**Project:** PostgreSQL Sales Analytics — Exploratory Data Analysis & Advanced Analytics  
**Phase:** 01 — Business Understanding & Requirements

## 1. Project Overview

This project uses the existing PostgreSQL Data Warehouse to analyze historical sales, customer, and product data.

The previous project focused on preparing reliable, analytics-ready data using Medallion Architecture. This project focuses on understanding business performance and identifying useful business insights.

### Data Sources

- `gold.dim_customers`
- `gold.dim_products`
- `gold.fact_sales`

## 2. Business Objectives

The primary objective is to evaluate overall sales and business performance.

Supporting objectives:

- Understand sales trends and growth.
- Evaluate customer and product performance.
- Understand customer purchasing behaviour.
- Identify business problems and growth opportunities.
- Provide data-supported business recommendations.

## 3. Business Context & Stakeholders

The project considers a hypothetical retail company that wants to understand its business performance using the available historical data.

| Stakeholder | Business Interest |
|---|---|
| Executive Management | Overall business performance and growth |
| Sales Team | Revenue, orders, and sales trends |
| Marketing Team | Customer behaviour and segmentation |
| Product Management | Product demand and performance |

Executive Management is the primary stakeholder.

## 4. Business Requirements

| ID | Requirement | Description |
|---|---|---|
| BR-01 | Overall Business Performance | Evaluate key business metrics and overall performance. |
| BR-02 | Sales Trends & Growth | Understand changes in sales over time. |
| BR-03 | Customer Performance | Identify valuable customers and their contribution. |
| BR-04 | Product Performance | Identify high-performing and underperforming products and categories. |
| BR-05 | Geographic Performance | Evaluate sales across different markets. |
| BR-06 | Customer Purchasing Behaviour | Understand purchasing patterns and repeat purchases. |
| BR-07 | Business Problem Investigation | Investigate possible reasons behind performance changes. |
| BR-08 | Business Recommendations | Suggest business improvements based on validated findings. |

These requirements will be reviewed after data profiling to determine which analyses are supported by the available data.

## 5. Project Scope

### In Scope

- Data profiling and analytical readiness assessment.
- Business metrics and KPI analysis.
- Exploratory data analysis.
- Sales, customer, product, and geographic analysis.
- Advanced analytics supported by the available data.
- Hypothesis-based business investigation.
- Result validation and business recommendations.

### Out of Scope

- Rebuilding the existing data warehouse.
- Developing new ETL pipelines.
- Collecting external datasets.
- Machine learning and predictive modeling.
- Power BI dashboard development.
- Real-time analytics and cloud deployment.

## 6. Preliminary Data Limitations

| Limitation | Potential Impact |
|---|---|
| Historical sales data | Results may not represent current business performance. |
| Customer creation date mismatch | Customer acquisition and lifetime analysis may be affected. |
| Product cost limitations | Historical profitability may not be reliable. |
| Missing order dates | Time-based analysis may be affected. |

These limitations will be verified during data profiling. Additional limitations will be documented if identified.

Profitability and other advanced analyses will depend on data availability and reliability.

## 7. Expected Deliverables

- Data profiling report.
- Business metrics and KPI definitions.
- EDA and advanced analytics SQL scripts.
- Analytical findings and investigation reports.
- Result validation and business recommendations.
- Final project documentation.

## 8. Success Criteria

- Business questions are addressed using reliable data.
- Business metrics and analytical results are validated.
- Findings are supported by evidence.
- Data limitations are clearly documented.
- Recommendations are relevant to the business objectives.

The project scope and analytical requirements may be updated based on data profiling and actual findings.