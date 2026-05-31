# Solving Inventory Inefficiencies Using SQL Analytics

A SQL-first analytics project that turns raw store–product inventory data into actionable signals on stock imbalances, demand patterns, and regional performance — visualized in an interactive Power BI dashboard.

## Overview

Built on a MySQL database of store-level inventory records (5,000+ SKUs across stores, categories, and regions), this project uses SQL as the primary analysis engine: cleaning the data, running exploratory analysis, computing KPIs, and detecting anomalies, then surfacing the results through a Power BI dashboard.

## Approach

- **Database design** — a structured `inventory_forecasting` schema capturing sales, inventory levels, orders, demand forecasts, pricing, discounts, competitor                            pricing, weather, and seasonality.
- **Data cleaning (SQL)** — null checks across all columns, duplicate detection on (date, store, product), and negative-value validation.
- **Exploratory analysis (SQL)** — sales trends over time and breakdowns by category, region, and store.
- **KPIs & anomaly detection** — inventory turnover and stock-balance metrics with queries to flag critical over- and under-stock situations.
- **Visualization** — Power BI dashboards covering SKU-, category-, and region-level inventory trends for decision-makers.

## Deliverables

| File | Description |
|---|---|
| `Inventory_Forecasting_Project_SQLscript.sql` | Full SQL pipeline: schema, cleaning, EDA, KPI queries |
| `Inventory_forecasting Dashboard.pbix` | Interactive Power BI dashboard |
| `Inventory_Forecasting__ERD.pdf` | Entity-relationship diagram |
| `Inventory_Forecasting_Project_Report.pdf` | Written project report |

## Tech Stack

MySQL · SQL (aggregation, window logic, conditional aggregation) · Power BI · Data modeling (ERD)

## Key Takeaway

Most inventory problems are visible in the data long before they hit the shelf — structured SQL analytics plus a clear dashboard makes those imbalances obvious and acted upon.
