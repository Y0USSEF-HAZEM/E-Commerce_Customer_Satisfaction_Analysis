/*
===============================================================================
Script: 02_load_bronze.sql
Purpose:
    Loads CSV files into the Bronze tables.

Requirements:
    1. Run init_database.sql and 01_create_bronze_tables.sql.
    2. Place the seven CSV files in the configured folder.
    3. Ensure the SQL Server service account has read access to that folder.

Notes:
    - Update the file paths before running.
    - Existing Bronze data is replaced.
    - All loads run in one transaction and are rolled back if any load fails.
===============================================================================
*/

USE MarketplaceDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Clear existing Bronze data so repeated runs do not duplicate rows.
    TRUNCATE TABLE bronze.customers;
    TRUNCATE TABLE bronze.orders;
    TRUNCATE TABLE bronze.order_items;
    TRUNCATE TABLE bronze.order_reviews;
    TRUNCATE TABLE bronze.products;
    TRUNCATE TABLE bronze.sellers;
    TRUNCATE TABLE bronze.translations;

    -- 1. Customers
    BULK INSERT bronze.customers
    FROM 'C:\Users\youss\OneDrive\Desktop\DataAnalysis\Projects\E-Commerce_Customer_Satisfaction_Analysis\data\olist_customers_dataset.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, CODEPAGE = '65001', FIELDQUOTE = '"', ROWTERMINATOR = '0x0a');

    -- 2. Orders
    BULK INSERT bronze.orders
    FROM 'C:\Users\youss\OneDrive\Desktop\DataAnalysis\Projects\E-Commerce_Customer_Satisfaction_Analysis\data\olist_orders_dataset.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, CODEPAGE = '65001', FIELDQUOTE = '"', ROWTERMINATOR = '0x0a');

    -- 3. Order Items
    BULK INSERT bronze.order_items
    FROM 'C:\Users\youss\OneDrive\Desktop\DataAnalysis\Projects\E-Commerce_Customer_Satisfaction_Analysis\data\olist_order_items_dataset.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, CODEPAGE = '65001', FIELDQUOTE = '"', ROWTERMINATOR = '0x0a');

    -- 4. Order Reviews
    BULK INSERT bronze.order_reviews
    FROM 'C:\Users\youss\OneDrive\Desktop\DataAnalysis\Projects\E-Commerce_Customer_Satisfaction_Analysis\data\olist_order_reviews_dataset.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, CODEPAGE = '65001', FIELDQUOTE = '"');

    -- 5. Products
    BULK INSERT bronze.products
    FROM 'C:\Users\youss\OneDrive\Desktop\DataAnalysis\Projects\E-Commerce_Customer_Satisfaction_Analysis\data\olist_products_dataset.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, CODEPAGE = '65001', FIELDQUOTE = '"', ROWTERMINATOR = '0x0a');

    -- 6. Sellers
    BULK INSERT bronze.sellers
    FROM 'C:\Users\youss\OneDrive\Desktop\DataAnalysis\Projects\E-Commerce_Customer_Satisfaction_Analysis\data\olist_sellers_dataset.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, CODEPAGE = '65001', FIELDQUOTE = '"', ROWTERMINATOR = '0x0a');

    -- 7. Product Category Translation
    BULK INSERT bronze.translations
    FROM 'C:\Users\youss\OneDrive\Desktop\DataAnalysis\Projects\E-Commerce_Customer_Satisfaction_Analysis\data\product_category_name_translation.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, CODEPAGE = '65001', FIELDQUOTE = '"', ROWTERMINATOR = '0x0a');

    COMMIT TRANSACTION;

    PRINT 'Bronze data loaded successfully.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;