/*
===============================================================================
View: gold.dim_products
Sources: silver.products
Grain: One row per product.
Purpose: Provides product attributes  product-level analysis.
===============================================================================
*/

CREATE OR ALTER VIEW gold.dim_products AS

SELECT
    ROW_NUMBER() OVER(ORDER BY product_id) AS product_key,
    product_category_name AS category,
	product_weight_g AS weight_in_gram
FROM silver.products
