USE superstore;

-- 1. Sales Performance Analysis

-- 	What is the total revenue, total profit and total quantity sold by the company?
SELECT ROUND(SUM(sales),2) AS 'Total_Sales', 
ROUND(SUM(profit),2) AS 'Total_Profit',
 ROUND(SUM(quantity),2) AS 'Total_Quantity'
 FROM superstore_cleaned;
 
 -- How are sales and profit performing year over year
 SELECT YEAR(order_date) ,ROUND(SUM(sales),2) AS Sales, ROUND(SUM(profit),2) AS Profit FROM superstore_cleaned
 GROUP BY YEAR(order_date);
 
 -- Which months generate the highest and lowest sales? 
 SELECT MONTH(order_date) AS Month_Num,
 MONTHNAME(order_date) AS Month_name , 
 ROUND(SUM(sales),2) AS sales FROM superstore_cleaned
 
 GROUP BY MONTHNAME(order_date), MONTH(order_date)
 ORDER BY Month_Num;
 
 -- Which region contributes the highest percentage of total revenue?	
 SELECT region , ROUND(SUM(sales),2) AS Total_Sales FROM superstore_cleaned
 GROUP BY region
 ORDER BY Total_Sales ;
 
 -- Which customer segment generates the highest revenue and profit?
 SELECT segment, 
 ROUND(SUM(sales),2) AS Total_Revanue , 
 ROUND(SUM(profit),2) AS Total_Profit FROM superstore_cleaned
 GROUP BY segment
 ORDER BY Total_Revanue desc;
 
 -- 2. Profitability & Discount Analysis
 
 -- Which product category generates the highest profit and profit margin?
 SELECT category,
 ROUND(SUM(profit),2) AS Total_Profit ,
 ROUND(SUM(profit)*100 / SUM(sales),2) AS Profit_Margin
 FROM superstore_cleaned
 GROUP BY category
 ORDER BY Total_Profit DESC;
 
 
 -- Contribution Percentages
 SELECT category ,ROUND(SUM(profit),2) AS Total_Profit,
 ROUND(SUM(profit)*100 / (SELECT SUM(profit) FROM superstore_cleaned),2) AS Profit_Margin
 FROM superstore_cleaned
 GROUP BY category
 ORDER BY Total_Profit DESC;
 
 -- Which sub-categories are generating negative profit?
 WITH Negative_profit AS (
 SELECT sub_category , ROUND(SUM(sales),2) AS Total_Saales , ROUND(SUM(profit),2) AS Total_Profit FROM superstore_cleaned
 GROUP BY sub_category
 ) 
 
SELECT sub_category , Total_Profit FROM Negative_profit
WHERE Total_Profit < 0
ORDER BY Total_Profit ASC;

-- How does discount impact sales and profitability?
SELECT 
CONCAT(discount*100 ,'%') AS Discount , 
COUNT(DISTINCT order_id) AS Total_Orders,
ROUND(SUM(sales),2) AS Total_Sales , 
ROUND(SUM(profit),2) AS Total_Profit ,
ROUND(
     SUM(profit) * 100 / NULLIF(SUM(sales),0),2
     ) AS Profit_Margin
FROM superstore_cleaned
GROUP BY discount
ORDER BY discount;

-- Which region has the lowest profit margin despite generating high revenue?
SELECT region , ROUND(SUM(sales),2) AS Total_Sales ,
ROUND(
SUM(profit)*100/SUM(sales),2
) AS Profit_Margin

From superstore_cleaned
GROUP BY region
ORDER BY Profit_Margin
;

-- 	Which products have high sales but low or negative profit?
SELECT product_name , ROUND(SUM(sales),2) AS Total_Sales , ROUND(SUM(profit),2) AS Total_Profit FROM superstore_cleaned
GROUP BY product_name
HAVING Total_Profit <= 0
ORDER BY Total_Sales DESC;

-- CTE
WITH High_Sales_Negative_Profit AS (
SELECT product_name , 
ROUND(SUM(sales),2) AS Total_Sales ,
ROUND(SUM(profit),2) AS Total_Profit
FROM superstore_cleaned
GROUP BY product_name
)

SELECT product_name, Total_Sales, Total_Profit FROM High_Sales_Negative_Profit 
WHERE Total_Profit <=0;

-- Which products have high sales but low or negative profit?

WITH Product_Profit_Analysis AS (
    SELECT
        product_name,
        ROUND(SUM(sales), 2) AS Total_Sales,
        ROUND(SUM(profit), 2) AS Total_Profit,
        ROUND(
            SUM(profit) / NULLIF(SUM(sales), 0) * 100,
            2
        ) AS Profit_Margin_Percentage
    FROM superstore_cleaned
    GROUP BY product_name
)



SELECT
    product_name,
    Total_Sales,
    Total_Profit,
    Profit_Margin_Percentage
FROM Product_Profit_Analysis
WHERE Total_Sales >= 50000
  AND (
      Total_Profit < 0
      OR Profit_Margin_Percentage < 5
  )
ORDER BY Total_Sales DESC;



-- 3. Customer Behaviour Analysis

-- Who are the top 10 customers by total revenue ?
SELECT customer_id, customer_name, ROUND(SUM(sales),2) AS Total_Revanue FROM superstore_cleaned
GROUP BY customer_id, customer_name
ORDER BY Total_Revanue DESC LIMIT 10;

-- Who are the top 10 most profitable customers?
SELECT customer_id , customer_name , ROUND(SUM(sales),2) AS Total_Sales , ROUND(SUM(profit),2) AS Total_Profit FROM superstore_cleaned
GROUP BY customer_id,customer_name
ORDER BY Total_Profit DESC LIMIT 10;

-- Which customers have generated the highest losses?
SELECT customer_id , customer_name , 
ROUND(SUM(sales),2) AS Total_Sales , 
ROUND(SUM(profit),2) AS Total_Profit
FROM superstore_cleaned
GROUP BY customer_id,customer_name
HAVING Total_Profit < 0
ORDER BY Total_Profit ASC LIMIT 1;

-- Which customer segment has the highest average order value?
SELECT segment , COUNT(DISTINCT order_id) AS Total_Orders ,
ROUND(SUM(sales),2) AS Total_Sales ,
ROUND(SUM(profit),2) AS Total_Profit ,
ROUND(
      SUM(sales) / COUNT(DISTINCT order_id),2
  ) AS Average_Total_Values
  
FROM superstore_cleaned
GROUP BY segment
ORDER BY Average_Total_Values DESC;

-- Which customers have placed repeat orders, and how frequently do they purchase? 
-- Average Days Between Orders = Purchase Period / (Total Orders - 1)
SELECT
    customer_id,
    customer_name,
    COUNT(DISTINCT order_id) AS Total_Orders,
    MIN(order_date) AS First_Order_Date,
    MAX(order_date) AS Last_Order_Date,
    DATEDIFF(
        MAX(order_date),
        MIN(order_date)
    ) AS Purchase_Period_Days,

    ROUND(
        DATEDIFF(MAX(order_date), MIN(order_date))
        / NULLIF(COUNT(DISTINCT order_id) - 1, 0),
        2
    ) AS Average_Days_Between_Orders

FROM superstore_cleaned
GROUP BY customer_id, customer_name
HAVING COUNT(DISTINCT order_id) > 1
ORDER BY Total_Orders DESC;


-- me
SELECT customer_name,
customer_id ,
COUNT(DISTINCT order_id) AS Total_Orders,
MIN(order_date) AS First_Order_Date,
MAX(order_date) AS Last_Order_Date,
DATEDIFF(MAX(order_date),MIN(order_date)) AS order_Period_days,

ROUND(
    DATEDIFF(MAX(order_date),MIN(order_date)) / NULLIF(COUNT(DISTINCT order_id)-1,0),2
	) AS Average_Days_Between_Orders 
    
FROM superstore_cleaned
GROUP BY customer_id,customer_name
HAVING COUNT(DISTINCT order_id) > 1
ORDER BY Total_Orders DESC;


SELECT
    customer_id,
    customer_name,
    COUNT(DISTINCT order_id) AS Total_Orders
FROM superstore_cleaned
GROUP BY customer_id, customer_name
HAVING COUNT(DISTINCT order_id) > 1
ORDER BY Total_Orders DESC;


-- 4. Product Performance Analysis

-- What are the top 10 best-selling products by revenue?
SELECT product_name , ROUND(SUM(sales),2)AS Total_Revanue FROM superstore_cleaned
GROUP BY product_name
ORDER BY Total_Revanue desc LIMIT 10;

-- What are the top 10 products by quantity sold?
SELECT product_name , SUM(quantity) AS Total_Quantity FROM superstore_cleaned
GROUP BY product_name
ORDER BY Total_Quantity DESC LIMIT 10;

-- Which product categories and sub-categories contribute the most to total sales?
SELECT category, 
      sub_category, 
      ROUND(SUM(sales),2) AS Total_Sales ,
      ROUND(
          SUM(sales)*100 / (SELECT SUM(sales) FROM superstore_cleaned),2
          ) AS Sales_Contribution_Percentages
FROM superstore_cleaned
GROUP BY category, sub_category
ORDER BY Total_Sales desc ;


-- 5. Operational & Shipping Analysis

-- Which shipping mode has the highest average shipping duration?

SELECT ship_mode , ROUND(AVG(`Ship duration`),2) AS AVG_Ship_Duration FROM superstore_cleaned
GROUP BY ship_mode
ORDER BY  AVG_Ship_Duration DESC;

-- Which regions have the longest average shipping duration, and how does shipping mode affect delivery time?

-- Which regions have the longest average shipping duration,
-- and how does shipping mode affect delivery time?

SELECT
    region,
    ship_mode,
    COUNT(DISTINCT order_id) AS Total_Orders,
    ROUND(AVG(`Ship Duration`), 2) AS Avg_Ship_Duration
FROM superstore_cleaned
GROUP BY region, ship_mode
ORDER BY Avg_Ship_Duration DESC;




