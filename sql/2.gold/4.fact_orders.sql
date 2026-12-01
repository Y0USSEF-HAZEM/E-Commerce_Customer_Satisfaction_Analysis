/*
===============================================================================
View: gold.fact_orders
Sources: silver.orders, silver.order_reviews, silver.order_items,
         silver.customers, gold.dim_customer_location
Grain: One row per order (order_id).
Purpose: Combines order, delivery, review, and order-item summary data
         for customer experience and order economics analysis.
===============================================================================
*/

CREATE OR ALTER VIEW gold.fact_orders AS

WITH review_cte AS (
SELECT
    order_id,
    COUNT(*) AS review_count,
    ROUND(AVG(CAST(review_score AS DECIMAL(10,2))), 2) AS avg_review_score,
    MIN(review_score) AS min_review_score,
    MAX(review_score) AS max_review_score,
    MAX(CASE
            WHEN review_score <= 2 THEN 1
            ELSE 0
        END) AS is_low_rated,
    STRING_AGG(
        CAST(NULLIF(LTRIM(RTRIM(review_comment_title)), '') AS NVARCHAR(MAX)), N' | ' ) AS review
FROM silver.order_reviews
GROUP BY order_id)

,order_items_cte AS (
SELECT
    order_id,
    COUNT(*) AS item_count,
    SUM(price) AS product_value,
    SUM(freight_value) AS freight_value
FROM silver.order_items
GROUP BY order_id)

SELECT
    O.order_id,
    L.location_key,
    O.order_status,
    O.order_purchase_timestamp AS order_purchase_date,
    O.order_approved_at AS order_approved_date,
    O.order_delivered_carrier_date AS order_carrier_date,
    O.order_estimated_delivery_date AS estimated_delivery_date,
    O.order_delivered_customer_date AS actual_delivery_date,
    DATEDIFF(DAY, O.order_estimated_delivery_date, O.order_delivered_customer_date) AS delivery_variance_days,
    R.review_count,
    CAST(R.avg_review_score AS INT) AS avg_review_score,
    R.min_review_score,
    R.max_review_score,
    R.is_low_rated,
    R.review,
    I.item_count,
    CAST(ROUND(CASE
        WHEN YEAR(O.order_purchase_timestamp) = 2016 THEN I.product_value/3.25
        WHEN YEAR(O.order_purchase_timestamp) = 2017 THEN I.product_value/3.20
        WHEN YEAR(O.order_purchase_timestamp) = 2018 THEN I.product_value/3.61
    END,2) AS DECIMAL(18, 2)) AS product_value,
    CAST(ROUND(CASE
        WHEN YEAR(O.order_purchase_timestamp) = 2016 THEN I.freight_value/3.25
        WHEN YEAR(O.order_purchase_timestamp) = 2017 THEN I.freight_value/3.20
        WHEN YEAR(O.order_purchase_timestamp) = 2018 THEN I.freight_value/3.61
    END,2) AS DECIMAL(18, 2)) AS freight_value
FROM silver.orders O
LEFT JOIN review_cte R
ON O.order_id = R.order_id
LEFT JOIN order_items_cte I
ON O.order_id = I.order_id
LEFT JOIN silver.customers C
ON O.customer_id = C.customer_id
LEFT JOIN gold.dim_customer_location L
ON C.customer_city = L.city
AND C.customer_state = L.state