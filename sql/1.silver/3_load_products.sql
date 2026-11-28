/*
Table: silver.products
Source: bronze.products & bronze.translations
Grain: One row per product (product_id).
Purpose: Load product attributes into the Silver layer.
*/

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