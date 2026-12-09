-- Part 5: POC, space savings, data loading methods
USE SalesDW;
SET STATISTICS TIME ON;

-- POC: replace this with your slow query from your earlier Database Design project.
-- Customer order summary, rowstore vs columnstore:
SELECT CustomerID, COUNT(*) AS Orders, SUM(Quantity * Price) AS TotalSpent, MAX(OrderDate) AS LastOrder
FROM dbo.SalesFact_Rowstore GROUP BY CustomerID;

SELECT CustomerID, COUNT(*) AS Orders, SUM(Quantity * Price) AS TotalSpent, MAX(OrderDate) AS LastOrder
FROM dbo.SalesFact GROUP BY CustomerID;

-- Space saved
EXEC sp_spaceused 'dbo.SalesFact_Rowstore';
EXEC sp_spaceused 'dbo.SalesFact';
-- % saved = (rowstore_MB - columnstore_MB) / rowstore_MB * 100

-- Loading methods
DROP TABLE IF EXISTS dbo.Load_Batch, dbo.Load_RowByRow;
SELECT TOP (0) * INTO dbo.Load_Batch FROM dbo.SalesFact_Rowstore;
SELECT TOP (0) * INTO dbo.Load_RowByRow FROM dbo.SalesFact_Rowstore;
CREATE CLUSTERED COLUMNSTORE INDEX CCI_Load_Batch ON dbo.Load_Batch;
CREATE CLUSTERED COLUMNSTORE INDEX CCI_Load_RowByRow ON dbo.Load_RowByRow;

-- A) One large batch (>= 102,400 rows goes straight to compressed row groups)
DECLARE @t1 DATETIME2 = SYSDATETIME();
INSERT INTO dbo.Load_Batch WITH (TABLOCK)
SELECT TOP (200000) * FROM dbo.SalesFact_Rowstore;
SELECT DATEDIFF(MILLISECOND, @t1, SYSDATETIME()) AS BatchLoad_ms;

-- B) Many small inserts (200 inserts of 1,000 rows each)
DECLARE @t2 DATETIME2 = SYSDATETIME(), @i INT = 0;
WHILE @i < 200
BEGIN
    INSERT INTO dbo.Load_RowByRow
    SELECT * FROM dbo.SalesFact_Rowstore ORDER BY OrderID OFFSET (@i * 1000) ROWS FETCH NEXT 1000 ROWS ONLY;
    SET @i += 1;
END
SELECT DATEDIFF(MILLISECOND, @t2, SYSDATETIME()) AS SmallInserts_ms;

-- Compare row group quality (look for OPEN / small row groups from the small inserts)
SELECT OBJECT_NAME(object_id) AS TableName, state_desc, COUNT(*) AS RowGroups, SUM(total_rows) AS Rows
FROM sys.dm_db_column_store_row_group_physical_stats
WHERE object_id IN (OBJECT_ID('dbo.Load_Batch'), OBJECT_ID('dbo.Load_RowByRow'))
GROUP BY object_id, state_desc;
