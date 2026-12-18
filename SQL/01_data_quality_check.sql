USE EcommerceDB;
GO

SELECT
    COUNT(*) AS TotalOrders,
    COUNT(DISTINCT order_id) AS UniqueOrders,
    COUNT(DISTINCT customer_id) AS UniqueCustomers,
    SUM(CASE
        WHEN order_purchase_timestamp IS NULL
        THEN 1 ELSE 0
    END) AS MissingPurchaseDates
FROM dbo.stg_orders;

SELECT
    COUNT(*) AS TotalOrderItems,
    COUNT(DISTINCT order_id) AS UniqueOrders,
    SUM(CASE
        WHEN TRY_CONVERT(FLOAT, price) < 0
        THEN 1 ELSE 0
    END) AS NegativePrices
FROM dbo.stg_order_items;