
/*
===============================================================================
Table: silver.customers
Source: bronze.customers
Grain: One row per customer_id
Purpose: Load customer identifiers and location attributes into the Silver layer.
===============================================================================
*/

-- customer_id identifies each record, while customer_unique_id
-- links records belonging to the same actual customer.

-- Create table if it does not exist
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
