-- Part 1: Create SalesFact and generate 2,000,000 rows
IF DB_ID('SalesDW') IS NULL CREATE DATABASE SalesDW;
GO
USE SalesDW;
GO
DROP TABLE IF EXISTS dbo.SalesFact;
CREATE TABLE dbo.SalesFact (
    OrderID    INT           NOT NULL,
    ProductID  INT           NOT NULL,
    CustomerID INT           NOT NULL,
    Quantity   INT           NOT NULL,
    Price      DECIMAL(10,2) NOT NULL,
    OrderDate  DATE          NOT NULL,
    Region     VARCHAR(20)   NOT NULL
);
GO
-- Dates increase with OrderID so segment elimination works later
;WITH n AS (
    SELECT TOP (2000000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects a CROSS JOIN sys.all_objects b CROSS JOIN sys.all_objects c
)
INSERT INTO dbo.SalesFact WITH (TABLOCK)
SELECT rn,
       rn % 500 + 1,
       (rn * 7) % 50000 + 1,
       rn % 10 + 1,
       CAST(5 + (rn % 2000) / 10.0 AS DECIMAL(10,2)),
       DATEADD(DAY, (rn - 1) / 1826, '2022-01-01'),
       CHOOSE(rn % 4 + 1, 'North', 'South', 'East', 'West')
FROM n;
GO
SELECT COUNT(*) AS TotalRows FROM dbo.SalesFact;
EXEC sp_spaceused 'dbo.SalesFact';   -- note rowstore size
