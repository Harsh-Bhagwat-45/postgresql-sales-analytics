
-- ==================================================
-- Phase 02: Data Understanding & Profiling
-- step 2.1: Data Source & Schema Understanding
-- And 
-- step 2.2 : Data Grain & Relationship Validation
-- ==================================================


-- ==================================================
-- Step 2.1: Data Source & Schema Understanding
-- ==================================================

-- 1. Identify the current database

SELECT current_database();


-- 2. Identify available schemas

SELECT schema_name
FROM information_schema.schemata;


-- 3. Identify tables and views in the Gold schema

SELECT table_name,
       table_type
FROM information_schema.tables
WHERE table_schema = 'gold';


-- 4. Identify column names and data types

SELECT table_name,
       column_name,
       data_type
FROM information_schema.columns
WHERE table_schema = 'gold'
ORDER BY table_name, ordinal_position;


-- ==================================================
-- Step 2.2: Data Grain & Relationship Validation
-- ==================================================


-- 2.2.1 Row Count Validation
-- --------------------------------------------------

SELECT 'dim_customers' AS view_name,
       COUNT(*) AS row_count
FROM gold.dim_customers

UNION ALL

SELECT 'dim_products',
       COUNT(*)
FROM gold.dim_products

UNION ALL

SELECT 'fact_sales',
       COUNT(*)
FROM gold.fact_sales;


-- Investigate the product row count difference

SELECT 'silver.crm_product_master' AS object_name,
       COUNT(*) AS row_count
FROM silver.crm_product_master

UNION ALL

SELECT 'gold.dim_products',
       COUNT(*)
FROM gold.dim_products;


-- Inspect the Gold product view definition

SELECT pg_get_viewdef('gold.dim_products', true);


-- Validate current and historical product records

SELECT 'Current Records' AS record_type,
       COUNT(*) AS row_count
FROM silver.crm_product_master
WHERE product_end_date IS NULL

UNION ALL

SELECT 'Historical Records',
       COUNT(*)
FROM silver.crm_product_master
WHERE product_end_date IS NOT NULL;


-- Verify data types of the product join columns

SELECT table_name,
       column_name,
       data_type
FROM information_schema.columns
WHERE table_schema = 'silver'
  AND (
       (table_name = 'crm_product_master'
        AND column_name = 'category_code')
       OR
       (table_name = 'product_category'
        AND column_name = 'product_code')
      )
ORDER BY table_name, ordinal_position;


-- 2.2.2 Dimension Key Uniqueness
-- --------------------------------------------------

SELECT 'dim_customers' AS view_name,
       COUNT(*) AS total_records,
       COUNT(customer_key) AS non_null_keys,
       COUNT(DISTINCT customer_key) AS distinct_keys
FROM gold.dim_customers

UNION ALL

SELECT 'dim_products',
       COUNT(*),
       COUNT(product_key),
       COUNT(DISTINCT product_key)
FROM gold.dim_products;


-- 2.2.3 Fact Sales Grain Validation
-- --------------------------------------------------

-- Compare sales records and distinct orders

SELECT 'fact_sales' AS view_name,
       COUNT(*) AS total_records,
       COUNT(DISTINCT order_number) AS distinct_orders
FROM gold.fact_sales;


-- Identify repeated order-product combinations

SELECT order_number,
       product_key,
       COUNT(*) AS occurrence_count
FROM gold.fact_sales
GROUP BY order_number,
         product_key
HAVING COUNT(*) > 1
ORDER BY order_number;


-- Validate non-null grain columns

SELECT 'fact_sales' AS view_name,
       COUNT(*) AS total_records,
       COUNT(order_number) AS non_null_orders,
       COUNT(product_key) AS non_null_product_keys
FROM gold.fact_sales;


-- 2.2.4 Relationship Integrity Validation
-- --------------------------------------------------

SELECT 'Customer Relationship' AS relationship_name,
       COUNT(*) AS unmatched_records
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_customers AS c
    ON f.customer_key = c.customer_key
WHERE c.customer_key IS NULL

UNION ALL

SELECT 'Product Relationship',
       COUNT(*)
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_products AS p
    ON f.product_key = p.product_key
WHERE p.product_key IS NULL;
