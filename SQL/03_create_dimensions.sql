
USE EcommerceDB;
GO

-- ==========================================
-- 1. CUSTOMER DIMENSION
-- ==========================================

IF OBJECT_ID('dbo.dim_customers', 'U') IS NOT NULL
    DROP TABLE dbo.dim_customers;
GO

CREATE TABLE dbo.dim_customers (
    customer_id VARCHAR(50) NOT NULL PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix VARCHAR(10),
    customer_city NVARCHAR(150),
    customer_state NVARCHAR(10)
);
GO

INSERT INTO dbo.dim_customers (
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
)
SELECT
    customer_id,
    MAX(customer_unique_id),
    MAX(customer_zip_code_prefix),
    MAX(customer_city),
    MAX(customer_state)
FROM dbo.stg_customers
WHERE customer_id IS NOT NULL
GROUP BY customer_id;
GO


-- ==========================================
-- 2. PRODUCT DIMENSION
-- ==========================================

IF OBJECT_ID('dbo.dim_products', 'U') IS NOT NULL
    DROP TABLE dbo.dim_products;
GO

CREATE TABLE dbo.dim_products (
    product_id VARCHAR(50) NOT NULL PRIMARY KEY,
    product_category_name NVARCHAR(150),
    product_weight_g FLOAT,
    product_length_cm FLOAT,
    product_height_cm FLOAT,
    product_width_cm FLOAT
);
GO

INSERT INTO dbo.dim_products (
    product_id,
    product_category_name,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
)
SELECT
    product_id,
    MAX(product_category_name),
    MAX(product_weight_g),
    MAX(product_length_cm),
    MAX(product_height_cm),
    MAX(product_width_cm)
FROM dbo.stg_products
WHERE product_id IS NOT NULL
GROUP BY product_id;
GO


-- ==========================================
-- 3. SELLER DIMENSION
-- ==========================================

IF OBJECT_ID('dbo.dim_sellers', 'U') IS NOT NULL
    DROP TABLE dbo.dim_sellers;
GO

CREATE TABLE dbo.dim_sellers (
    seller_id VARCHAR(50) NOT NULL PRIMARY KEY,
    seller_zip_code_prefix VARCHAR(10),
    seller_city NVARCHAR(150),
    seller_state NVARCHAR(10)
);
GO

INSERT INTO dbo.dim_sellers (
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
)
SELECT
    seller_id,
    MAX(seller_zip_code_prefix),
    MAX(seller_city),
    MAX(seller_state)
FROM dbo.stg_sellers
WHERE seller_id IS NOT NULL
GROUP BY seller_id;
GO

PRINT 'THREE DIMENSION TABLES CREATED SUCCESSFULLY!';
GO


-- ==========================================
-- 4. VERIFY RECORD COUNTS
-- ==========================================

SELECT 'Customers' AS TableName, COUNT(*) AS TotalRecords
FROM dbo.dim_customers

UNION ALL

SELECT 'Products', COUNT(*)
FROM dbo.dim_products

UNION ALL

SELECT 'Sellers', COUNT(*)
FROM dbo.dim_sellers;
GO
