-- =================================================================
-- Silver Layer — Data Quality Validation
-- =================================================================

-- Purpose:
-- Validate the quality and consistency of the Silver tables after transformation.

-- Scope:
-- Key integrity, value consistency, date validation and row count preservation.

-- Notes:
-- "No Results" indicates that the check passed.
-- Queries with specified expected row counts are used to review
-- known source conditions rather than identify failed checks.

-- =================================================================
-- silver.customers
-- =================================================================

-- Check Row Count
-- Expectation: Equal
SELECT
COUNT(*) AS silver_rows,
(SELECT COUNT(*) FROM bronze.customers) AS bronze_rows
FROM silver.customers

-- Check for Duplicates or Nulls in Primary Key
-- Expectation: No Results
SELECT
customer_id,
COUNT(*) AS count
FROM silver.customers
GROUP BY customer_id
HAVING COUNT(*) > 1
OR customer_id IS NULL

-- Check for unnecessary Spaces
-- Expectation: No Results
SELECT
*
FROM silver.customers
WHERE customer_city != TRIM(customer_city)

-- =================================================================
-- silver.sellers
-- =================================================================

-- Check Row Count
-- Expectation: Equal
SELECT
COUNT(*) AS silver_rows,
(SELECT COUNT(*) FROM bronze.sellers) AS bronze_rows
FROM silver.sellers

-- Check for Duplicates or Nulls in Primary Key
-- Expectation: No Results
SELECT
seller_id,
COUNT(*) AS count
FROM silver.sellers
GROUP BY seller_id
HAVING COUNT(*) > 1
OR seller_id IS NULL

-- Check for unnecessary Spaces
-- Expectation: No Results
SELECT
*
FROM silver.sellers
WHERE seller_city != TRIM(seller_city)

-- =================================================================
-- silver.products
-- =================================================================

-- Check Row Count
-- Expectation: Equal
SELECT
COUNT(*) AS silver_rows,
(SELECT COUNT(*) FROM bronze.products) AS bronze_rows
FROM silver.products

-- Check for Duplicates or Nulls in Primary Key
-- Expectation: No Results
SELECT
product_id,
COUNT(*) AS count
FROM silver.products
GROUP BY product_id
HAVING COUNT(*) > 1
OR product_id IS NULL

-- Check for unnecessary Spaces
-- Expectation: No Results
SELECT
*
FROM silver.products
WHERE product_category_name != TRIM(product_category_name)

-- Check for Negative values
-- Expectation: No Results
SELECT
*
FROM silver.products
WHERE product_weight_g <= 0 OR product_length_cm <= 0 OR product_height_cm <= 0 OR product_width_cm <= 0 

-- =================================================================
-- silver.orders
-- =================================================================

-- Check Row Count
-- Expectation: Equal
SELECT
COUNT(*) AS silver_rows,
(SELECT COUNT(*) FROM bronze.orders) AS bronze_rows
FROM silver.orders

-- Check for Duplicates or Nulls in Primary Key
-- Expectation: No Results
SELECT
order_id,
COUNT(*) AS count
FROM silver.orders
GROUP BY order_id
HAVING COUNT(*) > 1
OR order_id IS NULL

-- Check for Invalid Dates (Purchase Date > Approval Date)
-- Expectation: No Results
SELECT
*
FROM silver.orders
WHERE order_purchase_timestamp > order_approved_at

-- Check for Invalid Dates (Approval Date > Delivered to Carrier Date)
-- Expectation: No Results
SELECT
*
FROM silver.orders
WHERE order_approved_at > order_delivered_carrier_date

-- Check for Invalid Dates (Delivered to Carrier Date > Delivered to Customer Date)
-- Expectation: No Results
SELECT
*
FROM silver.orders
WHERE order_delivered_carrier_date > order_delivered_customer_date

-- Check for Invalid Dates (Purchase Date > Estimated Delivery Date)
-- Expectation: No Results
SELECT
*
FROM silver.orders
WHERE order_estimated_delivery_date < CAST(order_purchase_timestamp AS DATE)

-- =================================================================
-- silver.order_items
-- =================================================================

-- Check Row Count
-- Expectation: Equal
SELECT
COUNT(*) AS silver_rows,
(SELECT COUNT(*) FROM bronze.order_items) AS bronze_rows
FROM silver.order_items

-- Check for Duplicates or Nulls in Composed Key
-- Expectation: No Results
SELECT
order_id,
order_item_id,
COUNT(*) AS count
FROM silver.order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1
OR order_id IS NULL OR order_item_id IS NULL

-- Check for currency values
-- Expectation: No Results
SELECT
*
FROM silver.order_items
WHERE price <= 0 
OR price IS NULL

-- Expectation: No Results
SELECT
*
FROM silver.order_items
WHERE freight_value < 0

-- =================================================================
-- silver.order_reviews
-- =================================================================

-- Check Row Count
-- Expectation: silver 97,621 rows, bronze 99,224 rows
SELECT
COUNT(*) AS silver_rows,
(SELECT COUNT(*) FROM bronze.order_reviews) AS bronze_rows
FROM silver.order_reviews

-- Check for Duplicates or Nulls in Primary Key
-- Expectation: No Results
SELECT
review_id,
COUNT(*) AS count
FROM silver.order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
OR review_id IS NULL

-- Check for review_score Values
-- Expectation: No Results
SELECT
*
FROM silver.order_reviews
WHERE review_score NOT IN(1,2,3,4,5)
OR review_score IS NULL

-- Check for Invalid Dates (Review Creation > Review Answer)
-- Expectation: No Results
SELECT
*
FROM silver.order_reviews
WHERE review_creation_date > review_answer_timestamp
