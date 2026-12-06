-- =====================================================
-- Analysis: Customer State Prioritization
--
-- Purpose:
-- Compare delivery delays and low-rating patterns
-- across states to identify operational priorities.
--
-- Scope:
-- Delivered orders with valid delivery dates.
-- Rating metrics are calculated using reviewed orders.
--
-- Output:
-- State-level delivery performance and customer ratings.
--
-- Key Findings:
-- 1. Just 5 of 27 states (RJ, SP, BA, MG and RS)
--    accounted for 70% of late orders
--    and 74% of low-rated orders.
--
-- 2. SP had the most late and low-rated orders
--    (1,820 and 4,227), while RJ recorded
--    the most accumulated late days (20,216).
--
-- 3. SP averaged 8.3 late days per order, providing
--    a benchmark for improvement in RJ, BA and RS.
-- =====================================================

SELECT
    L.state AS customer_state,
    COUNT(*) AS delivered_orders,
    SUM(CASE
        WHEN O.delivery_variance_days > 0 THEN 1
        ELSE 0
    END) AS late_orders,

    CAST(SUM(CASE WHEN O.delivery_variance_days > 0 THEN 1.0 ELSE 0 END)* 100.0 / COUNT(*) AS DECIMAL(3,0)) AS [late_percentage %],
    SUM(CASE
        WHEN O.is_low_rated IS NOT NULL THEN 1
        ELSE 0
    END) AS reviewed_orders,

    SUM(CASE
        WHEN O.is_low_rated = 1 THEN 1
        ELSE 0
    END) AS low_rated_orders,

    CAST(
        SUM(CASE WHEN O.is_low_rated = 1 THEN 1.0 ELSE 0 END)*100.0
        / NULLIF(SUM(CASE WHEN O.is_low_rated IS NOT NULL THEN 1 ELSE 0 END), 0)
        AS DECIMAL(3,0)
    ) AS [low_rating_percentage %],

    CAST(
    SUM(CASE WHEN O.is_low_rated = 1 THEN 1 ELSE 0 END) * 100.0
    / SUM(SUM(CASE WHEN O.is_low_rated = 1 THEN 1 ELSE 0 END)) OVER()
    AS DECIMAL(4,1)
    ) AS [share_of_low_rated_orders %],
    CAST(
        SUM(CASE WHEN O.delivery_variance_days > 0 THEN 1 ELSE 0 END) * 100.0
        / SUM(SUM(CASE WHEN O.delivery_variance_days > 0 THEN 1 ELSE 0 END)) OVER()
        AS DECIMAL(4,1)
    ) AS [share_of_late_orders %],
    SUM(CASE
        WHEN O.delivery_variance_days > 0 THEN O.delivery_variance_days
        ELSE 0
    END) AS total_late_days,

    CAST(1.0*SUM(
    CASE
        WHEN O.delivery_variance_days > 0 THEN O.delivery_variance_days
        ELSE 0
    END) /
    NULLIF(SUM(CASE
        WHEN O.delivery_variance_days > 0 THEN 1
        ELSE 0
    END), 0) AS DECIMAL(4,1)) AS avg_late_days_per_order
FROM gold.fact_orders O
LEFT JOIN gold.dim_customer_location L
    ON O.location_key = L.location_key
WHERE O.order_status = 'Delivered'
    AND O.delivery_variance_days IS NOT NULL
GROUP BY L.state
ORDER BY total_late_days DESC, low_rated_orders DESC;