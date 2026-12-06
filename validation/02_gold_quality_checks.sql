-- =================================================================
-- Gold Layer — Data Quality Validation
-- =================================================================

-- Purpose:
-- Validate the structure and integrity of the Gold views.

-- Scope:
-- Row counts, grain validation, key integrity and calculation consistency.

-- Notes:
-- "No Results" indicates that a check passed.

-- =================================================================
-- dim_products
-- =================================================================

-- Check Row Count
-- Expectation: Equal
SELECT
	COUNT(*) AS gold_count,
	(SELECT COUNT(*) FROM silver.products) AS silver_count
FROM gold.dim_products

-- Check for Duplicates or Nulls in Primary Key
-- Expectation: No Results
SELECT
product_key,
COUNT(*) AS count
FROM gold.dim_products
GROUP BY product_key
HAVING COUNT(*) > 1
OR product_key IS NULL

-- =================================================================
-- dim_sellers
-- =================================================================

-- Check Row Count
-- Expectation: Equal
SELECT
	COUNT(*) AS gold_count,
	(SELECT COUNT(*) FROM silver.sellers) AS silver_count
FROM gold.dim_sellers

-- Check for Duplicates or Nulls in Primary Key
-- Expectation: No Results
SELECT
seller_key,
COUNT(*) AS count
FROM gold.dim_sellers
GROUP BY seller_key
HAVING COUNT(*) > 1
OR seller_key IS NULL

-- =================================================================
-- dim_customer_location
-- =================================================================

-- Check for Duplicates or Nulls in Primary Key
-- Expectation: No Results
SELECT
    location_key,
    COUNT(*) AS count
FROM gold.dim_customer_location
GROUP BY location_key
HAVING COUNT(*) > 1
	OR location_key IS NULL

-- Check for Duplicate records
-- Expectation: No Results
SELECT
    city,
    state,
    COUNT(*) AS count
FROM gold.dim_customer_location
GROUP BY city, state
HAVING COUNT(*) > 1

-- Check Row Count against the distinct state-city valuse
-- Expectation: Equal
SELECT
	COUNT(*) AS gold_count,
	(SELECT COUNT(*) FROM(SELECT DISTINCT customer_city,customer_state FROM silver.customers)M) AS silver_count
FROM gold.dim_customer_location

-- =================================================================
-- fact_orders
-- =================================================================

-- Check Row Count
-- Expectation: Equal
SELECT
	COUNT(*) AS gold_count,
	(SELECT COUNT(*) FROM silver.orders) AS silver_count
FROM gold.fact_orders

-- Check for Duplicates or Nulls in Primary Key
-- Expectation: No Results
SELECT
	order_id,
	COUNT(*) AS count
FROM gold.fact_orders
GROUP BY order_id
HAVING COUNT(*) > 1
	OR order_id IS NULL

-- Check for Foreign Key quality
-- Expectation: No Results
SELECT
	O.order_id,
	O.location_key
FROM gold.fact_orders O
LEFT JOIN gold.dim_customer_location L
	ON O.location_key = L.location_key
WHERE L.location_key IS NULL

-- =================================================================
-- fact_order_items
-- =================================================================

-- Check Row Count
-- Expectation: Equal
SELECT
	COUNT(*) AS gold_count,
	(SELECT COUNT(*) FROM silver.order_items) AS silver_count
FROM gold.fact_order_items

-- Check for Duplicates or Nulls in Composite Key
-- Expectation: No Results
SELECT
	order_id,
	order_item_id,
	COUNT(*) AS count
FROM gold.fact_order_items
GROUP BY order_id,order_item_id
HAVING COUNT(*) > 1
	OR order_id IS NULL
	OR order_item_id IS NULL

-- Check for Foreign Keys quality
-- Expectation: No Results

-- Location Key
SELECT
    I.order_id,
    I.order_item_id,
    I.location_key
FROM gold.fact_order_items I
LEFT JOIN gold.dim_customer_location L
    ON I.location_key = L.location_key
WHERE L.location_key IS NULL


-- Product Key
SELECT
    I.order_id,
    I.order_item_id,
    I.product_key
FROM gold.fact_order_items I
LEFT JOIN gold.dim_products P
    ON I.product_key = P.product_key
WHERE P.product_key IS NULL


-- Seller Key
SELECT
    I.order_id,
    I.order_item_id,
    I.seller_key
FROM gold.fact_order_items I
LEFT JOIN gold.dim_sellers S
    ON I.seller_key = S.seller_key
WHERE S.seller_key IS NULL

-- Check line_total quality
-- Allow a difference of up to 0.01 due to rounding.
-- Expectation: No Results
SELECT *
FROM gold.fact_order_items
WHERE ABS(line_total - (item_price + item_freight_value)) > 0.01;