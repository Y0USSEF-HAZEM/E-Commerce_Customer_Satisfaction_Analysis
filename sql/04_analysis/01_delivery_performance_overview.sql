-- =====================================================
-- Analysis: Delivery Performance Overview
--
-- Purpose:
-- Compare low-rating rates between
-- On-time/Early and Late delivered orders.
--
-- Scope:
-- Delivered orders with valid delivery dates.
--
-- Output:
-- 1. Analysis Scope
-- 2. Delivery Performance Comparison
--
-- Key Findings:
-- 1. Late orders made up 33% of all low-rated orders,
--    despite their much smaller volume.
--
-- 2. Low ratings were far more common among late orders:
--    62% compared with only 9% for on-time/early orders.
-- =====================================================

-- =====================================================
-- 01. Analysis Scope
-- =====================================================

SELECT
    COUNT(*) AS delivered_orders,
    SUM(CASE
            WHEN delivery_variance_days IS NOT NULL
            THEN 1
        ELSE 0
    END) AS delivered_with_valid_dates,
    SUM(CASE
            WHEN delivery_variance_days IS NULL
            THEN 1
        ELSE 0
    END) AS delivered_with_missing_dates,
    SUM(CASE
            WHEN is_low_rated IS NOT NULL
            THEN 1
        ELSE 0
    END) AS delivered_with_reviews,
    SUM(CASE
            WHEN delivery_variance_days IS NOT NULL
             AND is_low_rated IS NOT NULL
            THEN 1
        ELSE 0
    END) AS eligible_orders
FROM gold.fact_orders
WHERE order_status = 'Delivered';


-- =====================================================
-- 02. Delivery Performance Comparison
-- =====================================================

WITH CTE AS (
SELECT
    is_low_rated,
    CASE
        WHEN delivery_variance_days <= 0
            THEN 'On-time / Early'
        ELSE 'Late'
    END AS performance
FROM gold.fact_orders
WHERE order_status = 'Delivered'
    AND delivery_variance_days IS NOT NULL)

, orders AS (
SELECT
    performance,
    COUNT(*) AS eligible_orders,
    SUM(CASE
        WHEN is_low_rated IS NOT NULL THEN 1
        ELSE 0
    END) AS reviewed_orders,
    SUM(is_low_rated) AS low_rated_orders
FROM CTE
GROUP BY performance
)

SELECT
    performance,
    eligible_orders,
    reviewed_orders,
    low_rated_orders,
    CAST(reviewed_orders*100.0 / NULLIF(eligible_orders,0) AS DECIMAL(3,0))
    AS [review_coverage_percentage %],
    CAST( low_rated_orders*100.0/NULLIF(reviewed_orders,0) AS DECIMAL(3,0))
    AS [low_rating_percentage %],
    CAST(low_rated_orders *100.0 /SUM(low_rated_orders) OVER () AS DECIMAL(3,0))
    AS [share_of_low_rated_orders_percentage %]
FROM orders
ORDER BY eligible_orders DESC;
