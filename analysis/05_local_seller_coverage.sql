-- =====================================================
-- 05. Analysis: Local Seller Coverage
--
-- Purpose:
-- Measure local seller presence in the priority markets.
--
-- Scope:
-- Delivered orders with valid delivery dates
-- across the four priority markets and SP (benchmark).
--
-- Output:
-- Active local sellers and local seller coverage by state.

-- Key Findings:
-- 1. These markets represent major opportunities
--    to improve overall customer satisfaction.
--
-- 2. Local seller coverage was only 2.0%–12.9%
--    across the priority markets,
--    compared with 76.2% in SP.
-- =====================================================

SELECT
    L.state AS customer_state,
    COUNT(DISTINCT CASE
        WHEN S.state = L.state THEN I.seller_key
    END) AS active_local_sellers,

    CAST(SUM(CASE WHEN S.state = L.state THEN 1 ELSE 0 END) *100.0/ COUNT(*) AS DECIMAL(5,1)
    ) AS [local_seller_coverage_percentage %]
FROM gold.fact_orders O
INNER JOIN gold.dim_customer_location L
    ON O.location_key = L.location_key
INNER JOIN gold.fact_order_items I
    ON O.order_id = I.order_id
INNER JOIN gold.dim_sellers S
    ON I.seller_key = S.seller_key

WHERE O.order_status = 'Delivered'
    AND O.delivery_variance_days IS NOT NULL
    AND L.state IN ('RJ', 'MG', 'BA', 'RS','SP')
GROUP BY L.state
ORDER BY [local_seller_coverage_percentage %];