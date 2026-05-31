CREATE DATABASE IF NOT EXISTS inventory_db;
USE inventory_db;

DROP TABLE IF EXISTS inventory_forecasting;

CREATE TABLE inventory_forecasting (
    Date DATE,
    Store_ID VARCHAR(10),
    Product_ID VARCHAR(20),
    Category VARCHAR(50),
    Region VARCHAR(50),
    Inventory_Level INT,
    Units_Sold INT,
    Units_Ordered INT,
    Demand_Forecast FLOAT,
    Price FLOAT,
    Discount INT,
    Weather_Condition VARCHAR(20),
    Holiday_Promotion TINYINT,
    Competitor_Pricing FLOAT,
    Seasonality VARCHAR(20)
);


LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/inventory_forecasting.csv'
INTO TABLE inventory_forecasting
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(Date, Store_ID, Product_ID, Category, Region, Inventory_Level, Units_Sold,
 Units_Ordered, Demand_Forecast, Price, Discount, Weather_Condition,
 Holiday_Promotion, Competitor_Pricing, Seasonality);
 
 -- 1. Data Cleaning
 
 -- Step 1.1: Total number of records
SELECT COUNT(*) FROM inventory_forecasting;

-- Step 1.2: Sample records
SELECT * FROM inventory_forecasting LIMIT 10;

-- Step 1.3: Check for NULL values
SELECT 
  SUM(CASE WHEN Date IS NULL THEN 1 ELSE 0 END) AS Null_Date,
  SUM(CASE WHEN Store_ID IS NULL THEN 1 ELSE 0 END) AS Null_Store_ID,
  SUM(CASE WHEN Product_ID IS NULL THEN 1 ELSE 0 END) AS Null_Product_ID,
  SUM(CASE WHEN Category IS NULL THEN 1 ELSE 0 END) AS Null_Category,
  SUM(CASE WHEN Region IS NULL THEN 1 ELSE 0 END) AS Null_Region,
  SUM(CASE WHEN Inventory_Level IS NULL THEN 1 ELSE 0 END) AS Null_Inventory_Level,
  SUM(CASE WHEN Units_Sold IS NULL THEN 1 ELSE 0 END) AS Null_Units_Sold,
  SUM(CASE WHEN Units_Ordered IS NULL THEN 1 ELSE 0 END) AS Null_Units_Ordered,
  SUM(CASE WHEN Demand_Forecast IS NULL THEN 1 ELSE 0 END) AS Null_Demand_Forecast,
  SUM(CASE WHEN Price IS NULL THEN 1 ELSE 0 END) AS Null_Price,
  SUM(CASE WHEN Discount IS NULL THEN 1 ELSE 0 END) AS Null_Discount,
  SUM(CASE WHEN Weather_Condition IS NULL THEN 1 ELSE 0 END) AS Null_Weather,
  SUM(CASE WHEN Holiday_Promotion IS NULL THEN 1 ELSE 0 END) AS Null_Holiday,
  SUM(CASE WHEN Competitor_Pricing IS NULL THEN 1 ELSE 0 END) AS Null_Competitor_Pricing,
  SUM(CASE WHEN Seasonality IS NULL THEN 1 ELSE 0 END) AS Null_Seasonality
FROM inventory_forecasting;

-- Step 1.4: Check for duplicates
SELECT 
  Date, Store_ID, Product_ID, COUNT(*) AS Duplicate_Count
FROM inventory_forecasting
GROUP BY Date, Store_ID, Product_ID
HAVING COUNT(*) > 1;

-- Step 1.5: Check for negative values
SELECT *
FROM inventory_forecasting
WHERE Inventory_Level < 0 
   OR Units_Sold < 0 
   OR Units_Ordered < 0 
   OR Demand_Forecast < 0 
   OR Price < 0 
   OR Discount < 0 
   OR Competitor_Pricing < 0;

-- Step 1.6: Check distinct categorical values
SELECT DISTINCT Region FROM inventory_forecasting;
SELECT DISTINCT Category FROM inventory_forecasting;
SELECT DISTINCT Weather_Condition FROM inventory_forecasting;
SELECT DISTINCT Seasonality FROM inventory_forecasting;


-- 2. EDA

-- Total sales trend by day
SELECT 
  Date, 
  SUM(Units_Sold) AS Total_Units_Sold
FROM inventory_forecasting
GROUP BY Date
ORDER BY Date;

-- Sales volume by product category
SELECT 
  Category, 
  SUM(Units_Sold) AS Total_Units_Sold
FROM inventory_forecasting
GROUP BY Category
ORDER BY Total_Units_Sold DESC;

-- Total sales by region
SELECT 
  Region, 
  SUM(Units_Sold) AS Total_Units_Sold
FROM inventory_forecasting
GROUP BY Region
ORDER BY Total_Units_Sold DESC;

-- Sales volume by store
SELECT 
  Store_ID, 
  SUM(Units_Sold) AS Total_Units_Sold
FROM inventory_forecasting
GROUP BY Store_ID
ORDER BY Total_Units_Sold DESC;

-- Products with highest total sales
SELECT 
  Product_ID, 
  SUM(Units_Sold) AS Total_Sold
FROM inventory_forecasting
GROUP BY Product_ID
ORDER BY Total_Sold DESC
LIMIT 10;

-- Days sold vs total units for product movement classification
SELECT 
  Product_ID,
  COUNT(DISTINCT Date) AS Days_Sold,
  SUM(Units_Sold) AS Total_Units_Sold
FROM inventory_forecasting
GROUP BY Product_ID
ORDER BY Total_Units_Sold DESC;

-- Average gap between forecast and actuals
SELECT 
  ROUND(AVG(ABS(Demand_Forecast - Units_Sold)), 2) AS Avg_Absolute_Error,
  ROUND(AVG((Demand_Forecast - Units_Sold)), 2) AS Avg_Bias,
  ROUND(AVG(Units_Sold), 2) AS Avg_Sales,
  ROUND(AVG(Demand_Forecast), 2) AS Avg_Forecast
FROM inventory_forecasting;

-- Average sales by discount band
SELECT 
  Discount,
  ROUND(AVG(Units_Sold), 2) AS Avg_Units_Sold,
  COUNT(*) AS Record_Count
FROM inventory_forecasting
GROUP BY Discount
ORDER BY Discount;

-- Average sales by weather condition
SELECT 
  Weather_Condition,
  ROUND(AVG(Units_Sold), 2) AS Avg_Units_Sold
FROM inventory_forecasting
GROUP BY Weather_Condition
ORDER BY Avg_Units_Sold DESC;

-- Sales comparison on holidays/promotions
SELECT 
  Holiday_Promotion,
  ROUND(AVG(Units_Sold), 2) AS Avg_Units_Sold,
  COUNT(*) AS Records
FROM inventory_forecasting
GROUP BY Holiday_Promotion;

-- Inventory efficiency: sales vs stock
SELECT 
  Category,
  ROUND(SUM(Units_Sold) / NULLIF(SUM(Inventory_Level), 0), 2) AS Inventory_Turnover
FROM inventory_forecasting
GROUP BY Category
ORDER BY Inventory_Turnover DESC;


-- Step 3: Categorize stock status per row
CREATE TABLE product_status AS
SELECT 
  Date,
  Store_ID,
  Product_ID,
  Category,
  Region,
  Inventory_Level,
  Demand_Forecast,
  Units_Sold,
  -- Categorization Logic
  CASE 
    WHEN Inventory_Level < Demand_Forecast THEN 'Understocked'
    WHEN Inventory_Level > 1.5 * Demand_Forecast THEN 'Overstocked'
    ELSE 'Optimal'
  END AS Stock_Status
FROM inventory_forecasting;

SELECT * FROM product_status LIMIT 100;

-- Step 4: Identify items needing restocking
CREATE TABLE restocking_plan AS
SELECT 
  Date,
  Store_ID,
  Product_ID,
  Inventory_Level,
  Demand_Forecast,
  CASE 
    WHEN Inventory_Level < Demand_Forecast THEN 'Yes'
    ELSE 'No'
  END AS Restock_Required
FROM inventory_forecasting;


-- Stock status summary by category
SELECT 
  Category,
  Stock_Status,
  COUNT(*) AS Occurrences
FROM product_status
GROUP BY Category, Stock_Status
ORDER BY Category, Stock_Status;


