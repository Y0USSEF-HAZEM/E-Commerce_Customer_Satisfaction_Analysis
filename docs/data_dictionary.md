# Data Dictionary

## Overview

This document describes the Gold layer views and columns used in the project's analytical model.

The Gold layer contains three dimension views and two fact views.

## Dimension Views

### 1. `gold.dim_customer_location`

Contains distinct customer city and state combinations, used to associate orders with customer locations.

| Column         | Data Type | Description                                            |
| -------------- | --------- | ------------------------------------------------------ |
| `location_key` | BIGINT    | identifier for each unique city and state combination. |
| `city`         | NVARCHAR  | Customer city name.                                    |
| `state`        | VARCHAR   | Customer state name.                                   |

### 2. `gold.dim_products`

Contains product attributes to be used for product-level analysis.

| Column           | Data Type | Description                  |
| ---------------- | --------- | ---------------------------- |
| `product_key`    | BIGINT    | identifier for each product. |
| `category`       | VARCHAR   | Product category.            |
| `weight_in_gram` | INT       | Products weight in gram.     |

### 3. `gold.dim_sellers`

Contains seller location attributes to be used for seller-level analysis.

| Column       | Data Type | Description                 |
| ------------ | --------- | --------------------------- |
| `seller_key` | BIGINT    | identifier for each seller. |
| `city`       | NVARCHAR  | Seller city name.           |
| `state`      | VARCHAR   | Seller state name.          |

## Fact Views

### 4. `gold.fact_orders`

Contains order-level information, including delivery performance, customer reviews, and aggregated order values.

| Column                    | Data Type | Description                                                                                                                         |
| ------------------------- | --------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `order_id`                | VARCHAR   | Unique order identifier.                                                                                                            |
| `location_key`            | BIGINT    | Reference to the customer's location in `dim_customer_location`.                                                                    |
| `order_status`            | VARCHAR   | Current order status.                                                                                                               |
| `order_purchase_date`     | DATETIME2 | Date and time when the order was placed.                                                                                            |
| `order_approved_date`     | DATETIME2 | Date and time when the order was approved.                                                                                          |
| `order_carrier_date`      | DATETIME2 | Date and time when the order was handed over to the carrier.                                                                        |
| `estimated_delivery_date` | DATE      | Expected customer delivery date.                                                                                                    |
| `actual_delivery_date`    | DATETIME2 | Actual customer delivery date.                                                                                                      |
| `delivery_variance_days`  | INT       | Difference in days between actual and estimated delivery. Positive values are late delivery and negative values are early delivery. |
| `review_count`            | INT       | Number of reviews associated with the order.                                                                                        |
| `avg_review_score`        | INT       | Average review score associated with the order.                                                                                     |
| `min_review_score`        | TINYINT   | Lowest review score associated with the order.                                                                                      |
| `max_review_score`        | TINYINT   | Highest review score associated with the order.                                                                                     |
| `is_low_rated`            | INT       | Flag set to 1 when at least one associated review has a score of 2 or below.                                                        |
| `review`                  | NVARCHAR  | Concatenated review titles associated with the order.                                                                               |
| `item_count`              | INT       | Number of order items associated with the order.                                                                                    |
| `product_value`           | DECIMAL   | Total product value for the order.                                                                                                  |
| `freight_value`           | DECIMAL   | Total freight value for the order.                                                                                                  |

### 5. `gold.fact_order_items`

Contains order item-level information, including product, seller, pricing, and shipping details.

| Column                | Data Type | Description                                                                  |
| --------------------- | --------- | ---------------------------------------------------------------------------- |
| `order_id`            | VARCHAR   | Reference to the associated order.                                           |
| `order_item_id`       | INT       | Item sequence identifier within the order.                                   |
| `location_key`        | BIGINT    | Reference to the customer's location in `dim_customer_location`.             |
| `product_key`         | BIGINT    | Reference to the product in `dim_products`.                                  |
| `seller_key`          | BIGINT    | Reference to the seller in `dim_sellers`.                                    |
| `shipping_limit_date` | DATETIME2 | Deadline by which the seller is expected to hand the item over for shipping. |
| `item_price`          | DECIMAL   | Product price.                                                               |
| `item_freight_value`  | DECIMAL   | Freight charge for the item.                                                 |
| `line_total`          | DECIMAL   | Combined product price and freight charge.                                   |

## Currency Conversion

BRL values are converted to USD using average monthly exchange rates for each year in the data range.

| Year | Coverage             | Exchange Rate (BRL per USD) |
| ---- | -------------------- | --------------------------: |
| 2016 | September – December |                        3.25 |
| 2017 | January – December   |                        3.20 |
| 2018 | January – October    |                        3.61 |

Source: [X-Rates](https://www.x-rates.com/average/)
