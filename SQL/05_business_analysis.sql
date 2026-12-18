USE EcommerceDB;
GO

-- Total revenue
SELECT
    COUNT(DISTINCT order_id) AS TotalOrders,
    COUNT(*) AS TotalOrderItems,
    SUM(price) AS TotalProductRevenue,
    SUM(freight_value) AS TotalFreight,
    SUM(price + freight_value) AS TotalRevenue,
    AVG(price) AS AverageItemPrice
FROM dbo.fact_order_items;
GO




-- Monthly Revenue Analysis

SELECT
    d.year_number,
    d.month_number,
    d.month_name,

    COUNT(DISTINCT f.order_id) AS TotalOrders,

    SUM(f.price) AS ProductRevenue,

    SUM(f.freight_value) AS FreightRevenue,

    SUM(f.total_item_amount) AS TotalRevenue

FROM dbo.fact_order_items f

INNER JOIN dbo.dim_date d
    ON f.purchase_date_key = d.date_key

GROUP BY
    d.year_number,
    d.month_number,
    d.month_name

ORDER BY
    d.year_number,
    d.month_number;

    
USE EcommerceDB;
GO

-- Monthly Revenue Growth Analysis

WITH MonthlyRevenue AS
(
    SELECT
        d.year_number,
        d.month_number,
        d.month_name,

        COUNT(DISTINCT f.order_id) AS TotalOrders,

        SUM(COALESCE(f.total_item_amount, 0))
            AS TotalRevenue

    FROM dbo.dim_date d

    LEFT JOIN dbo.fact_order_items f
        ON d.date_key = f.purchase_date_key

    GROUP BY
        d.year_number,
        d.month_number,
        d.month_name
),

RevenueGrowth AS
(
    SELECT
        year_number,
        month_number,
        month_name,
        TotalOrders,
        TotalRevenue,

        LAG(TotalRevenue) OVER
        (
            ORDER BY year_number, month_number
        ) AS PreviousMonthRevenue

    FROM MonthlyRevenue
)

SELECT
    year_number,
    month_number,
    month_name,
    TotalOrders,
    TotalRevenue,
    PreviousMonthRevenue,

    TotalRevenue - PreviousMonthRevenue
        AS RevenueDifference,

    CAST(
        (TotalRevenue - PreviousMonthRevenue)
        * 100.0 / NULLIF(PreviousMonthRevenue, 0)
        AS DECIMAL(10,2)
    ) AS GrowthPercentage

FROM RevenueGrowth

ORDER BY year_number, month_number;
GO
