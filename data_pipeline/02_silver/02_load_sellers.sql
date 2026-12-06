/*
Table: silver.sellers
Source: bronze.sellers
Grain: One row per seller (seller_id).
Purpose: Load seller attributes into the Silver layer.
*/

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