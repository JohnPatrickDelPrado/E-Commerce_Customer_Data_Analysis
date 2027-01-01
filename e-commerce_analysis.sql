-- How do monthly order volume and revenue change over time, and are there seasonal peaks?

SELECT FORMAT(order_purchase_timestamp, 'yyyy-MM') AS month,
COUNT(*) AS orders, SUM(revenue) AS revenue
FROM olist.dbo.orders
GROUP BY FORMAT(order_purchase_timestamp, 'yyyy-MM')
ORDER BY month 

-- On which days and hours do customers place the most orders?

SELECT DATENAME(weekday, order_purchase_timestamp) AS day_name,
DATEPART(hour, order_purchase_timestamp) AS hr,
COUNT(*) AS orders 
FROM olist.dbo.orders
GROUP BY DATENAME(weekday, order_purchase_timestamp),
	DATEPART(hour, order_purchase_timestamp)
ORDER BY orders DESC

-- Which product categories sell the most units, and which bring in the most revenue?

SELECT category, COUNT(*) AS units, SUM(price) AS revenue
FROM olist.dbo.items
GROUP BY category 
ORDER BY revenue DESC

-- How do customers prefer to pay, and does order value differ by payment type?

SELECT payment_type, COUNT(*) AS orders, AVG(paid) AS avg_payment
FROM olist.dbo.payments p JOIN olist.dbo.orders o
ON p.order_id = o.order_id
GROUP BY p.payment_type
ORDER BY orders DESC

-- Do larger purchases tend to be split into more installments?

SELECT p.installments, COUNT(*) AS orders, AVG(p.paid) AS avg_value
FROM olist.dbo.orders o JOIN olist.dbo.payments p 
ON o.order_id = p.order_id
WHERE p.payment_type = 'credit_card'
GROUP BY p.installments 
ORDER BY avg_value DESC

-- Which states and cities have the most customers and the highest average order value?

SELECT customer_state, COUNT(DISTINCT customer_unique_id) AS customers, AVG(revenue) AS avg_order_value
FROM olist.dbo.orders 
GROUP BY customer_state
ORDER BY customers DESC

-- What share of customers order more than once, and how long do they wait before the second order?

WITH ranked AS(
	SELECT customer_unique_id, order_purchase_timestamp AS ts,
	ROW_NUMBER() OVER (PARTITION BY customer_unique_id
						ORDER BY order_purchase_timestamp) AS n,
	LEAD(order_purchase_timestamp) OVER (PARTITION BY customer_unique_id ORDER BY order_purchase_timestamp) AS next_ts FROM olist.dbo.orders)

SELECT 100.0 * COUNT(next_ts) / COUNT(*) AS repeat_pct,
AVG(1.0 * DATEDIFF(day, ts, next_ts)) AS avg_days
FROM ranked WHERE n=1

-- How does late delivery affect review scores?

SELECT o.is_late, COUNT(*) AS orders, AVG(r.review_score) AS avg_score
FROM olist.dbo.orders o JOIN olist.dbo.reviews r ON o.order_id = r.order_id
GROUP BY o.is_late

-- How do freight costs relative to item price vary by state, and are high-freight regions associated with smaller or less frequent orders?

SELECT customer_state,
 100.0 * SUM(freight) / SUM(revenue) AS freight_pct,
 AVG(revenue) AS avg_order_value,
 1.0 * COUNT(*) / COUNT(DISTINCT customer_unique_id)
 AS orders_per_customer
FROM olist.dbo.orders GROUP BY customer_state ORDER BY freight_pct DESC;

-- Can you segment customers by recency, frequency and monetary value (RFM), and which segments contribute the most revenue?--

CREATE OR ALTER VIEW rfm AS
WITH c AS (
 SELECT customer_unique_id, COUNT(*) AS frequency,
 SUM(revenue) AS monetary,
 DATEDIFF(day, MAX(order_purchase_timestamp),
 (SELECT MAX(order_purchase_timestamp) FROM olist.dbo.orders)) AS recency
 FROM olist.dbo.orders GROUP BY customer_unique_id),
s AS (
 SELECT *, NTILE(2) OVER (ORDER BY recency) AS r,
 NTILE(4) OVER (ORDER BY monetary DESC) AS m FROM c)
SELECT *, CASE WHEN frequency > 1 THEN 'Repeat'
 WHEN r = 1 AND m = 1 THEN 'Recent, high spend'
 WHEN r = 1 THEN 'Recent, low spend'
 WHEN m = 1 THEN 'Lapsed, high spend'
 ELSE 'Lapsed, low spend' END AS segment
FROM s;
GO
SELECT segment, COUNT(*) AS customers, SUM(monetary) AS revenue
FROM rfm GROUP BY segment ORDER BY revenue DESC;