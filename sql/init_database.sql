/*
===============================================================================
Database Initialization
===============================================================================
Script Purpose:
    This script creates the 'MarketplaceDB' database if it does not already
    exist, and initializes the bronze, silver, and gold schemas.

Usage Notes:
    - Run this script before executing the layer loading scripts.
    - Existing databases are preserved and are not dropped or recreated.
===============================================================================
*/

-- Create Database
IF DB_ID('MarketplaceDB') IS NULL
    CREATE DATABASE MarketplaceDB;
GO

USE MarketplaceDB;
GO

-- Create Schemas
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'bronze')
    EXEC('CREATE SCHEMA bronze');
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'silver')
    EXEC('CREATE SCHEMA silver');
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'gold')
    EXEC('CREATE SCHEMA gold');
