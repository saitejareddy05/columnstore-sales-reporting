-- Part 4: Columnstore health report
USE SalesDW;
SELECT OBJECT_NAME(object_id) AS TableName,
       COUNT(*)                                             AS TotalRowGroups,
       AVG(total_rows)                                      AS AvgRowsPerGroup,
       CAST(100.0 * SUM(CASE WHEN state_desc = 'OPEN' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2))       AS PctOpen,
       CAST(100.0 * SUM(CASE WHEN state_desc = 'COMPRESSED' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS PctCompressed,
       CAST(100.0 * SUM(deleted_rows) / NULLIF(SUM(total_rows), 0) AS DECIMAL(5,2))                       AS FragmentationPct
FROM sys.dm_db_column_store_row_group_physical_stats
GROUP BY object_id;
