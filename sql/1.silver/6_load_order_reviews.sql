/*
===============================================================================
Table: silver.order_reviews
Source: bronze.order_reviews
Grain: One row per unique review_id.
Purpose: Load customer reviews with unambiguous order associations into Silver.

Notes:
    All records belonging to repeated review_id groups are excluded,
    as their correct order associations cannot be determined reliably.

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
