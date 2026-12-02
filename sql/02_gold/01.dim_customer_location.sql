/*
===============================================================================
View: gold.dim_customer_location
Sources: silver.customers
Grain: One row per customer city and state combination.
Purpose: Provides a numeric location key for geographic analysis.
===============================================================================
*/

CREATE OR ALTER VIEW gold.dim_customer_location AS

SELECT
ROW_NUMBER() OVER(ORDER BY state,city) AS location_key,
city,
state
FROM(
SELECT DISTINCT
	customer_city AS city,
	customer_state AS state
FROM silver.customers)M