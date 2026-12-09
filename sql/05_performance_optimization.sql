-- Part 3: Batch mode, pushdown, adaptive joins
USE SalesDW;
SET STATISTICS TIME ON;

-- Batch mode vs row mode: check plan operator "Actual Execution Mode"
SELECT Region, SUM(Quantity * Price) AS Total, COUNT(*) AS Cnt, AVG(Price) AS AvgPrice
FROM dbo.SalesFact GROUP BY Region;                 -- columnstore (Batch)

SELECT Region, SUM(Quantity * Price) AS Total, COUNT(*) AS Cnt, AVG(Price) AS AvgPrice
FROM dbo.SalesFact_Rowstore GROUP BY Region;        -- rowstore (Row)

-- Aggregate pushdown: look for "Actual Number of Locally Aggregated Rows" in the Columnstore Scan properties
SELECT SUM(Quantity), MIN(Price), MAX(Price), COUNT(*) FROM dbo.SalesFact;

-- String predicate pushdown: check the Predicate property of the Columnstore Index Scan
SELECT SUM(Quantity * Price) FROM dbo.SalesFact WHERE Region = 'West';

-- Adaptive join (needs compatibility level 140+)
ALTER DATABASE SalesDW SET COMPATIBILITY_LEVEL = 150;
DROP TABLE IF EXISTS dbo.DimProduct;
CREATE TABLE dbo.DimProduct (ProductID INT PRIMARY KEY, ProductName VARCHAR(50), Category VARCHAR(20));
INSERT INTO dbo.DimProduct
SELECT n, CONCAT('Product ', n), CHOOSE(n % 5 + 1, 'A', 'B', 'C', 'D', 'E')
FROM (SELECT TOP (500) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n FROM sys.all_objects) x;
CREATE CLUSTERED COLUMNSTORE INDEX CCI_DimProduct ON dbo.DimProduct WITH (DROP_EXISTING = OFF);
GO
-- Run with a narrow filter and a wide filter; check the plan for an "Adaptive Join" operator
SELECT p.Category, SUM(f.Quantity * f.Price) AS Total
FROM dbo.SalesFact f JOIN dbo.DimProduct p ON f.ProductID = p.ProductID
WHERE f.OrderDate < '2022-01-10'
GROUP BY p.Category;

SELECT p.Category, SUM(f.Quantity * f.Price) AS Total
FROM dbo.SalesFact f JOIN dbo.DimProduct p ON f.ProductID = p.ProductID
WHERE f.OrderDate < '2025-01-01'
GROUP BY p.Category;
