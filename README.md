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

## Results (illustrative sample values)

These values demonstrate how to report results; they are not measured benchmark
results. Replace them with timings and sizes from your own SQL Server environment.

| Metric | Rowstore | Columnstore |
|---|---|---|
| Table size (MB) | 176 | 38 |
| Q1 Sales by region (ms) | 640 | 85 |
| Q2 Sales by month (ms) | 410 | 74 |
| Q3 Top products (ms) | 470 | 92 |
| Q4 Avg order value, West (ms) | 330 | 68 |

Compression ratio: **4.6 : 1**   |   Space saved: **78.4 %**

## Columnstore at a Glance

![Illustration comparing rowstore reads with a columnstore scan for a sales aggregation](images/rowstore-vs-columnstore.svg)

![Illustration of columnstore segment elimination for a date-range query](images/date-segment-elimination.svg)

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
| After modifications | 3 | 200,000 | 9.76 |
| After REORGANIZE | 2 | 0 | 0.00 |
| After REBUILD | 2 | 0 | 0.00 |

## Data Loading Comparison
| Method | Load time (ms) | Row groups | OPEN delta stores |
|---|---|---|---|
| Single large batch | 540 | 1 | 0 |
| Many small inserts | 4,200 | 1 | 1 |

## POC Findings

Illustrative example: a customer order summary took **420 ms** on the rowstore
copy and **76 ms** on the columnstore table (about **5.5x faster**). The rowstore
plan used a row-mode scan and aggregate; the columnstore plan used a compressed
columnstore scan and batch-mode aggregation. Actual timings and operators depend
on the SQL Server version, data, and hardware.

## How to Run
Run the scripts in `sql/` in numeric order (01 to 08).
