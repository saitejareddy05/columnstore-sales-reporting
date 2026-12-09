-- Part 2: Columnstore indexes
USE SalesDW;
GO
-- Keep a rowstore copy for comparisons in later parts
DROP TABLE IF EXISTS dbo.SalesFact_Rowstore;
SELECT * INTO dbo.SalesFact_Rowstore FROM dbo.SalesFact;
CREATE CLUSTERED INDEX CIX_SalesFact_Rowstore ON dbo.SalesFact_Rowstore (OrderDate, OrderID);
EXEC sp_spaceused 'dbo.SalesFact_Rowstore';
GO
-- 1) Clustered Columnstore on SalesFact
-- (if SalesFact has a clustered PK/index, drop it first)
CREATE CLUSTERED COLUMNSTORE INDEX CCI_SalesFact ON dbo.SalesFact;
EXEC sp_spaceused 'dbo.SalesFact';   -- compare with rowstore size
GO
-- 2) Nonclustered Columnstore on an OLTP-style table
DROP TABLE IF EXISTS dbo.OrdersOLTP;
CREATE TABLE dbo.OrdersOLTP (
    OrderID INT IDENTITY PRIMARY KEY,
    CustomerID INT, Quantity INT, Price DECIMAL(10,2), OrderDate DATE
);
INSERT INTO dbo.OrdersOLTP (CustomerID, Quantity, Price, OrderDate)
SELECT TOP (500000) CustomerID, Quantity, Price, OrderDate FROM dbo.SalesFact_Rowstore;
GO
SET STATISTICS TIME ON;
-- (a) BEFORE the NCCI: time a read and a write batch
SELECT CustomerID, SUM(Quantity * Price) FROM dbo.OrdersOLTP GROUP BY CustomerID;
INSERT INTO dbo.OrdersOLTP (CustomerID, Quantity, Price, OrderDate)
SELECT TOP (50000) CustomerID, Quantity, Price, OrderDate FROM dbo.SalesFact_Rowstore;
GO
CREATE NONCLUSTERED COLUMNSTORE INDEX NCCI_OrdersOLTP
ON dbo.OrdersOLTP (CustomerID, Quantity, Price, OrderDate);
GO
-- (b) AFTER the NCCI: repeat the same read and write batch and compare
SELECT CustomerID, SUM(Quantity * Price) FROM dbo.OrdersOLTP GROUP BY CustomerID;
INSERT INTO dbo.OrdersOLTP (CustomerID, Quantity, Price, OrderDate)
SELECT TOP (50000) CustomerID, Quantity, Price, OrderDate FROM dbo.SalesFact_Rowstore;
GO
-- 3) Ordered Columnstore (SQL Server 2022+ only)
-- CREATE CLUSTERED COLUMNSTORE INDEX CCI_SalesFact ON dbo.SalesFact
-- ORDER (OrderDate) WITH (DROP_EXISTING = ON, MAXDOP = 1);
