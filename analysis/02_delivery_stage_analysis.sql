-- =====================================================
-- Analysis: Delivery Stage Analysis
--
-- Purpose:
-- Compare Seller Handling and Carrier Transit times
-- across delay segments to identify which stage
-- shows the greatest increase.
--
-- Scope:
-- Delivered orders with valid approval, carrier handoff,
-- and actual delivery dates.
-- Customer rating metrics use reviewed orders only.
--
-- Output:
-- Delivery-stage durations and customer rating
-- comparison across delay segments.
--
-- Key Findings:
-- 1. Low-rating rates increased with delay severity,
--    reaching 79% for orders 8+ days late.
--
-- 2. Carrier Transit increased from 8 to 38 days,
--    compared with just 3 to 6 days for Seller Handling.
-- =====================================================    

WITH eligible_orders AS(
SELECT
    CASE
        WHEN delivery_variance_days <= 0 THEN 'On-Time / Early'
        WHEN delivery_variance_days <= 3 THEN '1-3 days Late'
        WHEN delivery_variance_days <= 7 THEN '4-7 days Late'
        ELSE '8+ days Late'
    END AS delay_segment,
    DATEDIFF(DAY,order_approved_date,order_carrier_date) AS seller_handling_days,
    DATEDIFF(DAY,order_carrier_date,actual_delivery_date) AS carrier_transit_days,
    is_low_rated
FROM gold.fact_orders
WHERE order_status = 'Delivered'
    AND delivery_variance_days IS NOT NULL
    AND order_approved_date IS NOT NULL
    AND order_carrier_date IS NOT NULL
    )

SELECT
    delay_segment,
    COUNT(*) AS eligible_orders,
    SUM(CASE
            WHEN is_low_rated IS NOT NULL THEN 1
            ELSE 0
        END) AS reviewed_orders,
    SUM(is_low_rated) AS low_rated_orders,

    CAST(SUM(is_low_rated)*100.0/NULLIF(SUM(CASE WHEN is_low_rated IS NOT NULL THEN 1 ELSE 0 END), 0) AS DECIMAL(3,0)
    ) AS [low_rating_percentage %],

    CAST(AVG(seller_handling_days*1.00) AS DECIMAL(3,0))
    AS avg_seller_handling_days,

    CAST(AVG(carrier_transit_days*1.0) AS DECIMAL(3,0))
    AS avg_carrier_transit_days,

    CAST(AVG((seller_handling_days + carrier_transit_days)*1.0) AS DECIMAL(3,0))
    AS avg_delivery_days -- from Approval to Actual delivery
FROM eligible_orders
GROUP BY delay_segment
ORDER BY avg_delivery_days ASC
