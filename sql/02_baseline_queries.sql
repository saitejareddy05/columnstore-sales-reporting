-- Part 1: Rowstore baseline. Turn on Actual Execution Plan (Ctrl+M) and save screenshots.
USE SalesDW;
SET STATISTICS TIME ON;
SET STATISTICS IO ON;

-- Q1: Total sales by region
SELECT Region, SUM(Quantity * Price) AS TotalSales
FROM dbo.SalesFact GROUP BY Region;

-- Q2: Total sales by month
SELECT YEAR(OrderDate) AS Yr, MONTH(OrderDate) AS Mth, SUM(Quantity * Price) AS TotalSales
FROM dbo.SalesFact GROUP BY YEAR(OrderDate), MONTH(OrderDate) ORDER BY Yr, Mth;

-- Q3: Top 10 products by revenue
SELECT TOP 10 ProductID, SUM(Quantity * Price) AS Revenue
FROM dbo.SalesFact GROUP BY ProductID ORDER BY Revenue DESC;

-- Q4: Average order value for West
SELECT AVG(Quantity * Price) AS AvgOrderValue FROM dbo.SalesFact WHERE Region = 'West';
