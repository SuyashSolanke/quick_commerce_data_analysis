-- Part 1: The Discount Hook
-- What is the overall percentage of orders placed with a discount versus without a discount?
SELECT 
   COUNT(order_id) AS total_orders,
   ROUND(100*COUNT(CASE WHEN discount_applied = 0 THEN order_id END)
   /COUNT(order_id), 2) AS non_discounted_orders_pct,
   ROUND(100*COUNT(CASE WHEN discount_applied = 1 THEN order_id END)
   /COUNT(order_id), 2) AS discounted_orders_pct
FROM fact_orders;
   
-- total_orders		non_discounted_orders_pct	discounted_orders_pct
-- 947752			59.0						40.0

-- What is the Average Order Value (AOV) for discounted orders compared to non-discounted orders?
SELECT 
   discount_applied,
   COUNT(order_id) AS total_orders,
   SUM(order_value) AS total_revenue,
   ROUND(AVG(order_value), 2) AS AOV
FROM fact_orders
GROUP BY discount_applied;
   
-- discount_applied	total_orders	total_revenue	AOV
-- 0				567906			270560159		476.0
-- 1				379846			270522838		712.0

-- Do discounted orders contain a higher average item count per basket?
SELECT 
   discount_applied,
   COUNT(order_id) AS total_orders,
   SUM(items_count) AS total_items_sold,
   ROUND(AVG(items_count * 1.0), 0) AS avg_items_per_basket
FROM fact_orders
GROUP BY discount_applied;
	
-- 	discount_applied	total_orders	total_items_sold	avg_items_per_basket
--  0					567906			5854258				10.0
--  1					379846			3920185				10.0

-- Which specific product categories see the highest volume of discounted purchases?
SELECT 
	dpc.category_name AS product_category,
	COUNT(DISTINCT fo.order_id) AS discounted_purchases
FROM fact_orders fo
LEFT JOIN dim_product_category dpc ON
fo.product_category_id = dpc.product_category_id
WHERE fo.discount_applied = 1
GROUP BY dpc.category_name
ORDER BY discounted_purchases DESC;

-- product_category		discounted_purchases
-- Dairy				54638
-- Groceries			54485
-- Beverages			54343

-- Part 2: The Delivery Rush
-- What is the average delivery time (in minutes) for discounted orders versus non-discounted orders?
   SELECT
	   discount_applied,
	   ROUND(AVG(delivery_time_min), 2) AS avg_delivery_time_min
   FROM fact_orders
   GROUP BY discount_applied;
   
-- discount_applied		avg_delivery_time_min
-- 0					16.51
-- 1					16.5

-- How does delivery time change as the delivery distance (in kilometers) increases?
SELECT 
	CASE 
        WHEN distance_km < 5 THEN '0 - 5 km'
        WHEN distance_km BETWEEN 5 AND 10 THEN '5 - 10 km'
		WHEN distance_km BETWEEN 10.01 AND 15 THEN '10 - 15 km'
        ELSE '15+ km'
    END AS distance_group,
	ROUND(AVG(distance_km), 1) AS avg_distance_km,
	ROUND(AVG(delivery_time_min), 2) AS avg_delivery_time_mins
FROM fact_orders
GROUP BY 1
ORDER BY avg_distance_km DESC;

-- distance_group	avg_distance_km		avg_delivery_time_mins
-- 10 - 15 km		12.5				19.27
-- 5 - 10 km		7.5					16.33
-- 0 - 5 km			2.7					13.64

-- What is the average delivery partner rating on orders delivered under 15 minutes versus over 30 minutes?
SELECT 
	CASE 
        WHEN delivery_time_min < 15 THEN 'under 15 min'
        ELSE '30+ min'
	END AS delivery_time,
	ROUND(AVG(delivery_partner_rating), 2) AS avg_delivery_partner_rating
FROM fact_orders
GROUP BY 1;

-- delivery_time	avg_delivery_partner_rating
-- 30+ min			3.8
-- under 15 min		3.8

-- Is there a direct drop in overall customer rating when delivery time exceeds the average threshold?
SELECT
    customer_rating AS customer_ratings,
    ROUND(AVG(delivery_time_min), 2) AS avg_delivery_time_min
FROM fact_orders
WHERE delivery_time_min > (SELECT ROUND(AVG(delivery_time_min), 2) FROM fact_orders)
GROUP BY customer_rating
ORDER BY avg_delivery_time_min DESC;

-- customer_ratings		avg_delivery_time_min
-- 1					21.91
-- 3					21.6
-- 2					21.6
-- 4					21.56
-- 5					21.14

-- Which cities experience the longest average delivery times during peak order volumes? OR
-- When every city is flooded with orders, which city is the slowest?
SELECT 
	dl.city_name,
	COUNT(fo.order_id) AS total_orders,
	ROUND(AVG(delivery_time_min), 2) AS avg_delivery_speed
FROM fact_orders fo
JOIN dim_location dl ON
fo.location_id = dl.location_id
GROUP BY dl.city_name
ORDER BY avg_delivery_speed DESC
LIMIT 5;

-- city_name	total_orders	avg_delivery_speed
-- Haridwar		78939			27.55
-- Jaipur		78879			20.55
-- Mumbai		79056			17.52
-- Bengluru		78949			16.52
-- Amritsar		79057			15.57

-- Part 3: Company Performance
-- Which quick commerce company (e.g., Zepto, Blinkit, Swiggy Instamart) processes the highest total volume of orders?
SELECT
	dc.company_name,
	COUNT(fo.order_id) AS total_orders
FROM fact_orders fo
JOIN dim_company dc ON
fo.company_id = dc.company_id
GROUP BY dc.company_name
ORDER BY total_orders DESC
LIMIT 5;

-- company_name			total_orders
-- Flipkart Minutes		118965
-- Blinkit				118887	
-- Zepto				118565
-- Swiggy Instamart		118475
-- Dunzo				118463

-- What is the average order value and gross revenue generated by each company?
SELECT
	dc.company_name,
	COUNT(fo.order_id) AS total_orders,
	ROUND(SUM(fo.order_value), 2) AS gross_revenue,
    ROUND(AVG(fo.order_value), 2) AS average_order_value
FROM fact_orders fo
JOIN dim_company dc ON
fo.company_id = dc.company_id
GROUP BY dc.company_name
ORDER BY gross_revenue DESC;

-- company_name			total_orders	gross_revenue	average_order_value
-- Swiggy Instamart		118475			76407756.0		644.93
-- Blinkit				118887			72499575.0		609.82
-- Zepto				118565			70339672.0		593.26
-- Big Basket			118047			67884762.0		575.07
-- Flipkart Minutes		118965			66998289.0		563.18
-- Amazon Now			118083			65832504.0		557.51
-- Dunzo				118463			64007579.0		540.32
-- Jio Mart				118267			57112860.0		482.91

-- Which company relies most heavily on discounts to drive its sales volume?
SELECT
	dc.company_name,
	SUM(CASE WHEN fo.discount_applied = 1 THEN 1 ELSE 0 END) AS discounted_orders,
    ROUND((100.0 * SUM(CASE WHEN fo.discount_applied = 1 THEN 1 ELSE 0 END)) 
	/ COUNT(fo.order_id), 2) AS discount_reliance_pct
FROM fact_orders fo
JOIN dim_company dc ON
fo.company_id = dc.company_id
GROUP BY dc.company_name
ORDER BY discount_reliance_pct DESC;

-- company_name		discounted_orders	discount_reliance_pct
-- Jio Mart			47625				40.27
-- Amazon Now		47550				40.27
-- Zepto			47680				40.21
-- Blinkit			47709				40.13
-- Dunzo			47472				40.07
-- Big Basket		47240				40.02
-- Flipkart Minutes	47588				40.0
-- Swiggy Instamart	46982				39.66

-- How do delivery times compare across different companies for the same distance ranges?
SELECT 
    dc.company_name,
    CASE 
        WHEN fo.distance_km <= 2 THEN '1. Short (0-2 km)'
        WHEN fo.distance_km > 2 AND fo.distance_km <= 5 THEN '2. Medium (2-5 km)'
        WHEN fo.distance_km > 5 AND fo.distance_km <= 10 THEN '3. Long (5-10 km)'
        ELSE '4. Very Long (>10 km)'
    END AS distance_range,
    COUNT(fo.order_id) AS total_orders,
    ROUND(AVG(fo.delivery_time_min), 2) AS avg_delivery_time_min
FROM fact_orders fo
JOIN dim_company dc 
    ON fo.company_id = dc.company_id
GROUP BY dc.company_name, distance_range
ORDER BY distance_range, avg_delivery_time_min;

-- company_name		distance_range			total_orders	avg_delivery_time_min
-- Zepto			1. Short (0-2 km)		12810			6.59
-- Dunzo			1. Short (0-2 km)		12774			10.56
-- Blinkit			1. Short (0-2 km)		12748			11.47
-- Swiggy Instamart	1. Short (0-2 km)		12701			12.43
-- Flipkart Minutes	1. Short (0-2 km)		12735			13.31
-- Big Basket		1. Short (0-2 km)		12629			14.27
-- Amazon Now		1. Short (0-2 km)		12682			15.15
-- Jio Mart			1. Short (0-2 km)		12570			19.08
-- Zepto			2. Medium (2-5 km)		24525			7.4
-- Dunzo			2. Medium (2-5 km)		24336			11.87
-- Blinkit			2. Medium (2-5 km)		24719			12.72
-- Swiggy Instamart	2. Medium (2-5 km)		24543			13.67
-- Flipkart Minutes	2. Medium (2-5 km)		24566			14.59
-- Big Basket		2. Medium (2-5 km)		24546			15.55
-- Amazon Now		2. Medium (2-5 km)		24426			16.5
-- Jio Mart			2. Medium (2-5 km)		24437			20.52
-- Zepto			3. Long (5-10 km)		40919			9.45
-- Dunzo			3. Long (5-10 km)		40940			14.0
-- Blinkit			3. Long (5-10 km)		40781			15.0
-- Swiggy Instamart	3. Long (5-10 km)		40780			15.88
-- Flipkart Minutes	3. Long (5-10 km)		40703			16.85
-- Big Basket		3. Long (5-10 km)		40675			17.88
-- Amazon Now		3. Long (5-10 km)		40938			18.87
-- Jio Mart			3. Long (5-10 km)		41243			22.89
-- Zepto			4. Very Long (>10 km)	40311			12.18
-- Dunzo			4. Very Long (>10 km)	40413			16.88
-- Blinkit			4. Very Long (>10 km)	40639			17.84
-- Swiggy Instamart	4. Very Long (>10 km)	40451			18.87
-- Flipkart Minutes	4. Very Long (>10 km)	40961			19.88
-- Big Basket		4. Very Long (>10 km)	40197			20.87
-- Amazon Now		4. Very Long (>10 km)	40037			21.83
-- Jio Mart			4. Very Long (>10 km)	40017			25.91

-- Which company maintains the highest average customer and delivery partner ratings?
SELECT
	dc.company_name,
	ROUND(AVG(fo.customer_rating), 2) AS avg_customer_rating,
	ROUND(AVG(fo.delivery_partner_rating), 2) AS avg_delivery_partner_rating
FROM fact_orders fo
JOIN dim_company dc ON
fo.company_id = dc.company_id
GROUP BY dc.company_name
ORDER BY avg_customer_rating DESC, avg_delivery_partner_rating DESC;

-- company_name		avg_customer_rating		avg_delivery_partner_rating
-- Blinkit			3.58					3.8


-- Part 4: The Strategic Decision
-- Which platform achieves the best balance between fast delivery times and high customer ratings?

SELECT
	dc.company_name AS platform,
	ROUND(AVG(fo.delivery_time_min), 2) AS avg_delivery_time_min,
	ROUND(AVG(fo.customer_rating), 2) AS avg_customer_rating,
	ROUND(AVG(fo.customer_rating) / AVG(fo.delivery_time_min), 3) AS efficiency_score
FROM fact_orders fo
JOIN dim_company dc ON
fo.company_id = dc.company_id
GROUP BY dc.company_name
ORDER BY efficiency_score DESC;

-- platform		avg_delivery_time_min	avg_customer_rating		efficiency_score
-- Zepto		9.64					3.2						0.332

-- Are discounts successfully driving higher revenue per order, or are they simply shrinking profit margins?

SELECT 
	discount_applied,
	ROUND(AVG(order_value), 2) AS revenue_per_order
FROM fact_orders
GROUP BY discount_applied;

-- discount_applied		revenue_per_order
-- 0					476.42
-- 1					712.19

-- What is the optimal delivery distance radius where customer ratings remain consistently high?
SELECT 
    CASE 
        WHEN distance_km <= 2 THEN '1. 0 - 2 km (Local)'
        WHEN distance_km > 2 AND distance_km <= 5 THEN '2. 2 - 5 km (Short)'
        WHEN distance_km > 5 AND distance_km <= 8 THEN '3. 5 - 8 km (Medium)'
        WHEN distance_km > 8 AND distance_km <= 12 THEN '4. 8 - 12 km (Long)'
        ELSE '5. > 12 km (Far Out)'
    END AS distance_radius,
    COUNT(order_id) AS total_orders,
    ROUND(AVG(delivery_time_min), 2) AS avg_delivery_time_min,
    ROUND(AVG(customer_rating), 2) AS avg_customer_rating
FROM fact_orders
GROUP BY distance_radius
ORDER BY distance_radius ASC;

-- distance_radius		total_orders	avg_delivery_time_min	avg_customer_rating
-- 1. 0 - 2 km (Local)	101649			12.84					3.04
-- 2. 2 - 5 km (Short)	196098			14.1					3.05
-- 3. 5 - 8 km (Medium)	196175			15.77					3.04
-- 4. 8 - 12 km (Long)	261189			17.8					3.04
-- 5. > 12 km (Far Out)	192641			19.89					3.04

-- Which product categories generate the highest total revenue with the lowest discount usage?
SELECT 
    dp.category_name,
    ROUND(SUM(fo.order_value), 2) AS total_revenue,
    -- Percentage of orders in this category where a discount was applied
    ROUND((100.0 * SUM(CASE WHEN fo.discount_applied = 1 THEN 1 ELSE 0 END)) / COUNT(fo.order_id), 2) 
	AS discount_usage_pct
FROM fact_orders fo
JOIN dim_product_category dp 
    ON fo.product_category_id = dp.product_category_id
GROUP BY dp.category_name
-- Order by highest revenue first, then lowest discount percentage
ORDER BY total_revenue DESC, discount_usage_pct ASC;

-- category_name		total_revenue	discount_usage_pct
-- Dairy				78062691.0		40.08
-- Groceries			77486339.0		40.15
-- Household			77472827.0		39.95
-- Snacks				77285588.0		40.0
-- Beverages			77032927.0		40.17
-- Personal Care		76966728.0		39.93
-- Fruits & Vegetables	76775897.0		40.27

-- Which specific city and company combination delivers the highest customer satisfaction score?
SELECT 
    dl.city_name,
    dc.company_name,
    COUNT(fo.order_id) AS total_orders,
    ROUND(AVG(fo.customer_rating), 2) AS avg_customer_rating,
    ROUND(AVG(fo.delivery_time_min), 2) AS avg_delivery_time_min,
    -- Composite Score: Rating per minute of delivery (Higher = Better overall service)
    ROUND(AVG(fo.customer_rating) / AVG(fo.delivery_time_min), 4) AS satisfaction_efficiency_score
FROM fact_orders fo
JOIN dim_company dc 
    ON fo.company_id = dc.company_id
JOIN dim_location dl 
    ON fo.location_id = dl.location_id
GROUP BY dl.city_name, dc.company_name
ORDER BY satisfaction_efficiency_score DESC
LIMIT 10;

-- city_name	company_name		total_orders	avg_customer_rating	avg_delivery_time_min	satisfaction_efficiency_score
-- Delhi		Zepto				9958			3.32				5.0						0.6636
-- Delhi		Blinkit				9816			3.66				5.77					0.6354
-- Delhi		Swiggy Instamart	9814			3.37				6.23					0.5406
-- Delhi		Dunzo				10009			2.48				5.43					0.4574
-- Delhi		Flipkart Minutes	10088			3.1					6.8						0.4553
-- Delhi		Big Basket			9759			3.17				7.53					0.4216
-- Bengluru		Zepto				9971			3.6					9.2						0.3912
-- Noida		Zepto				10070			3.21				8.3						0.3865
-- Gurgaon		Zepto				9822			3.2					8.31					0.3854
-- Chennai		Zepto				9899			3.18				8.28					0.3836

