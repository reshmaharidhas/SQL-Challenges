# Loading the tables
SELECT * FROM customers;
SELECT * FROM orders;
SELECT * FROM products;

-- Data Cleaning
UPDATE orders 
SET order_date=STR_TO_DATE(order_date,"%Y-%m-%d");

-- Analysis on cleaned dataset
-- EASY Questions
-- Question 1: How many total customers are in the dataset?
SELECT 
COUNT(customer_id) AS total_customers 
FROM customers;  -- 1200 customers

-- Question 2: How many orders were placed?
SELECT 
COUNT(*) AS total_orders 
FROM orders;  -- 4000 orders

-- Question 3: Which cities have the most customers?
SELECT 
city,COUNT(*) FROM customers 
GROUP BY city 
ORDER BY COUNT(*) DESC 
LIMIT 1;
/*
Sheffield	163
*/

-- Question 4: What are the top 5 most purchased products?
WITH TotalQtyProductsOrderedCTE AS (
	SELECT 
    product_id,SUM(quantity) AS total_qty 
    FROM orders 
    GROUP BY product_id
),
JoinProductNameCTE AS (
	SELECT 
    TotalQtyProductsOrderedCTE.product_id,
    TotalQtyProductsOrderedCTE.total_qty,products.product_name 
    FROM TotalQtyProductsOrderedCTE INNER JOIN products 
    ON TotalQtyProductsOrderedCTE.product_id=products.product_id
)
SELECT 
product_id,total_qty,
LEFT(product_name,LENGTH(product_name)-2) AS product_name 
FROM JoinProductNameCTE 
ORDER BY total_qty DESC 
LIMIT 5;
/*
P055	201	Monitor 
P060	193	Wireless Mouse 
P018	191	Bluetooth Speaker 
P071	178	Water Bottle 
P067	178	Face Cream 
*/

-- MEDIUM Questions
-- Question 1: What is the total revenue generated?
WITH JoinOrderProductsCTE AS (
	SELECT 
    orders.product_id,orders.quantity,products.price 
    FROM orders INNER JOIN products 
    ON orders.product_id=products.product_id
),
RevenueCTE AS (
	SELECT 
    *,(quantity*price) AS revenue 
    FROM JoinOrderProductsCTE
)
SELECT 
ROUND(SUM(revenue),2) AS revenue_generated 
FROM RevenueCTE;
/*
1644817.71
*/

-- Question 2: Which product category generates the most revenue?
WITH OrdersProductsCTE AS (
	SELECT 
    orders.product_id,orders.quantity,products.category,products.price 
    FROM orders INNER JOIN products 
    ON orders.product_id=products.product_id
),
RevenueCTE AS (
	SELECT 
    *,(quantity*price) AS revenue 
    FROM OrdersProductsCTE
)
SELECT 
category,
ROUND(SUM(revenue),2) AS revenue_generated 
FROM RevenueCTE 
GROUP BY category 
ORDER BY revenue_generated DESC 
LIMIT 1;
/*
Home	473002.14
*/

-- Question 3: What is the average order quantity?
SELECT 
(SUM(quantity)/COUNT(*)) AS avg_order_quantity 
FROM orders; -- 2.97

-- Question 4: Which cities generate the most revenue?
WITH CustomerOrdersCTE AS (
	SELECT 
    customers.customer_id,customers.city,orders.product_id,orders.quantity 
    FROM customers INNER JOIN orders 
    ON customers.customer_id=orders.customer_id
),
RevenueCTE AS (
	SELECT 
    CustomerOrdersCTE.*,products.price,(quantity*price) AS revenue 
    FROM CustomerOrdersCTE INNER JOIN products 
    ON CustomerOrdersCTE.product_id=products.product_id
)
SELECT city,ROUND(SUM(revenue),2) AS revenue_generated 
FROM RevenueCTE 
GROUP BY city 
ORDER BY SUM(revenue) DESC 
LIMIT 1;
/*
Sheffield	233607.88
*/

-- HARD Questions
-- Question 1: Who are the top 10 highest spending customers?
WITH CustomerOrdersCTE AS (
	SELECT 
    customers.customer_id,orders.product_id,orders.quantity 
    FROM customers INNER JOIN orders 
    ON customers.customer_id=orders.customer_id
),
RevenueCTE AS (
	SELECT 
    CustomerOrdersCTE.*,products.price,(quantity*price) AS revenue 
    FROM CustomerOrdersCTE INNER JOIN products 
    ON CustomerOrdersCTE.product_id=products.product_id
)
SELECT 
customer_id,ROUND(SUM(revenue),2) AS money_spend 
FROM RevenueCTE 
GROUP BY customer_id 
ORDER BY SUM(revenue) DESC 
LIMIT 10;
/*
C0299	5124.21
C0094	5078.51
C0588	4874.3
C0826	4685.22
C0334	4515.14
C0291	4508.31
C0765	4505.37
C0157	4459.55
C1167	4425.53
C0674	4356.89
*/

-- Question 2: Which month has the highest sales?
WITH RevenueCTE AS (	
	SELECT 
    orders.product_id,
    EXTRACT(MONTH FROM orders.order_date) AS order_month,
    orders.quantity,products.price,
    (quantity*price) AS revenue 
    FROM orders INNER JOIN products 
    ON orders.product_id=products.product_id
)
SELECT 
order_month,
ROUND(SUM(revenue),2) AS revenue_generated 
FROM RevenueCTE 
GROUP BY order_month 
ORDER BY revenue_generated DESC 
LIMIT 1;
/*
1	236205.87
*/

-- Question 3: What is the average spending per customer?
WITH RevenueCTE AS (
	SELECT 
    orders.customer_id,orders.quantity,products.price,(quantity*price) AS revenue 
    FROM orders INNER JOIN products 
    ON orders.product_id=products.product_id
),
GroupCustomersRevenueCTE AS (
	SELECT 
    customer_id,SUM(revenue) AS total_revenue 
    FROM RevenueCTE 
    GROUP BY customer_id
)
SELECT 
ROUND(SUM(total_revenue)/COUNT(customer_id),2) AS avg_spending_per_customer 
FROM GroupCustomersRevenueCTE;
/*
1431.52
*/

-- Question 4: Which product category sells the most units?
WITH OrdersCategoryCTE AS (
	SELECT 
    orders.product_id,orders.quantity,products.category 
    FROM orders INNER JOIN products 
    ON orders.product_id=products.product_id
)
SELECT 
category,
SUM(quantity) AS total_quantity 
FROM OrdersCategoryCTE 
GROUP BY category 
ORDER BY SUM(quantity) DESC 
LIMIT 1;
/*
Sports	3250
*/

-- Question 5: What is the most common payment method?
SELECT 
payment_method,COUNT(*) AS total_orders 
FROM orders 
GROUP BY payment_method 
ORDER BY COUNT(*) DESC;
/*
Cash	1362
Card	1345
Online	1293
*/
-- Cash is the most sought payment method.