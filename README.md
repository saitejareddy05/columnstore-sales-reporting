# Speed Up a Slow Sales Reporting Database

Using SQL Server **columnstore indexes** to speed up analytical queries on a 2-million-row sales fact table.

## Tech
SQL Server (Developer Edition), SSMS

## Table Structure
`SalesFact (OrderID, ProductID, CustomerID, Quantity, Price, OrderDate, Region)` with 2,000,000 generated rows.
Supporting tables: `SalesFact_Rowstore` (rowstore copy for comparison), `OrdersOLTP`, `DimProduct`.

## Index Types Used
- Clustered Columnstore Index (`CCI_SalesFact`)
- Nonclustered Columnstore Index (`NCCI_OrdersOLTP`) on an OLTP-style table
- Ordered Columnstore Index on `OrderDate` (SQL Server 2022+)

## Results (fill in with your numbers)
| Metric | Rowstore | Columnstore |
|---|---|---|
| Table size (MB) | | |
| Q1 Sales by region (ms) | | |
| Q2 Sales by month (ms) | | |
| Q3 Top products (ms) | | |
| Q4 Avg order value, West (ms) | | |

Compression ratio: **X : 1**   |   Space saved: **X %**

## Execution Plans
| Baseline (rowstore) | Columnstore (batch mode) |
|---|---|
| ![Baseline](screenshots/01_baseline_plan.png) | ![Columnstore](screenshots/02_columnstore_plan.png) |

![Segment elimination](screenshots/03_segment_elimination.png)
![Row groups](screenshots/04_row_groups.png)
![Fragmentation before/after](screenshots/05_fragmentation_fix.png)

## Fragmentation Fix
| State | Row groups | Deleted rows | Fragmentation % |
|---|---|---|---|
| After modifications | | | |
| After REORGANIZE | | | |
| After REBUILD | | | |

## Data Loading Comparison
| Method | Load time (ms) | Row groups | OPEN delta stores |
|---|---|---|---|
| Single large batch | | | |
| Many small inserts | | | |

## POC Findings
Describe the slow query from the earlier project, before/after timings, and what changed in the plan.

## How to Run
Run the scripts in `sql/` in numeric order (01 to 08).
