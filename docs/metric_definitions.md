# Metric Definitions

This document defines the key metrics and calculation logic used across the SQL analysis files.

## Shared Definitions

| Metric            | Definition                                                                                                                                                                                          |
| ----------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Delivery Variance | Difference in days between the actual and estimated delivery dates. Positive values indicate late delivery; zero indicates delivery on the estimated date; negative values indicate early delivery. |
| Low-Rated Order   | An order with at least one associated review score of 2 or below.                                                                                                                                   |
| Reviewed Order    | An order with at least one associated review record.                                                                                                                                                |
| Review Coverage   | Reviewed orders divided by eligible orders, shown as a percentage.                                                                                                                                  |

## 1. Delivery Performance Overview

Compares low-rating patterns between late and on-time/early delivered orders.

**Classification:**

- **On-time / Early:** Delivery variance is zero or negative.
- **Late:** Delivery variance is positive.

| Metric                    | Calculation                                                     |
| ------------------------- | --------------------------------------------------------------- |
| Eligible Orders           | Delivered orders with valid delivery dates.                     |
| Reviewed Orders           | Eligible orders with review records.                            |
| Low-Rated Orders          | Reviewed orders flagged as low-rated.                           |
| Review Coverage           | Reviewed orders / Eligible orders × 100.                        |
| Low-Rating Rate           | Low-rated orders / Reviewed orders × 100.                       |
| Share of Low-Rated Orders | Each segment's low-rated orders / Total low-rated orders × 100. |

## 2. Delivery Stage Analysis

Analyzes Seller Handling and Carrier Transit durations across delivery-delay segments.

**Delay Segments:**

| Segment         | Delivery Variance |
| --------------- | ----------------- |
| On-time / Early | 0 days or less    |
| 1–3 Days Late   | 1 to 3 days       |
| 4–7 Days Late   | 4 to 7 days       |
| 8+ Days Late    | More than 7 days  |

| Metric                       | Calculation                                                              |
| ---------------------------- | ------------------------------------------------------------------------ |
| Seller Handling Days         | Days between order approval and carrier handoff.                         |
| Carrier Transit Days         | Days between carrier handoff and actual customer delivery.               |
| Total Delivery Days          | Seller Handling Days + Carrier Transit Days.                             |
| Average Seller Handling Days | Average Seller Handling duration across eligible orders in each segment. |
| Average Carrier Transit Days | Average Carrier Transit duration across eligible orders in each segment. |
| Average Delivery Days        | Average total delivery duration across eligible orders in each segment.  |
| Low-Rating Rate              | Low-rated orders / Reviewed orders in each segment × 100.                |

Stage-duration averages include all eligible orders, while low-rating metrics use reviewed orders only.

## 3. Seller Handoff Performance

Examines whether meeting the seller's shipping deadline is associated with differences in customer ratings.

**Scope:** Delivered, reviewed orders with valid delivery dates and recorded carrier handoff dates. The comparison is limited to single-seller orders.

| Metric              | Definition                                                               |
| ------------------- | ------------------------------------------------------------------------ |
| Single-Seller Order | An order associated with exactly one distinct seller.                    |
| Met Deadline        | All items were handed to the carrier by their shipping deadlines.        |
| Missed Deadline     | At least one item was handed to the carrier after its shipping deadline. |
| Low-Rating Rate     | - Low-rated orders / Reviewed orders in each group × 100.                |

The handoff classification is assigned at the order level based on its order items.

## 4. Customer State Prioritization

Compares delivery delays and low-rating exposure across customer states.

**Scope:** Delivered orders with valid delivery dates. Rating metrics use reviewed orders only.

| Metric                    | Calculation                                                                      |
| ------------------------- | -------------------------------------------------------------------------------- |
| Delivered Orders          | Total eligible delivered orders in each state.                                   |
| Late Orders               | Orders with a positive delivery variance.                                        |
| Late Rate                 | Late orders / Delivered orders × 100.                                            |
| Reviewed Orders           | Orders with associated review records.                                           |
| Low-Rated Orders          | Reviewed orders flagged as low-rated.                                            |
| Low-Rating Rate           | Low-rated orders / Reviewed orders × 100.                                        |
| Share of Late Orders      | Late orders in each state / Total late orders across all states × 100.           |
| Share of Low-Rated Orders | Low-rated orders in each state / Total low-rated orders across all states × 100. |
| Total Late Days           | Sum of positive delivery-variance days across late orders in each state.         |
