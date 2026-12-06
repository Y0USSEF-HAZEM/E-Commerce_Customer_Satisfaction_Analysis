/*
===============================================================================
Script: 00_load_silver.sql
Script Purpose:
    Creates the Silver tables and loads cleaned and transformed data
    from the Bronze layer.

Actions Performed:
    - Creates Silver tables if they do not exist.
    - Truncates existing Silver data.
    - Loads transformed data from Bronze into Silver.

Note:
    Bronze tables and the Silver schema must already exist.
===============================================================================
*/

-- =================================================================
-- silver.customers
-- =================================================================

IF OBJECT_ID('silver.customers', 'U') IS NULL
BEGIN
    CREATE TABLE silver.customers (
        customer_id VARCHAR(50) NOT NULL,
        customer_unique_id VARCHAR(50) NOT NULL,
        customer_zip_code_prefix VARCHAR(5),
        customer_city NVARCHAR(50),
        customer_state VARCHAR(2),

        CONSTRAINT PK_silver_customers
            PRIMARY KEY CLUSTERED (customer_id)
    );
END;
GO


-- Load data into Silver
TRUNCATE TABLE silver.customers;

INSERT INTO silver.customers (
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
)
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    UPPER(LEFT(customer_city,1))+SUBSTRING(customer_city,2,LEN(customer_city)) AS customer_city,
    customer_state
FROM bronze.customers;
GO
-- =================================================================
-- silver.sellers
-- =================================================================

IF OBJECT_ID('silver.sellers', 'U') IS NULL
BEGIN
    CREATE TABLE silver.sellers (
        seller_id VARCHAR(50) NOT NULL,
        seller_zip_code_prefix VARCHAR(5),
        seller_city NVARCHAR(100),
        seller_state VARCHAR(2),

        CONSTRAINT PK_silver_sellers
            PRIMARY KEY CLUSTERED (seller_id)
    );
END;
GO

TRUNCATE TABLE silver.sellers;
GO

WITH CTE AS (
    SELECT
        seller_id,
        seller_zip_code_prefix,
        REPLACE(TRIM(
        CASE
            WHEN seller_city = 'vendas@creditparts.com.br' THEN 'maringa'
            WHEN seller_city = '04482255' THEN 'sao paulo'
            WHEN seller_city = 'novo hamburgo, rio grande do sul, brasil' THEN 'novo hamburgo'
            WHEN seller_city = 'rio de janeiro, rio de janeiro, brasil' THEN 'rio de janeiro'
            WHEN seller_city = 'sao miguel d''oeste' THEN 'sao miguel do oeste'
            WHEN seller_city = 'angra dos reis rj' THEN 'angra dos reis'
            WHEN seller_city = 'brasilia df' THEN 'brasilia'
            WHEN seller_city = 'aguas claras df' THEN 'aguas claras'
            WHEN seller_city IN ('santa barbara d´oeste','santa barbara d''oeste') THEN 'santa barbara d oeste'
            WHEN seller_city = 'ao bernardo do campo' THEN 'sao bernardo do campo'
            WHEN seller_city = 'balenario camboriu' THEN 'balneario camboriu'
            WHEN seller_city = 'belo horizont' THEN 'belo horizonte'
            WHEN seller_city = 'cascavael' THEN 'cascavel'
            WHEN seller_city = 'floranopolis' THEN 'florianopolis'
            WHEN seller_city = 'garulhos' THEN 'guarulhos'
            WHEN seller_city = 'juzeiro do norte' THEN 'juazeiro do norte'
            WHEN seller_city = 'mogi das cruses' THEN 'mogi das cruzes'
            WHEN seller_city = 'paincandu' THEN 'paicandu'
            WHEN seller_city = 'sando andre' THEN 'santo andre'
            WHEN seller_city = 'sao bernardo do capo' THEN 'sao bernardo do campo'
            WHEN seller_city = 'sao jose do rio pret' THEN 'sao jose do rio preto'
            WHEN seller_city = 'sao jose dos pinhas' THEN 'sao jose dos pinhais'
            WHEN seller_city = 'scao jose do rio pardo' THEN 'sao jose do rio pardo'
            WHEN seller_city = 'tabao da serra' THEN 'taboao da serra'
            WHEN seller_city = 'portoferreira' THEN 'porto ferreira'
            WHEN seller_city IN ( 'ribeirao pretp','riberao preto','robeirao preto') THEN 'ribeirao preto'
            WHEN seller_city IN ('sao paluo','sao paulop', N'são paulo','sao paulo sp','sao pauo')THEN 'sao paulo'
            WHEN CHARINDEX('/', seller_city) > 0 THEN LEFT(seller_city, CHARINDEX('/', seller_city) - 1)
            WHEN CHARINDEX('-', seller_city) > 0 THEN LEFT(seller_city, CHARINDEX('-', seller_city) - 1)
            WHEN CHARINDEX('\', seller_city) > 0 THEN LEFT(seller_city, CHARINDEX('\', seller_city) - 1)
            WHEN CHARINDEX('(', seller_city) > 0 THEN LEFT(seller_city, CHARINDEX('(', seller_city) - 1)

            ELSE seller_city
        END),'  ',' ') AS seller_city,
        seller_state
    FROM bronze.sellers)

INSERT INTO silver.sellers (
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
)

SELECT
    seller_id,
    seller_zip_code_prefix,
    UPPER(LEFT(seller_city,1))+SUBSTRING(seller_city,2,LEN(seller_city)) AS seller_city,
    seller_state
FROM CTE;
GO
-- =================================================================
-- silver.products
-- =================================================================

IF OBJECT_ID('silver.products', 'U') IS NULL
BEGIN
    CREATE TABLE silver.products (
        product_id VARCHAR(50) NOT NULL,
        product_category_name VARCHAR(50),
        product_name_lenght INT,
        product_description_lenght INT,
        product_photos_qty INT,
        product_weight_g INT,
        product_length_cm INT,
        product_height_cm INT,
        product_width_cm INT,

        CONSTRAINT PK_silver_products
            PRIMARY KEY CLUSTERED (product_id)
    );
END;
GO

TRUNCATE TABLE silver.products;

INSERT INTO silver.products (
    product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
)
SELECT
    P.product_id,
    CASE
        WHEN T.column1 IS NOT NULL
            THEN UPPER(LEFT(REPLACE(T.column2, '_', ' '), 1))
                 + SUBSTRING(
                     REPLACE(T.column2, '_', ' '),
                     2,
                     LEN(T.column2)
                 )
        ELSE P.product_category_name
    END AS product_category_name,
    P.product_name_lenght,
    P.product_description_lenght,
    P.product_photos_qty,
    CASE
        WHEN P.product_weight_g = 0 THEN NULL
        ELSE P.product_weight_g
    END AS product_weight_g,
    P.product_length_cm,
    P.product_height_cm,
    P.product_width_cm
FROM bronze.products P
LEFT JOIN bronze.translations T
    ON P.product_category_name = T.column1;
GO
-- =================================================================
-- silver.orders
-- =================================================================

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
GO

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
GO
-- =================================================================
-- silver.order_items
-- =================================================================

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
-- =================================================================
-- silver.order_reviews
-- =================================================================

IF OBJECT_ID('silver.order_reviews', 'U') IS NULL
BEGIN
    CREATE TABLE silver.order_reviews (
        review_id VARCHAR(50) NOT NULL,
        order_id VARCHAR(50) NOT NULL,
        review_score TINYINT NOT NULL,
        review_comment_title NVARCHAR(255),
        review_comment_message NVARCHAR(MAX),
        review_creation_date DATE NOT NULL,
        review_answer_timestamp DATETIME2(0) NOT NULL,

        CONSTRAINT PK_silver_order_reviews
            PRIMARY KEY CLUSTERED (review_id)
    );
END;
GO


-- Load data into Silver
TRUNCATE TABLE silver.order_reviews;

WITH CTE AS (
    SELECT *,
        COUNT(*) OVER (
            PARTITION BY review_id
        ) AS review_id_count
    FROM bronze.order_reviews
)
INSERT INTO silver.order_reviews (
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
)
SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    CAST(review_creation_date AS DATE) AS review_creation_date,
    review_answer_timestamp
FROM CTE
WHERE review_id_count = 1;