SELECT * FROM ecommerce_dashboard.orders;

-- renaming columns
ALTER TABLE orders
CHANGE `ORDER DATE` `ORDER_DATE` DATE;
ALTER TABLE orders
CHANGE `Order ID` `ORDER_ID` TEXT;
ALTER TABLE orders
CHANGE `CustomerName` `Customer_Name` TEXT;
ALTER TABLE details
CHANGE `Order ID` `ORDER_ID` TEXT;
ALTER TABLE details
CHANGE `Sub-category` `Sub_category` TEXT;
ALTER TABLE details
CHANGE `PaymentMode` `Payment_mode` TEXT;

-- Total Profit
SELECT SUM(Profit) AS Total_Profit FROM details;
-- Total Orders
SELECT COUNT(DISTINCT Order_ID) AS Total_Orders FROM orders;
-- Average Order Value
SELECT SUM(Amount) / COUNT(DISTINCT Order_ID) AS Avg_Order_Value FROM details;


-- Sales by Month
CREATE VIEW monthly_revenue AS
SELECT 
  DATE_FORMAT(ORDER_DATE, '%Y-%m') AS Month,
  SUM(Amount) AS Monthly_Revenue
FROM orders o
JOIN details d ON o.ORDER_ID = d.Order_ID
GROUP BY Month
ORDER BY Month;
-- select * from monthly_revenue;

-- Profit by Quarter
CREATE VIEW quarterly_profit AS
SELECT 
  QUARTER(ORDER_DATE) AS Quarter,
  SUM(Profit) AS TotalProfit
FROM orders o
JOIN details d ON o.ORDER_ID = d.Order_ID
GROUP BY QUARTER(ORDER_DATE);
SELECT * FROM quarterly_profit;

-- Sales by State
CREATE VIEW Statewise_Profit AS
SELECT 
  o.State,
  SUM(d.Amount) AS Sales,
  SUM(d.Profit) AS Profit
FROM orders o
JOIN details d ON o.ORDER_ID = d.Order_ID
GROUP BY o.State
ORDER BY Sales DESC;
SELECT * FROM Statewise_Profit;

-- SALES and PROFIT by category
CREATE VIEW Category_Sales_Profit AS
SELECT 
  Category, 
  SUM(Amount) AS Sales,
  SUM(Profit) AS Profit
FROM details
GROUP BY Category;
SELECT* FROM Category_Sales_Profit;


-- Profit Margin by Sub-Category
CREATE VIEW Profit_Product AS
SELECT 
  Sub_category,
  ROUND(SUM(Profit) / SUM(Amount) * 100, 2) AS Profit_Margin
FROM details
GROUP BY Sub_category;
SELECT * FROM Profit_Product;


-- Revenue by Payment Mode
CREATE VIEW PaymentMode_Revenue AS
SELECT 
  Payment_Mode,
  SUM(Amount) AS Revenue
FROM details
GROUP BY Payment_Mode;
SELECT*FROM PaymentMode_Revenue;


-- Top 5 Customers by Revenue
CREATE VIEW top_customers AS
SELECT 
  o.Customer_Name,
  SUM(d.Amount) AS TotalSpent
FROM orders o
JOIN details d ON o.ORDER_ID = d.Order_ID
GROUP BY o.Customer_Name
ORDER BY TotalSpent DESC
LIMIT 5;
SELECT * FROM top_customers;

-- Repeat Customers
CREATE VIEW Repeat_customers AS
SELECT 
  Customer_Name,
  COUNT(DISTINCT o.ORDER_ID) AS NumOrders
FROM orders o
GROUP BY Customer_Name
HAVING NumOrders > 1;
SELECT * FROM Repeat_customers;
SELECT 
  ROUND(
    (SELECT COUNT(*) FROM Repeat_customers) * 100.0 / 
    (SELECT COUNT(DISTINCT Customer_Name) FROM orders), 
    2
  ) AS Percentage_Repeat_Customers;
  

-- Citywise-Revenue
CREATE VIEW citywise_revenue AS
SELECT 
  o.City,
  SUM(d.Amount) AS Revenue
FROM orders o
JOIN details d ON o.ORDER_ID = d.Order_ID
GROUP BY o.city
ORDER BY Revenue DESC;
-- LIMIT 5;


-- QUARTER, CATEGORY WISE REVENUE
CREATE VIEW Q_Cat_Rev AS
SELECT 
  CONCAT('Q', q.Quarter) AS Quarter,
  q.Category,
  ROUND(q.Category_Amount * 100.0 / tq.Total_Amount, 2) AS Category_Revenue_Percentage
FROM (
    SELECT 
      QUARTER(o.ORDER_DATE) AS Quarter,
      d.Category,
      SUM(d.Amount) AS Category_Amount
    FROM orders o
    JOIN details d ON o.ORDER_ID = d.Order_ID
    GROUP BY QUARTER(o.ORDER_DATE), d.Category
) AS q
JOIN (
    SELECT 
      QUARTER(o.ORDER_DATE) AS Quarter,
      SUM(d.Amount) AS Total_Amount
    FROM orders o
    JOIN details d ON o.ORDER_ID = d.Order_ID
    GROUP BY QUARTER(o.ORDER_DATE)
) AS tq
ON q.Quarter = tq.Quarter;

SELECT * FROM Q_Cat_Rev;





