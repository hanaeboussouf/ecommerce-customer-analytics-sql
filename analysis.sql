-- E-commerce Sales & Customer Intelligence | SQL
-- Author: Hanae Boussouf
-- Engine: DuckDB
-- Source: https://archive.ics.uci.edu/dataset/352/online+retail
-- Convert the source workbook to online_retail.csv and register it in DuckDB.
-- Run sections in order. Gross metrics include purchases later reversed.

-- 01. Explore and validate the source
SELECT * FROM read_csv_auto('online_retail.csv') LIMIT 10;
CREATE OR REPLACE VIEW retail AS SELECT * FROM read_csv_auto('online_retail.csv');
SELECT COUNT(*) AS total_records FROM retail;

-- 02. Data quality audit (categories may overlap)
SELECT COUNT(*) AS total_records,
 COUNT(*) FILTER (WHERE CustomerID IS NULL) AS missing_customers,
 COUNT(*) FILTER (WHERE Description IS NULL) AS missing_descriptions,
 COUNT(*) FILTER (WHERE Quantity < 0) AS negative_quantities,
 COUNT(*) FILTER (WHERE UnitPrice <= 0) AS invalid_prices
FROM retail;

-- 03. Positive purchase lines; preserve the original source
CREATE OR REPLACE VIEW clean_sales AS
SELECT *, ROUND(Quantity * UnitPrice, 2) AS Revenue
FROM retail WHERE Quantity > 0 AND UnitPrice > 0 AND InvoiceNo NOT LIKE 'C%';
SELECT COUNT(*) AS clean_records FROM clean_sales;

-- 04. Gross sales KPIs
SELECT ROUND(SUM(Revenue),2) AS total_sales,
 COUNT(DISTINCT InvoiceNo) AS total_orders,
 COUNT(DISTINCT CustomerID) AS total_customers,
 ROUND(SUM(Revenue)/COUNT(DISTINCT InvoiceNo),2) AS average_order_value,
 SUM(Quantity) AS units_sold FROM clean_sales;

-- 05. Monthly performance (December 2011 is incomplete)
SELECT STRFTIME(InvoiceDate,'%Y-%m') AS month,
 ROUND(SUM(Revenue),2) AS monthly_sales,
 COUNT(DISTINCT InvoiceNo) AS orders,
 COUNT(DISTINCT CustomerID) AS customers,
 ROUND(SUM(Revenue)/COUNT(DISTINCT InvoiceNo),2) AS average_order_value
FROM clean_sales GROUP BY month ORDER BY month;

-- 06. Month-over-month growth using a CTE and window function
WITH monthly AS (
 SELECT STRFTIME(InvoiceDate,'%Y-%m') AS month, ROUND(SUM(Revenue),2) AS sales
 FROM clean_sales GROUP BY month
)
SELECT month,sales,LAG(sales) OVER (ORDER BY month) AS previous_month_sales,
 ROUND((sales-LAG(sales) OVER (ORDER BY month))/NULLIF(LAG(sales) OVER (ORDER BY month),0)*100,2) AS growth_percentage
FROM monthly ORDER BY month;

-- 07. Geographic performance; revenue share uses all markets
SELECT Country,ROUND(SUM(Revenue),2) AS total_sales,
 COUNT(DISTINCT InvoiceNo) AS total_orders,COUNT(DISTINCT CustomerID) AS total_customers,
 ROUND(SUM(Revenue)/COUNT(DISTINCT InvoiceNo),2) AS average_order_value,
 ROUND(SUM(Revenue)*100.0/SUM(SUM(Revenue)) OVER (),2) AS revenue_share_pct
FROM clean_sales GROUP BY Country ORDER BY total_sales DESC LIMIT 10;

-- 08. Stock-code ranking (includes postage and administrative codes)
SELECT StockCode,MAX(Description) AS product_name,SUM(Quantity) AS units_sold,
 ROUND(SUM(Revenue),2) AS total_sales,COUNT(DISTINCT InvoiceNo) AS total_orders,
 COUNT(DISTINCT CustomerID) AS unique_customers
FROM clean_sales WHERE Description IS NOT NULL GROUP BY StockCode
ORDER BY total_sales DESC LIMIT 15;

-- 09. Investigate the unusual order and its reversal
SELECT InvoiceNo,StockCode,Description,Quantity,UnitPrice,InvoiceDate,CustomerID,Country,
 ROUND(Quantity*UnitPrice,2) AS transaction_value
FROM retail WHERE StockCode='23843' ORDER BY InvoiceDate;

-- 10. Estimated net sales; negative quantities may include adjustments
SELECT ROUND(SUM(CASE WHEN Quantity>0 AND InvoiceNo NOT LIKE 'C%' THEN Quantity*UnitPrice ELSE 0 END),2) AS gross_sales,
 ROUND(SUM(CASE WHEN Quantity<0 THEN ABS(Quantity*UnitPrice) ELSE 0 END),2) AS returns_and_cancellations,
 ROUND(SUM(Quantity*UnitPrice),2) AS net_sales,
 ROUND(SUM(CASE WHEN Quantity<0 THEN ABS(Quantity*UnitPrice) ELSE 0 END)*100.0/
 NULLIF(SUM(CASE WHEN Quantity>0 AND InvoiceNo NOT LIKE 'C%' THEN Quantity*UnitPrice ELSE 0 END),0),2) AS return_value_rate_pct
FROM retail WHERE UnitPrice>0;

-- 11. Observed repeat purchasing, not annual retention
WITH customer_orders AS (
 SELECT CustomerID,COUNT(DISTINCT InvoiceNo) AS number_of_orders
 FROM clean_sales WHERE CustomerID IS NOT NULL GROUP BY CustomerID
)
SELECT COUNT(*) AS total_customers,
 COUNT(CASE WHEN number_of_orders=1 THEN 1 END) AS one_time_customers,
 COUNT(CASE WHEN number_of_orders>1 THEN 1 END) AS repeat_customers,
 ROUND(COUNT(CASE WHEN number_of_orders>1 THEN 1 END)*100.0/COUNT(*),2) AS repeat_purchase_rate,
 ROUND(AVG(number_of_orders),2) AS average_orders_per_customer FROM customer_orders;

-- 12. RFM metrics: reference date is the day after the dataset ends.
-- Recency and frequency include positive purchases later cancelled; monetary is net.
CREATE OR REPLACE VIEW customer_rfm AS
WITH purchases AS (
 SELECT CustomerID,DATE_DIFF('day',MAX(InvoiceDate),DATE '2011-12-10') AS recency,
 COUNT(DISTINCT InvoiceNo) AS frequency
 FROM clean_sales WHERE CustomerID IS NOT NULL GROUP BY CustomerID
), spending AS (
 SELECT CustomerID,ROUND(SUM(Quantity*UnitPrice),2) AS monetary
 FROM retail WHERE CustomerID IS NOT NULL AND UnitPrice>0 GROUP BY CustomerID
)
SELECT p.CustomerID,p.recency,p.frequency,s.monetary
FROM purchases p JOIN spending s ON p.CustomerID=s.CustomerID;
SELECT * FROM customer_rfm ORDER BY monetary DESC LIMIT 10;

-- 13. Rule-based RFM segmentation; thresholds are illustrative, not validated.
CREATE OR REPLACE VIEW customer_segments AS
SELECT *, CASE
 WHEN monetary<=0 THEN 'Non-positive net value'
 WHEN recency<=30 AND frequency>=10 AND monetary>=2000 THEN 'Champions'
 WHEN recency<=90 AND frequency>=5 THEN 'Loyal Customers'
 WHEN recency<=30 AND frequency=1 THEN 'New Customers'
 WHEN recency<=90 THEN 'Potential Loyalists'
 WHEN recency>90 AND frequency>=5 THEN 'At Risk'
 WHEN recency>180 THEN 'Inactive Customers'
 ELSE 'Need Attention' END AS segment
FROM customer_rfm;

SELECT segment,COUNT(*) AS customers,
 ROUND(COUNT(*)*100.0/SUM(COUNT(*)) OVER (),2) AS customer_pct,
 ROUND(SUM(monetary),2) AS total_revenue,
 ROUND(AVG(monetary),2) AS average_customer_value
FROM customer_segments GROUP BY segment ORDER BY total_revenue DESC;
