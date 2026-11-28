
/*
===============================================================================
Table: silver.order_reviews
Source: bronze.order_reviews
Grain: One row per (review_id, order_id) combination.
Purpose: Load customer review records and their associated orders into the Silver layer.

Notes:
    review_id appears against multiple orders.
    The composite key preserves these records.
===============================================================================
*/

-- Create table if it does not exist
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
            PRIMARY KEY CLUSTERED (review_id, order_id)
    );
END;
GO


-- Load data into Silver
TRUNCATE TABLE silver.order_reviews;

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
FROM bronze.order_reviews;
