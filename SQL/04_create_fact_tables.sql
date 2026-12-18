--USE EcommerceDB;
--GO

--SELECT
--    t.name AS TableName,
--    c.name AS ColumnName,
--    i.name AS PrimaryKeyName
--FROM sys.tables t
--JOIN sys.indexes i
--    ON t.object_id = i.object_id
--JOIN sys.index_columns ic
--    ON i.object_id = ic.object_id
--    AND i.index_id = ic.index_id
--JOIN sys.columns c
--    ON ic.object_id = c.object_id
--    AND ic.column_id = c.column_id
--WHERE i.is_primary_key = 1
--AND t.name IN (
--    'dim_customers',
--    'dim_products',
--    'dim_sellers',
--    'dim_date'
--)
--ORDER BY t.name;


USE EcommerceDB;
GO

SELECT
    DB_NAME() AS CurrentDatabase,
    SCHEMA_NAME(t.schema_id) AS TableSchema,
    t.name AS TableName,
    t.object_id AS ObjectID
FROM sys.tables t
WHERE t.name IN (
    'dim_customers',
    'dim_products',
    'dim_sellers',
    'dim_date'
)
ORDER BY t.name;