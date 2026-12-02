
/*
===============================================================================
Table: silver.order_items
Source: bronze.order_items
Grain: One row per order item (order_id, order_item_id).
Purpose: Load order-item details, including product, seller,
    pricing and shipping attributes into the Silver layer.
===============================================================================
*/

-- Create table if it does not exist
IF OBJECT_ID('silver.order_items', 'U') IS NULL
BEGIN
    CREATE TABLE silver.order_items (
        order_id VARCHAR(50) NOT NULL,
        order_item_id INT NOT NULL,
        product_id VARCHAR(50) NOT NULL,
        seller_id VARCHAR(50) NOT NULL,
        shipping_limit_date DATETIME2(0) NOT NULL,
        price DECIMAL(18,2) NOT NULL,
        freight_value DECIMAL(18,2) NOT NULL,

        CONSTRAINT PK_silver_order_items
            PRIMARY KEY CLUSTERED (order_id, order_item_id)
    );
END;
GO


-- Load data into Silver
TRUNCATE TABLE silver.order_items;

INSERT INTO silver.order_items (
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value   
)
SELECT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
FROM bronze.order_items;
GO
