# Loading the tables
SELECT * FROM customers_medium;
SELECT * FROM menu_items;
SELECT * FROM order_items;
SELECT * FROM orders_medium;
SELECT * FROM restaurants;

-- INTERMEDIATE Questions
-- Question 1: How many total orders were placed?
SELECT 
COUNT(order_id) AS total_orders 
FROM orders_medium;  -- 5000 total orders

-- Question 2: Which cities have the most customers?
SELECT city,COUNT(*) AS total_customers 
FROM customers_medium 
GROUP BY city 
ORDER BY COUNT(*) DESC 
LIMIT 1;  -- Bristol city with 270 customers

-- Question 3: Which cuisine types are most common?
SELECT 
cuisine,COUNT(*) AS total_cuisines 
FROM restaurants 
GROUP BY cuisine 
ORDER BY COUNT(*) DESC 
LIMIT 1;
/*
Thai	26
*/

-- Question 4: What are the top restaurants by rating?
SELECT * FROM restaurants 
WHERE rating=(
	SELECT MAX(rating) 
    FROM restaurants
);
/*
R020	Indian	Liverpool	5
R030	Italian	Bristol	5
R115	Chinese	Birmingham	5
*/

-- ANALYTICAL Questions
-- Question 2: Which restaurants generate the most revenue?
WITH RevenueOrdersCTE AS (
	SELECT 
    *,(quantity*price) AS revenue 
    FROM order_items
),
TotalPriceOrderCTE AS (
	SELECT 
    order_id,SUM(revenue) AS total_revenue 
    FROM RevenueOrdersCTE GROUP BY order_id
)
SELECT 
restaurant_id,
ROUND(SUM(total_revenue),2) AS revenue_generated 
FROM TotalPriceOrderCTE INNER JOIN orders_medium 
ON TotalPriceOrderCTE.order_id=orders_medium.order_id 
WHERE orders_medium.status NOT LIKE 'Cancelled' 
GROUP BY restaurant_id 
ORDER BY revenue_generated DESC LIMIT 1;
-- R073 restaurant with 5169.48 as the total revenue generated.

-- Question 3: What are the most ordered menu items?
SELECT 
item_id AS menu_item,SUM(quantity) AS total_quantity_ordered 
FROM order_items 
GROUP BY item_id 
ORDER BY SUM(quantity) DESC 
LIMIT 5;
/*
M0245	102
M0200	100
M0108	98
M0059	94
M0155	93
*/

-- Question 4: Which cities generate the highest revenue?
WITH RevenueCTE AS (
	SELECT 
    *,(quantity*price) AS revenue 
    FROM order_items
),
TotalRevenueCTE AS (
	SELECT 
    order_id,SUM(revenue) AS total_revenue 
    FROM RevenueCTE GROUP BY order_id
),
RestaurantRevenueCTE AS (
	SELECT 
    orders_medium.order_id,TotalRevenueCTE.total_revenue,orders_medium.restaurant_id 
    FROM TotalRevenueCTE INNER JOIN orders_medium 
    ON TotalRevenueCTE.order_id=orders_medium.order_id 
    WHERE status NOT LIKE 'Cancelled'
),
RestaurantCityCTE AS (
	SELECT 
    RestaurantRevenueCTE.*,restaurants.city 
    FROM RestaurantRevenueCTE INNER JOIN restaurants 
    ON RestaurantRevenueCTE.restaurant_id=restaurants.restaurant_id
)
SELECT 
city,SUM(total_revenue) AS total_revenue 
FROM RestaurantCityCTE 
GROUP BY city 
ORDER BY SUM(total_revenue) DESC 
LIMIT 5;
/*
Leeds	75894.85
Liverpool	71663.29999999999
Bristol	60738.830000000016
Manchester	60261.92999999997
Birmingham	55183.37000000001
*/

-- ADVANCED Questions
-- Question 1: What is the average order value per restaurant?
WITH RevenueCTE AS (
	SELECT *,(quantity*price) AS revenue 
    FROM order_items
),
GroupedOrderIdCTE AS (
	SELECT 
    order_id,SUM(revenue) AS total_revenue 
    FROM RevenueCTE 
    GROUP BY order_id
),
RevenueOrdersCTE AS (
	SELECT 
    GroupedOrderIdCTE.*,orders_medium.customer_id,orders_medium.restaurant_id,
    COUNT(*) OVER(PARTITION BY restaurant_id ORDER BY total_revenue) AS countRows 
    FROM GroupedOrderIdCTE INNER JOIN orders_medium 
    ON GroupedOrderIdCTE.order_id=orders_medium.order_id 
    WHERE status NOT LIKE 'Cancelled'
),
RestaurantRevCTE AS (
	SELECT 
    restaurant_id,total_revenue,order_id,customer_id,
    MAX(countRows) OVER(PARTITION BY restaurant_id) AS countRows,
    SUM(total_revenue) OVER(PARTITION BY restaurant_id) AS restaurant_revenue,
    ROW_NUMBER() OVER(PARTITION BY restaurant_id) AS rowNum 
    FROM RevenueOrdersCTE
),
AovPerRestaurantCTE AS (
	SELECT 
    restaurant_id,countRows,restaurant_revenue,
    ROUND((restaurant_revenue/countRows),2) AS avg_order_value_per_restaurant 
    FROM RestaurantRevCTE WHERE rowNum=1
)
SELECT 
restaurant_id,avg_order_value_per_restaurant 
FROM AovPerRestaurantCTE;

-- Question 2: Which customers order most frequently?
SELECT customer_id,COUNT(*) 
FROM orders_medium 
GROUP BY customer_id 
ORDER BY COUNT(*) DESC 
LIMIT 3;
/*
C1065	11
C0860	10
C0801	10
*/

-- Question 3: Which cuisine type generates the most revenue?
WITH RevenueCTE AS (
	SELECT *,(quantity*price) AS revenue 
    FROM order_items
),
GroupedRevenueCTE AS (
	SELECT order_id,SUM(revenue) AS total_revenue 
    FROM RevenueCTE 
    GROUP BY order_id
),
OrdersRestaurantCTE AS (
	SELECT 
    GroupedRevenueCTE.total_revenue,orders_medium.restaurant_id 
    FROM GroupedRevenueCTE INNER JOIN orders_medium 
    ON GroupedRevenueCTE.order_id=orders_medium.order_id 
    WHERE orders_medium.status NOT LIKE 'Cancelled'
),
RestaurantTotalRevenueCTE AS (
	SELECT restaurant_id,SUM(total_revenue) AS restaurant_revenue 
    FROM OrdersRestaurantCTE 
    GROUP BY restaurant_id
),
RevenueCuisineCTE AS (
	SELECT RestaurantTotalRevenueCTE.*,restaurants.cuisine 
    FROM RestaurantTotalRevenueCTE INNER JOIN restaurants 
    ON RestaurantTotalRevenueCTE.restaurant_id=restaurants.restaurant_id
)
SELECT 
cuisine,
ROUND(SUM(restaurant_revenue),2) AS revenue_generated 
FROM RevenueCuisineCTE 
GROUP BY cuisine 
ORDER BY SUM(restaurant_revenue) DESC 
LIMIT 1;
/*
Thai	86894.49
*/

-- Question 4: Which restaurant receives the most orders?
SELECT 
restaurant_id,COUNT(*) AS total_restaurants 
FROM orders_medium 
GROUP BY restaurant_id 
ORDER BY COUNT(*) DESC 
LIMIT 1;
/*
R021	57
*/

-- Question 5: What is the average spending per customer?
WITH RevenueCTE AS (
	SELECT 
    order_id,(quantity*price) AS revenue 
    FROM order_items
),
SumRevenueCTE AS (
	SELECT 
    order_id,SUM(revenue) AS revenue 
    FROM RevenueCTE 
    GROUP BY order_id
),
RevenueOrdersJoinCTE AS (
	SELECT 
    SumRevenueCTE.revenue,orders_medium.customer_id 
    FROM SumRevenueCTE INNER JOIN orders_medium 
    ON SumRevenueCTE.order_id=orders_medium.order_id 
    WHERE status NOT LIKE 'Cancelled'
)
SELECT 
ROUND((SUM(revenue)/COUNT(customer_id)),2) AS avg_spending_per_customer 
FROM RevenueOrdersJoinCTE;
/*
111.67
*/