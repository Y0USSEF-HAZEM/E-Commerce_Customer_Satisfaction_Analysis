/*
===============================================================================
View: gold.fact_order_items
Sources: silver.order_items, silver.orders, silver.customers,
         silver.products, silver.sellers, gold.dim_customer_location
Grain: One row per order item (order_id, order_item_id).
Purpose: Provides item-level product, seller, location, pricing, and
         shipping details for detailed analysis.
===============================================================================
*/

CREATE OR ALTER VIEW gold.fact_order_items AS

WITH product_key_map AS (
SELECT
    product_id,
    ROW_NUMBER() OVER(ORDER BY product_id) AS product_key
FROM silver.products
)

, seller_key_map AS (
SELECT
    seller_id,
    ROW_NUMBER() OVER(ORDER BY seller_id) AS seller_key
FROM silver.sellers
)

SELECT
    I.order_id,
    I.order_item_id,
    L.location_key,
    P.product_key,
    S.seller_key,
    I.shipping_limit_date,
    I.price AS item_price,
    I.freight_value AS item_freight_value,
    I.price + I.freight_value AS line_total
FROM silver.order_items I
LEFT JOIN silver.orders O
ON I.order_id = O.order_id
LEFT JOIN silver.customers C
ON O.customer_id = C.customer_id
LEFT JOIN gold.dim_customer_location L
ON C.customer_city = L.city
AND C.customer_state = L.state
LEFT JOIN product_key_map P
ON I.product_id = P.product_id
LEFT JOIN seller_key_map S
ON I.seller_id = S.seller_id