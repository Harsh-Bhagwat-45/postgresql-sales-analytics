
-- ============================================================
-- PHASE 02: DATA UNDERSTANDING & PROFILING
-- Steps 2.4 and 2.5: Date and Numerical Data Profiling
-- ============================================================


-- ============================================================
-- STEP 2.4: DATE & TIME PROFILING
-- ============================================================


-- 2.4.1 Date Range and Data Coverage
-- ------------------------------------------------------------

-- Identify the available sales period

SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    MAX(order_date) - MIN(order_date) AS duration_days
FROM gold.fact_sales;


-- Understand year-wise sales data coverage

SELECT
    EXTRACT(YEAR FROM order_date) AS year,
    COUNT(*) AS sales_records,
    COUNT(DISTINCT order_number) AS distinct_orders
FROM gold.fact_sales
GROUP BY year
ORDER BY year;


-- Identify shipping and due date ranges

SELECT
    'ship_date' AS column_name,
    MIN(ship_date) AS first_date,
    MAX(ship_date) AS last_date,
    MAX(ship_date) - MIN(ship_date) AS duration_days
FROM gold.fact_sales

UNION ALL

SELECT
    'due_date',
    MIN(due_date),
    MAX(due_date),
    MAX(due_date) - MIN(due_date)
FROM gold.fact_sales;


-- 2.4.2 Missing Date Analysis
-- ------------------------------------------------------------

-- Identify sales records with missing order dates

SELECT *
FROM gold.fact_sales
WHERE order_date IS NULL;


-- Investigation: Check whether other sales lines
-- of affected orders contain valid order dates

SELECT *
FROM gold.fact_sales
WHERE order_number IN ('SO64339', 'SO65340');


-- Identify missing shipping and due dates

SELECT *
FROM gold.fact_sales
WHERE ship_date IS NULL
   OR due_date IS NULL;


-- 2.4.3 Sales Date Consistency Validation
-- ------------------------------------------------------------

-- Identify records outside the expected date sequence

SELECT *
FROM gold.fact_sales
WHERE order_date > ship_date
   OR ship_date > due_date
   OR order_date > due_date;


-- Validate order-to-ship duration

SELECT
    ship_date - order_date AS shipping_duration_days,
    COUNT(*) AS sales_records
FROM gold.fact_sales
GROUP BY shipping_duration_days
ORDER BY shipping_duration_days;


-- Validate ship-to-due duration

SELECT
    due_date - ship_date AS ship_to_due_days,
    COUNT(*) AS sales_records
FROM gold.fact_sales
GROUP BY ship_to_due_days
ORDER BY ship_to_due_days;


-- 2.4.4 Dimension Date Profiling
-- ------------------------------------------------------------

-- Identify customer birth and creation date ranges

SELECT
    MIN(birth_date) AS earliest_birth_date,
    MAX(birth_date) AS latest_birth_date,
    MIN(customer_create_date) AS earliest_creation_date,
    MAX(customer_create_date) AS latest_creation_date
FROM gold.dim_customers;


-- Identify current product version start date range

SELECT
    MIN(product_start_date) AS earliest_product_date,
    MAX(product_start_date) AS latest_product_date
FROM gold.dim_products;


-- Investigation: Historical product date mismatch

-- Identify sales before the recorded product start date

SELECT
    COUNT(*) AS sales_before_product_start_date
FROM gold.fact_sales AS f
JOIN gold.dim_products AS p
    ON f.product_key = p.product_key
WHERE f.order_date < p.product_start_date;


-- Select one affected product for investigation

SELECT
    p.product_key,
    p.product_code,
    p.product_name,
    p.product_start_date,
    MIN(f.order_date) AS earliest_affected_order_date
FROM gold.fact_sales AS f
JOIN gold.dim_products AS p
    ON f.product_key = p.product_key
WHERE f.order_date < p.product_start_date
GROUP BY
    p.product_key,
    p.product_code,
    p.product_name,
    p.product_start_date
ORDER BY p.product_key
LIMIT 1;


-- Inspect historical versions of the selected product

SELECT
    product_id,
    product_code,
    product_name,
    product_start_date,
    product_end_date
FROM silver.crm_product_master
WHERE product_code = 'HL-U509-R'
ORDER BY product_start_date;


-- ============================================================
-- END OF STEP 2.4
-- ============================================================



-- ============================================================
-- STEP 2.5: NUMERICAL DATA PROFILING
-- ============================================================


-- 2.5.1 Numerical Summary
-- ------------------------------------------------------------

SELECT
    'sales_amount' AS measure,
    MIN(sales_amount) AS min_value,
    MAX(sales_amount) AS max_value,
    ROUND(AVG(sales_amount), 2) AS avg_value
FROM gold.fact_sales

UNION ALL

SELECT
    'quantity',
    MIN(quantity),
    MAX(quantity),
    ROUND(AVG(quantity), 2)
FROM gold.fact_sales

UNION ALL

SELECT
    'unit_price',
    MIN(unit_price),
    MAX(unit_price),
    ROUND(AVG(unit_price), 2)
FROM gold.fact_sales

UNION ALL

SELECT
    'current_product_cost',
    MIN(current_product_cost),
    MAX(current_product_cost),
    ROUND(AVG(current_product_cost), 2)
FROM gold.dim_products;


-- 2.5.2 Numerical Data Completeness
-- ------------------------------------------------------------

SELECT
    COUNT(*) AS total_records,
    COUNT(*) - COUNT(sales_amount) AS null_sales_amount,
    COUNT(*) - COUNT(quantity) AS null_quantity,
    COUNT(*) - COUNT(unit_price) AS null_unit_price
FROM gold.fact_sales;


-- 2.5.3 Calculation Consistency Validation
-- ------------------------------------------------------------

-- Identify sales records with inconsistent revenue calculations

SELECT *
FROM gold.fact_sales
WHERE sales_amount != quantity * unit_price;


-- ============================================================
-- END OF STEP 2.5
-- ============================================================
