
USE EcommerceDB;
GO

-- ==========================================
-- CHECK 1: TOTAL RECORDS IN ALL TABLES
-- ==========================================

SELECT 'Customers' AS TableName, COUNT(*) AS TotalRecords
FROM dbo.stg_customers
UNION ALL
SELECT 'Orders', COUNT(*) FROM dbo.stg_orders
UNION ALL
SELECT 'Products', COUNT(*) FROM dbo.stg_products
UNION ALL
SELECT 'Order Items', COUNT(*) FROM dbo.stg_order_items
UNION ALL
SELECT 'Payments', COUNT(*) FROM dbo.stg_order_payments
UNION ALL
SELECT 'Reviews', COUNT(*) FROM dbo.stg_order_reviews
UNION ALL
SELECT 'Sellers', COUNT(*) FROM dbo.stg_sellers
UNION ALL
SELECT 'Geolocation', COUNT(*) FROM dbo.stg_geolocation
UNION ALL
SELECT 'Category Translation', COUNT(*)
FROM dbo.stg_category_translation;


-- ==========================================
-- CHECK 2: DUPLICATE CUSTOMER IDs
-- ==========================================

SELECT
    customer_id,
    COUNT(*) AS DuplicateCount
FROM dbo.stg_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- ==========================================
-- CHECK 3: DUPLICATE ORDER IDs
-- ==========================================

SELECT
    order_id,
    COUNT(*) AS DuplicateCount
FROM dbo.stg_orders
GROUP BY order_id
HAVING COUNT(*) > 1;


-- ==========================================
-- CHECK 4: DUPLICATE PRODUCT IDs
-- ==========================================

SELECT
    product_id,
    COUNT(*) AS DuplicateCount
FROM dbo.stg_products
GROUP BY product_id
HAVING COUNT(*) > 1;


-- ==========================================
-- CHECK 5: MISSING IMPORTANT VALUES
-- ==========================================

SELECT
    SUM(CASE WHEN customer_id IS NULL
        THEN 1 ELSE 0 END) AS MissingCustomerIDs,
    SUM(CASE WHEN customer_city IS NULL
        THEN 1 ELSE 0 END) AS MissingCustomerCities,
    SUM(CASE WHEN customer_state IS NULL
        THEN 1 ELSE 0 END) AS MissingCustomerStates
FROM dbo.stg_customers;


SELECT
    SUM(CASE WHEN order_id IS NULL
        THEN 1 ELSE 0 END) AS MissingOrderIDs,
    SUM(CASE WHEN customer_id IS NULL
        THEN 1 ELSE 0 END) AS MissingCustomerIDs,
    SUM(CASE WHEN order_purchase_timestamp IS NULL
        THEN 1 ELSE 0 END) AS MissingPurchaseDates
FROM dbo.stg_orders;


-- ==========================================
-- CHECK 6: INVALID ORDER ITEM VALUES
-- ==========================================

SELECT COUNT(*) AS InvalidOrderItems
FROM dbo.stg_order_items
WHERE TRY_CONVERT(FLOAT, price) < 0
   OR TRY_CONVERT(FLOAT, freight_value) < 0;


-- ==========================================
-- CHECK 7: INVALID REVIEW SCORES
-- ==========================================

SELECT COUNT(*) AS InvalidReviewScores
FROM dbo.stg_order_reviews
WHERE TRY_CONVERT(INT, review_score) NOT BETWEEN 1 AND 5;


-- ==========================================
-- CHECK 8: ORPHAN ORDERS
-- Orders without matching customers
-- ==========================================

SELECT COUNT(*) AS OrdersWithoutCustomers
FROM dbo.stg_orders o
LEFT JOIN dbo.stg_customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- ==========================================
-- CHECK 9: ORPHAN ORDER ITEMS
-- ==========================================

SELECT COUNT(*) AS ItemsWithoutOrders
FROM dbo.stg_order_items i
LEFT JOIN dbo.stg_orders o
    ON i.order_id = o.order_id
WHERE o.order_id IS NULL;


-- ==========================================
-- CHECK 10: ITEMS WITHOUT PRODUCTS
-- ==========================================

SELECT COUNT(*) AS ItemsWithoutProducts
FROM dbo.stg_order_items i
LEFT JOIN dbo.stg_products p
    ON i.product_id = p.product_id
WHERE p.product_id IS NULL;


-- ==========================================
-- CHECK 11: ITEMS WITHOUT SELLERS
-- ==========================================

SELECT COUNT(*) AS ItemsWithoutSellers
FROM dbo.stg_order_items i
LEFT JOIN dbo.stg_sellers s
    ON i.seller_id = s.seller_id
WHERE s.seller_id IS NULL;
GO
