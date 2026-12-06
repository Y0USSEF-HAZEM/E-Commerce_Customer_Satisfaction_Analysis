/*
===============================================================================
Script: 01_create_bronze_tables.sql
Purpose:
    Creates the Bronze tables required by the source files.

Notes:
    - Run init_database.sql first.
    - Existing Bronze tables are preserved, they are not dropped or recreated.
===============================================================================
*/

USE MarketplaceDB;
GO

-- Ensure the Bronze schema exists
IF SCHEMA_ID('bronze') IS NULL
    EXEC('CREATE SCHEMA bronze');
GO

-- ============================================================================
-- bronze.customers
-- ============================================================================
IF OBJECT_ID('bronze.customers', 'U') IS NULL
BEGIN
    CREATE TABLE bronze.customers (
        customer_id VARCHAR(50) NULL,
        customer_unique_id VARCHAR(50) NULL,
        customer_zip_code_prefix VARCHAR(50) NULL,
        customer_city NVARCHAR(50) NULL,
        customer_state VARCHAR(50) NULL
    );
END;
GO

-- ============================================================================
-- bronze.order_items
-- ============================================================================
IF OBJECT_ID('bronze.order_items', 'U') IS NULL
BEGIN
    CREATE TABLE bronze.order_items (
        order_id VARCHAR(50) NULL,
        order_item_id INT NULL,
        product_id VARCHAR(50) NULL,
        seller_id VARCHAR(50) NULL,
        shipping_limit_date DATETIME2(7) NULL,
        price DECIMAL(18,10) NULL,
        freight_value DECIMAL(18,10) NULL
    );
END;
GO

-- ============================================================================
-- bronze.order_reviews
-- ============================================================================
IF OBJECT_ID('bronze.order_reviews', 'U') IS NULL
BEGIN
    CREATE TABLE bronze.order_reviews (
        review_id VARCHAR(50) NULL,
        order_id VARCHAR(50) NULL,
        review_score TINYINT NULL,
        review_comment_title NVARCHAR(255) NULL,
        review_comment_message NVARCHAR(MAX) NULL,
        review_creation_date DATETIME2(7) NULL,
        review_answer_timestamp DATETIME2(7) NULL
    );
END;
GO

-- Keep the existing table but widen its text columns when needed.
IF COL_LENGTH('bronze.order_reviews', 'review_comment_title') < 510
    ALTER TABLE bronze.order_reviews
    ALTER COLUMN review_comment_title NVARCHAR(255) NULL;
GO

IF COL_LENGTH('bronze.order_reviews', 'review_comment_message') <> -1
    ALTER TABLE bronze.order_reviews
    ALTER COLUMN review_comment_message NVARCHAR(MAX) NULL;
GO

-- ============================================================================
-- bronze.orders
-- ============================================================================
IF OBJECT_ID('bronze.orders', 'U') IS NULL
BEGIN
    CREATE TABLE bronze.orders (
        order_id VARCHAR(50) NULL,
        customer_id VARCHAR(50) NULL,
        order_status VARCHAR(50) NULL,
        order_purchase_timestamp DATETIME2(7) NULL,
        order_approved_at DATETIME2(7) NULL,
        order_delivered_carrier_date DATETIME2(7) NULL,
        order_delivered_customer_date DATETIME2(7) NULL,
        order_estimated_delivery_date DATETIME2(7) NULL
    );
END;
GO