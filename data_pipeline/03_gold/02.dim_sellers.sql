/*
===============================================================================
View: gold.dim_sellers
Sources: silver.sellers
Grain: One row per seller.
Purpose: Provides seller attributes for seller-level analysis.
===============================================================================
*/

CREATE OR ALTER VIEW gold.dim_sellers AS

SELECT
	ROW_NUMBER() OVER(ORDER BY seller_id) AS seller_key,
	seller_city AS city,
	seller_state AS state
FROM silver.sellers