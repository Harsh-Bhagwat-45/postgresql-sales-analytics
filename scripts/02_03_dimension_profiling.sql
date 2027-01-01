
-- ============================================================
-- STEP 2.3: DIMENSION DATA PROFILING
-- Purpose: Understand dimension attributes, data completeness,
-- distribution, consistency and analytical limitations.
-- ============================================================


-- ============================================================
-- 2.3.1 NULL AND DATA COMPLETENESS ANALYSIS
-- ============================================================

-- Customer dimension NULL profiling
SELECT
    COUNT(*) AS total_records,
    COUNT(*) - COUNT(customer_id) AS null_customer_id,
    COUNT(*) - COUNT(customer_code) AS null_customer_code,
    COUNT(*) - COUNT(first_name) AS null_first_name,
    COUNT(*) - COUNT(last_name) AS null_last_name,
    COUNT(*) - COUNT(country) AS null_country,
    COUNT(*) - COUNT(marital_status) AS null_marital_status,
    COUNT(*) - COUNT(gender) AS null_gender,
    COUNT(*) - COUNT(birth_date) AS null_birth_date,
    COUNT(*) - COUNT(customer_create_date) AS null_customer_create_date
FROM gold.dim_customers;


-- Product dimension NULL profiling
SELECT
    COUNT(*) AS total_records,
    COUNT(*) - COUNT(product_id) AS null_product_id,
    COUNT(*) - COUNT(product_code) AS null_product_code,
    COUNT(*) - COUNT(product_name) AS null_product_name,
    COUNT(*) - COUNT(category_code) AS null_category_code,
    COUNT(*) - COUNT(category) AS null_category,
    COUNT(*) - COUNT(subcategory) AS null_subcategory,
    COUNT(*) - COUNT(current_product_cost) AS null_product_cost,
    COUNT(*) - COUNT(product_line) AS null_product_line,
    COUNT(*) - COUNT(maintenance_status) AS null_maintenance_status,
    COUNT(*) - COUNT(product_start_date) AS null_product_start_date
FROM gold.dim_products;


-- Investigation 01: Missing product cost

-- Inspect affected products
SELECT *
FROM gold.dim_products
WHERE current_product_cost IS NULL
ORDER BY product_key;


-- Evaluate historical sales impact
SELECT
    p.product_key,
    p.product_name,
    COALESCE(SUM(s.sales_amount), 0) AS total_revenue,
    COALESCE(SUM(s.quantity), 0) AS total_quantity,
    COUNT(DISTINCT s.order_number) AS distinct_orders
FROM gold.dim_products AS p
LEFT JOIN gold.fact_sales AS s
    ON p.product_key = s.product_key
WHERE p.current_product_cost IS NULL
GROUP BY p.product_key, p.product_name
ORDER BY p.product_key;


-- Investigation 02: Missing product line

-- Inspect affected products
SELECT *
FROM gold.dim_products
WHERE product_line IS NULL
ORDER BY product_key;


-- Compare product line distribution within Components
SELECT
    product_line,
    COUNT(*) AS product_count
FROM gold.dim_products
WHERE category = 'Components'
GROUP BY product_line
ORDER BY product_count DESC;


-- Investigate missing values at subcategory level
SELECT
    subcategory,
    product_line,
    COUNT(*) AS product_count
FROM gold.dim_products
WHERE category = 'Components'
GROUP BY subcategory, product_line
ORDER BY subcategory, product_line;


-- Evaluate historical sales impact
SELECT
    p.product_key,
    p.product_name,
    COALESCE(SUM(s.sales_amount), 0) AS total_revenue,
    COALESCE(SUM(s.quantity), 0) AS total_quantity,
    COUNT(DISTINCT s.order_number) AS distinct_orders
FROM gold.dim_products AS p
LEFT JOIN gold.fact_sales AS s
    ON p.product_key = s.product_key
WHERE p.product_line IS NULL
GROUP BY p.product_key, p.product_name
ORDER BY p.product_key;


-- ============================================================
-- 2.3.2 DISTINCT VALUES AND CARDINALITY ANALYSIS
-- ============================================================

-- Customer categorical cardinality
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT country) AS distinct_countries,
    COUNT(DISTINCT marital_status) AS distinct_marital_status,
    COUNT(DISTINCT gender) AS distinct_genders
FROM gold.dim_customers;


-- Product categorical cardinality
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT category_code) AS distinct_category_codes,
    COUNT(DISTINCT category) AS distinct_categories,
    COUNT(DISTINCT subcategory) AS distinct_subcategories,
    COUNT(DISTINCT product_line) AS distinct_product_lines,
    COUNT(DISTINCT maintenance_status) AS distinct_maintenance_status
FROM gold.dim_products;


-- ============================================================
-- 2.3.3 CATEGORICAL DISTRIBUTION ANALYSIS
-- ============================================================

-- Customer gender distribution
SELECT
    gender,
    COUNT(*) AS customer_count,
    SUM(COUNT(*)) OVER () AS total_customers,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS customer_percentage
FROM gold.dim_customers
GROUP BY gender
ORDER BY customer_count DESC;


-- Customer country distribution
SELECT
    country,
    COUNT(*) AS customer_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS customer_percentage
FROM gold.dim_customers
GROUP BY country
ORDER BY customer_count DESC;


-- Customer marital status distribution
SELECT
    marital_status,
    COUNT(*) AS customer_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS customer_percentage
FROM gold.dim_customers
GROUP BY marital_status
ORDER BY customer_count DESC;


-- Product category distribution
SELECT
    category,
    COUNT(*) AS product_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS product_percentage
FROM gold.dim_products
GROUP BY category
ORDER BY product_count DESC;


-- Product subcategory distribution
-- Percentage is calculated against the entire product catalog.
SELECT
    category,
    subcategory,
    COUNT(*) AS product_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS product_percentage
FROM gold.dim_products
GROUP BY category, subcategory
ORDER BY category, product_count DESC;


-- Product line distribution
-- Missing is a display label, not a source data modification.
SELECT
    COALESCE(product_line, 'Missing') AS product_line,
    COUNT(*) AS product_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS product_percentage
FROM gold.dim_products
GROUP BY COALESCE(product_line, 'Missing')
ORDER BY product_count DESC;


-- Product maintenance status distribution
SELECT
    maintenance_status,
    COUNT(*) AS product_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS product_percentage
FROM gold.dim_products
GROUP BY maintenance_status
ORDER BY product_count DESC;


-- ============================================================
-- 2.3.4 DATA CONSISTENCY AND ANOMALY DETECTION
-- ============================================================

-- Customer dimension blank string detection
SELECT
    COUNT(*) FILTER (WHERE TRIM(customer_code) = '') AS blank_customer_code,
    COUNT(*) FILTER (WHERE TRIM(first_name) = '') AS blank_first_name,
    COUNT(*) FILTER (WHERE TRIM(last_name) = '') AS blank_last_name,
    COUNT(*) FILTER (WHERE TRIM(country) = '') AS blank_country,
    COUNT(*) FILTER (WHERE TRIM(marital_status) = '') AS blank_marital_status,
    COUNT(*) FILTER (WHERE TRIM(gender) = '') AS blank_gender
FROM gold.dim_customers;


-- Product dimension blank string detection
SELECT
    COUNT(*) FILTER (WHERE TRIM(product_code) = '') AS blank_product_code,
    COUNT(*) FILTER (WHERE TRIM(product_name) = '') AS blank_product_name,
    COUNT(*) FILTER (WHERE TRIM(category_code) = '') AS blank_category_code,
    COUNT(*) FILTER (WHERE TRIM(category) = '') AS blank_category,
    COUNT(*) FILTER (WHERE TRIM(subcategory) = '') AS blank_subcategory,
    COUNT(*) FILTER (WHERE TRIM(product_line) = '') AS blank_product_line,
    COUNT(*) FILTER (WHERE TRIM(maintenance_status) = '') AS blank_maintenance_status
FROM gold.dim_products;


-- Mapping validation: Category code to subcategory
SELECT
    category_code,
    COUNT(DISTINCT subcategory) AS distinct_subcategories
FROM gold.dim_products
GROUP BY category_code
HAVING COUNT(DISTINCT subcategory) > 1;


-- Mapping validation: Subcategory to category code
SELECT
    subcategory,
    COUNT(DISTINCT category_code) AS distinct_category_codes
FROM gold.dim_products
GROUP BY subcategory
HAVING COUNT(DISTINCT category_code) > 1;


-- Mapping validation: Subcategory to category
SELECT
    subcategory,
    COUNT(DISTINCT category) AS distinct_categories
FROM gold.dim_products
GROUP BY subcategory
HAVING COUNT(DISTINCT category) > 1;


-- ============================================================
-- END OF STEP 2.3: DIMENSION DATA PROFILING
-- ============================================================
