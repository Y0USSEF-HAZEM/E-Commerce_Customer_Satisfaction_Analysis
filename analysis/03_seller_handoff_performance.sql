-- =====================================================
-- Analysis: Seller Handoff Performance
--
-- Purpose:
-- Compare low-rating rates between orders that met
-- or missed seller handoff deadlines across delay segments.
--
-- Scope:
-- Delivered, reviewed orders with valid delivery dates
-- and recorded carrier handoff dates.
-- Handoff comparison is limited to single-seller orders.
--
-- Output:
-- 1. Analysis Scope
-- 2. Handoff Performance Comparison
--
-- Key Findings:
-- 1. Orders that missed seller handoff deadlines had higher
--    low-rating rates across every delay group.
--
-- 2. The gap was largest among on-time/early orders
--    and much smaller within late-delivery groups.
-- =====================================================

-- =====================================================
-- 01. Analysis Scope
-- =====================================================

WITH order_sellers_count AS(

SELECT
    order_id,
    COUNT(DISTINCT seller_key) AS seller_count
FROM gold.fact_order_items
GROUP BY order_id
)

, eligible_orders AS(
SELECT
    O.order_id,
    S.seller_count
FROM gold.fact_orders O
INNER JOIN order_sellers_count S
    ON O.order_id = S.order_id
WHERE O.order_status = 'Delivered'
    AND O.delivery_variance_days IS NOT NULL
    AND O.order_carrier_date IS NOT NULL
    AND O.is_low_rated IS NOT NULL)

SELECT
    COUNT(*) AS eligible_orders,
    SUM(CASE
        WHEN seller_count = 1 THEN 1
        ELSE 0
    END) AS single_seller_orders,
    SUM(CASE
        WHEN seller_count > 1 THEN 1
        ELSE 0
    END) AS [multi_seller_orders (excluded)]
FROM eligible_orders;


-- =====================================================
-- 02. Handoff Performance Comparison
-- =====================================================

WITH single_seller_orders AS(
SELECT
    order_id
FROM gold.fact_order_items
GROUP BY order_id
HAVING COUNT(DISTINCT seller_key) = 1)

, handoff_status AS(
SELECT
    S.order_id,
    O.is_low_rated,
    CASE
        WHEN O.delivery_variance_days <= 0 THEN 'On-Time / Early'
        WHEN O.delivery_variance_days <= 3 THEN '1-3 days Late'
        WHEN O.delivery_variance_days <= 7 THEN '4-7 days Late'
        ELSE '8+ days Late'
    END AS delay_segment,

    CASE
        WHEN SUM(CASE WHEN I.shipping_limit_date < O.order_carrier_date THEN 1 ELSE 0 END) > 0
            THEN 'Missed_Deadline'
        ELSE 'Met_Deadline'
    END AS handoff_status
FROM single_seller_orders S
INNER JOIN gold.fact_orders O
    ON S.order_id = O.order_id
INNER JOIN gold.fact_order_items I
    ON S.order_id = I.order_id
WHERE O.order_status = 'Delivered'
    AND O.delivery_variance_days IS NOT NULL
    AND O.order_carrier_date IS NOT NULL
    AND O.is_low_rated IS NOT NULL
GROUP BY S.order_id,O.is_low_rated,
    CASE
        WHEN O.delivery_variance_days <= 0 THEN 'On-Time / Early'
        WHEN O.delivery_variance_days <= 3 THEN '1-3 days Late'
        WHEN O.delivery_variance_days <= 7 THEN '4-7 days Late'
        ELSE '8+ days Late'
    END)

SELECT
    delay_segment,
    handoff_status,
    COUNT(*) AS reviewed_orders,
    SUM(is_low_rated) AS low_rated_orders,
    CAST(SUM(is_low_rated)*100.0/NULLIF(COUNT(*),0) AS DECIMAL(3,0))
    AS [low_rating_rate_percentage %]
FROM handoff_status
GROUP BY delay_segment,handoff_status
ORDER BY [low_rating_rate_percentage %];
