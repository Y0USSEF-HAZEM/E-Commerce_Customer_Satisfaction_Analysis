/*
===============================================================================
Table: silver.orders
Source: bronze.orders
Grain: One row per order (order_id)
Purpose: Load order records into the Silver layer with standardized dates.
===============================================================================
*/

-- Create table if it does not exist
IF OBJECT_ID('silver.orders', 'U') IS NULL
BEGIN
    CREATE TABLE silver.orders (
        order_id VARCHAR(50) NOT NULL,
        customer_id VARCHAR(50) NOT NULL,
        order_status VARCHAR(20) NOT NULL,
        order_purchase_timestamp DATETIME2(0) NOT NULL,
        order_approved_at DATETIME2(0),
        order_delivered_carrier_date DATETIME2(0),
        order_delivered_customer_date DATETIME2(0),
        order_estimated_delivery_date DATE NOT NULL,

        CONSTRAINT PK_silver_orders PRIMARY KEY (order_id)
    );
END;


-- Load data into Silver
TRUNCATE TABLE silver.orders;

;WITH orders AS (
    SELECT
        order_id,
        customer_id,
        UPPER(LEFT(order_status,1))+SUBSTRING(order_status,2,LEN(order_status)) AS order_status,
        order_purchase_timestamp,
        order_approved_at,

        CASE
            WHEN order_delivered_carrier_date < order_approved_at THEN NULL
            WHEN order_delivered_carrier_date > order_delivered_customer_date THEN NULL
            ELSE order_delivered_carrier_date
        END AS order_delivered_carrier_date,

        order_delivered_customer_date,

        CAST(order_estimated_delivery_date AS DATE) AS order_estimated_delivery_date

    FROM bronze.orders
)

INSERT INTO silver.orders (
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
)
SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM orders;