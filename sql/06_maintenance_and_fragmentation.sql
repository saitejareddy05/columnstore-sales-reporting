-- Part 4: Modifications, fragmentation, REORGANIZE vs REBUILD
USE SalesDW;

-- 1) Modify data: small inserts go to a delta store (OPEN row group)
INSERT INTO dbo.SalesFact
SELECT TOP (50000) OrderID + 10000000, ProductID, CustomerID, Quantity, Price, OrderDate, Region
FROM dbo.SalesFact_Rowstore;

UPDATE dbo.SalesFact SET Price = Price * 1.05 WHERE OrderID BETWEEN 1 AND 100000;
DELETE FROM dbo.SalesFact WHERE OrderID BETWEEN 200000 AND 400000;

-- 2) Find fragmentation
SELECT row_group_id, state_desc, total_rows, deleted_rows,
       CAST(100.0 * deleted_rows / NULLIF(total_rows, 0) AS DECIMAL(5,2)) AS pct_deleted,
       size_in_bytes, trim_reason_desc
FROM sys.dm_db_column_store_row_group_physical_stats
WHERE object_id = OBJECT_ID('dbo.SalesFact')
ORDER BY row_group_id;

-- 3) Fix: REORGANIZE (online, removes deleted rows, merges small groups)
ALTER INDEX CCI_SalesFact ON dbo.SalesFact REORGANIZE WITH (COMPRESS_ALL_ROW_GROUPS = ON);
-- re-run the fragmentation query above and screenshot

-- 4) Fix: REBUILD (rebuilds everything from scratch)
ALTER INDEX CCI_SalesFact ON dbo.SalesFact REBUILD;
-- re-run the fragmentation query above and screenshot
