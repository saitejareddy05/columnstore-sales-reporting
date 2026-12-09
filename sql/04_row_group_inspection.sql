-- Part 2: Inspect row groups, segments, compression state, segment elimination
USE SalesDW;

SELECT row_group_id, state_desc, total_rows, deleted_rows, size_in_bytes, trim_reason_desc
FROM sys.dm_db_column_store_row_group_physical_stats
WHERE object_id = OBJECT_ID('dbo.SalesFact');

SELECT * FROM sys.column_store_row_groups
WHERE object_id = OBJECT_ID('dbo.SalesFact');

SELECT s.column_id, s.segment_id, s.row_count, s.min_data_id, s.max_data_id, s.on_disk_size
FROM sys.column_store_segments s
JOIN sys.partitions p ON s.hobt_id = p.hobt_id
WHERE p.object_id = OBJECT_ID('dbo.SalesFact');

-- Segment elimination: look for "segment skipped" in the Messages tab
SET STATISTICS IO ON;
SELECT SUM(Quantity * Price)
FROM dbo.SalesFact
WHERE OrderDate >= '2023-01-01' AND OrderDate < '2023-02-01';

-- Compression ratio: rowstore size / columnstore size
EXEC sp_spaceused 'dbo.SalesFact_Rowstore';
EXEC sp_spaceused 'dbo.SalesFact';
