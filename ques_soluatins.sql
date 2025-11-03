SELECT * FROM customers;
SELECT * FROM orders;
SELECT * FROM riders;
SELECT * FROM restaurants;
SELECT * FROM deliveries;


--Check NULL Values in tables
SELECT COUNT(*) AS NULL_COUNT FROM customers
WHERE customer_ID IS NULL OR register_date IS NULL

SELECT COUNT(*) AS NULL_COUNT FROM orders
WHERE customer_id IS NULL OR resturant_id IS NULL OR order_item IS NULL
OR order_date IS NULL OR order_time IS NULL OR order_status IS NULL OR total_amount IS NULL

SELECT COUNT(*) AS NULL_COUNT FROM riders
WHERE rider_name IS NULL OR sign_up IS NULL 

SELECT COUNT(*) AS NULL_COUNT FROM restaurants
WHERE resturent_name IS NULL OR city IS NULL  OR opening_hours IS NULL

SELECT COUNT(*) AS NULL_COUNT FROM deliveries
WHERE order_id IS NULL OR delivery_status IS NULL OR delivery_time IS NULL
OR rider_id IS NULL 

--NO NULL VALUES FOUND IN ANY OF THE TABLE

--Q-1 WRITE A QUERY TO FIND THE THE TOP 5 MOST FREQUENTLY ORDER ITEMS BY CUSTOMER CALLED Brian Jones IN THE LAST 1 YEAR--

SELECT 
    O.order_item,
    COUNT(O.order_id) AS order_count
FROM 
    [dbo].[customers] AS C
INNER JOIN 
    [dbo].[orders] AS O ON C.customer_id = O.customer_id
WHERE 
    UPPER(C.customer_name) = UPPER('Andrew Lawrence')
    AND O.order_date BETWEEN DATEADD(YEAR, -1, '2025-03-24') AND '2025-03-24'
    AND O.order_item IS NOT NULL
GROUP BY 
    O.order_item
ORDER BY 
    order_count DESC
OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY;


--Q-2-IDENTIFY THE POPULAR TIME SLOT IN WHICH MAXIMUM ORDERS WERE PLACED BASED ON TWO HOURS INTERVELS.
SELECT 
    CAST((DATEPART(HOUR, order_time) / 2) * 2 AS VARCHAR) + ':00-' + 
    CAST(((DATEPART(HOUR, order_time) / 2) * 2 + 2) % 24 AS VARCHAR) + ':00' AS time_slot,
    COUNT(*) AS order_count
FROM 
    [dbo].[orders]
WHERE 
    order_time IS NOT NULL
GROUP BY 
    (DATEPART(HOUR, order_time) / 2) * 2
ORDER BY 
    order_count DESC
OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY;

--Q-3-FIND THE AVERAGE ORDER VALUE PER CUSTOMER WHO HAS PLACED  MORE THAN 22 ORDERS,RETURN CUSTOMER NAME AND AVERAGE ORDER VALUE
--1ST APPROCH
SELECT 
    C.customer_name,
    AVG(O.total_amount) AS average_order_value
FROM 
    [dbo].[orders] AS O
INNER JOIN 
    [dbo].[customers] AS C ON C.customer_id = O.customer_id
WHERE 
    O.total_amount IS NOT NULL
GROUP BY 
    C.customer_ID,
    C.customer_name
HAVING
    COUNT(O.order_id) >=22
ORDER BY 
    average_order_value DESC;

----2ND APPROCH
SELECT C.customer_name,AVG(total_amount) AS AOV
--COUNT(ORDER_ID)
FROM orders AS O
JOIN customers AS C ON C.customer_ID=O.customer_id
GROUP BY C.customer_name,O.customer_id
HAVING COUNT(order_id)>=22
ORDER BY AOV DESC

--Q-4-HIGH VALUE CUSTOMERS: LIST DOWN ALL THE CUSTOMERS WHO HAD ORDERED VALUE MORE THAN 1000,RETURN CUSTOMER NAME AND CUSTOMER ID

SELECT C.customer_name,O.CUSTOMER_ID
--COUNT(ORDER_ID)
FROM orders AS O
JOIN customers AS C ON C.customer_ID=O.customer_id
GROUP BY C.customer_name,O.customer_id
HAVING SUM(total_amount)>6500

--Q-5-ORDER WITHOUT DELIVERY: WRITE A QUERY TO FIND ORDERS THAT WERE PLACED BUT NOT DELIVERED,RETURN EACH RESTURANT NAME,
--CITY AND NUMBER OF NOT DELIVERED ITEMS

SELECT r.resturent_name,r.city,COUNT(*) AS CANCELED_ORDERS FROM ORDERS AS O
LEFT JOIN restaurants AS R ON R.resturnet_id=O.resturant_id
LEFT JOIN deliveries AS D ON D.order_id=O.order_id
WHERE D.delivery_status='NOT DELIVERED'
OR D.order_id IS NULL
GROUP BY R.resturent_name,R.city
ORDER BY CANCELED_ORDERS DESC

--Q-6-RESTAURANT REVENUE RANKING: RANK RESTAURANT BY THERE TOTAL REVENUE FROM THE LAST YEAR INCLUDING THEIR NAME, TOTAL REVENUE AND RANK WITHIN THEIR CITY
SELECT 
    R.resturent_name,
    R.city,
    SUM(O.total_amount) AS total_revenue,
    RANK() OVER (PARTITION BY R.city ORDER BY SUM(O.total_amount) DESC) AS revenue_rank
FROM 
    [dbo].[orders] AS O
INNER JOIN 
    [dbo].[restaurants] AS R ON O.resturant_id = R.resturnet_id
WHERE 
    O.order_date BETWEEN DATEADD(YEAR, -1, '2025-03-24') AND '2025-03-24'
	AND O.TOTAL_AMOUNT IS NOT NULL

GROUP BY 
    --R.resturnet_id,
    R.resturent_name,
    R.city
ORDER BY 
    R.city,
    revenue_rank;

--Q-7-RESTAURANT REVENUE RANKING: RANK TOP 5 RESTAURANT BY THERE TOTAL REVENUE FROM THE LAST YEAR INCLUDING THEIR NAME, TOTAL REVENUE AND RANK WITHIN THEIR CITY

WITH  RANK_TABLE AS
(SELECT 
    R.resturent_name,
    R.city,
    SUM(TOTAL_AMOUNT) AS TOTAL_SALES,
    RANK() OVER(PARTITION BY R.CITY ORDER BY SUM(TOTAL_AMOUNT) DESC) AS RANK
FROM orders AS O
JOIN restaurants AS R ON R.resturnet_id=O.resturant_id
WHERE 
    O.order_date BETWEEN DATEADD(YEAR, -1, '2025-03-24') AND '2025-03-24'
	AND O.TOTAL_AMOUNT IS NOT NULL
GROUP BY R.resturent_name,R.city)
SELECT * FROM RANK_TABLE
WHERE RANK<=5

--Q-8-IDENTIFY THE MOST POPURAL DISH BY THE CITY BASED ON THE NUMBER OF ORDERS
WITH POPURAL_DISH AS
(SELECT R.city,O.order_item,COUNT(O.order_id) AS TOTAL_ORDERS,
RANK() OVER(PARTITION BY R.CITY ORDER BY COUNT(O.order_id) DESC) AS RANK
FROM orders AS O
INNER JOIN restaurants AS R ON R.resturnet_id=O.resturant_id
GROUP BY R.city,O.order_item)
SELECT * FROM POPURAL_DISH
WHERE RANK=1

--Q-9-CUSTOMER CRUNCH-: FIND THE CUSTOMERS WHO HAD PLACE ORDER IN 2023 BUT NOT IN THE YEAR 2024
--APPROCH-1
WITH CUST_ID AS
(SELECT DISTINCT O.customer_ID AS UNIQUE_CUSTOMERS
FROM orders AS O
WHERE 
   YEAR (order_date)=2023
   AND 
   O.customer_id NOT IN
   (SELECT DISTINCT O.customer_ID AS UNIQUE_CUSTOMERS
   FROM orders AS O
   WHERE 
   YEAR (order_date)=2024))
SELECT C.CUSTOMER_NAME, CUST_ID.UNIQUE_CUSTOMERS 
FROM CUST_ID 
JOIN customers AS C ON C.customer_ID=CUST_ID.UNIQUE_CUSTOMERS;

--APPROCH-2
SELECT 
    C.customer_name,
    C.customer_id
FROM 
    [dbo].[customers] AS C
INNER JOIN 
    [dbo].[orders] AS O2023 ON C.customer_id = O2023.customer_id
    AND YEAR(O2023.order_date) = 2023
LEFT JOIN 
    [dbo].[orders] AS O2024 ON C.customer_id = O2024.customer_id
    AND YEAR(O2024.order_date) = 2024
WHERE 
    O2024.customer_id IS NULL
GROUP BY 
    C.customer_id,
    C.customer_name
ORDER BY 
    C.customer_name;

--Q-10-CANCELLATION RATE COMPARISION:CALCULATE AND COMPARE ORDER CANCELLATION RATES FOR EACH RESTURANT BETWEEN THE CURRENT YEAR AND PREVIOUS YEAR

WITH CANCELATION_RATIO_24 AS
(SELECT 
O.resturant_id,
COUNT(O.ORDER_ID) AS TOTAL_ORDER,
COUNT(CASE 
    WHEN D.DELIVERY_ID IS NULL OR D.delivery_status IN ('Not Delivered', 'Canceled') 
    THEN 1 
END) AS NOT_DELIVERED

FROM orders AS O
LEFT JOIN deliveries AS D ON D.order_id=O.order_id
WHERE YEAR(order_date)=2024
GROUP BY resturant_id),
last_year_data AS
(SELECT resturant_id,
       TOTAL_ORDER,
	   NOT_DELIVERED,
	   CAST(ROUND(CAST(NOT_DELIVERED AS DECIMAL(10,2)) / CAST(TOTAL_ORDER AS DECIMAL(10,2)) * 100, 2) AS DECIMAL(10,2)) AS CANCEL_RATIO
	FROM CANCELATION_RATIO_24),

CANCELATION_RATIO_25 AS
(SELECT 
O.resturant_id,
COUNT(O.ORDER_ID) AS TOTAL_ORDER,
COUNT(CASE 
    WHEN D.DELIVERY_ID IS NULL OR D.delivery_status IN ('Not Delivered', 'Canceled') 
    THEN 1 
END) AS NOT_DELIVERED

FROM orders AS O
LEFT JOIN deliveries AS D ON D.order_id=O.order_id
WHERE YEAR(order_date)=2025
GROUP BY resturant_id),
current_year_data AS
(SELECT resturant_id,
       TOTAL_ORDER,
	   NOT_DELIVERED,
	   CAST(ROUND(CAST(NOT_DELIVERED AS DECIMAL(10,2)) / CAST(TOTAL_ORDER AS DECIMAL(10,2)) * 100, 2) AS DECIMAL(10,2)) AS CANCEL_RATIO
	FROM CANCELATION_RATIO_25)
SELECT current_year_data.resturant_id,
		current_year_data.CANCEL_RATIO AS Cancel_Ratio_25,
		last_year_data.CANCEL_RATIO AS Cancel_ratio_24
	FROM current_year_data
	INNER JOIN last_year_data ON last_year_data.resturant_id=current_year_data.resturant_id;

--Q-11-RIDER AVERAGE DELIVERY TIME: DETERMINE EACH RIDER’S AVERAGE DELIVERY TIME

WITH AVERAGE_DEL_TIME AS
(
    SELECT 
        D.rider_id,
        -- Calculate average delivery time in seconds (don’t convert to HH:MM:SS yet)
        AVG(
            CASE 
                WHEN (DATEPART(HOUR, D.delivery_time) * 3600 + 
                      DATEPART(MINUTE, D.delivery_time) * 60 + 
                      DATEPART(SECOND, D.delivery_time)) -
                     (DATEPART(HOUR, O.order_time) * 3600 + 
                      DATEPART(MINUTE, O.order_time) * 60 + 
                      DATEPART(SECOND, O.order_time)) < 0
                THEN (DATEPART(HOUR, D.delivery_time) * 3600 + 
                      DATEPART(MINUTE, D.delivery_time) * 60 + 
                      DATEPART(SECOND, D.delivery_time)) -
                     (DATEPART(HOUR, O.order_time) * 3600 + 
                      DATEPART(MINUTE, O.order_time) * 60 + 
                      DATEPART(SECOND, O.order_time)) + 86400
                ELSE (DATEPART(HOUR, D.delivery_time) * 3600 + 
                      DATEPART(MINUTE, D.delivery_time) * 60 + 
                      DATEPART(SECOND, D.delivery_time)) -
                     (DATEPART(HOUR, O.order_time) * 3600 + 
                      DATEPART(MINUTE, O.order_time) * 60 + 
                      DATEPART(SECOND, O.order_time))
            END
        ) AS avg_delivery_time_seconds
    FROM 
        [dbo].[orders] AS O
    INNER JOIN 
        [dbo].[deliveries] AS D ON D.order_id = O.order_id
    WHERE 
        D.delivery_status = 'delivered'
        AND O.order_time IS NOT NULL
        AND D.delivery_time IS NOT NULL
    GROUP BY 
        D.rider_id
)
SELECT 
    R.rider_name,
    R.riders_id,
    -- Convert average seconds to HH:MM:SS for display
    CONVERT(varchar(8), 
        DATEADD(SECOND, AVERAGE_DEL_TIME.avg_delivery_time_seconds, 0), 
        108) AS avg_delivery_time
FROM 
    AVERAGE_DEL_TIME
INNER JOIN 
    [dbo].[riders] AS R ON R.riders_id = AVERAGE_DEL_TIME.rider_id
ORDER BY 
    AVERAGE_DEL_TIME.avg_delivery_time_seconds DESC;

--Q-12- MONTHLY RESTURANT GROWTH RATIO:CALCULATE EACH RESTURANT GROWTH RATIO BASED ON THE TOTAL NUMBER OF DELIVERED ORDERS SINCE ITS JOINING

WITH GROWTH_RATIO AS
(
    SELECT 
        O.resturant_id,
        FORMAT(O.order_date, 'MM-yy') AS order_month,
        COUNT(DISTINCT O.order_id) AS delivered_orders,
        LAG(COUNT(DISTINCT O.order_id), 1) OVER (
            PARTITION BY O.resturant_id 
            ORDER BY YEAR(O.order_date), MONTH(O.order_date)
        ) AS prev_mnth_orders
    FROM 
        [dbo].[orders] AS O
    INNER JOIN 
        [dbo].[deliveries] AS D ON D.order_id = O.order_id
    WHERE 
        D.delivery_status = 'DELIVERED'
        AND O.order_date IS NOT NULL
    GROUP BY 
        O.resturant_id,
        FORMAT(O.order_date, 'MM-yy'),
        YEAR(O.order_date),
        MONTH(O.order_date)
)
SELECT 
    resturant_id,
    order_month,
    delivered_orders,
    prev_mnth_orders,
    ROUND(
        CASE 
            WHEN prev_mnth_orders IS NULL THEN NULL
            WHEN prev_mnth_orders = 0 THEN NULL
            ELSE (CAST(delivered_orders AS FLOAT) - prev_mnth_orders) / prev_mnth_orders * 100
        END, 
        2
    ) AS growth_r
FROM 
    GROWTH_RATIO
ORDER BY 
    resturant_id,
    order_month

--Q-13- Customer Segmentation:
-- Customer Segmentation: Segment customers into 'Gold' or 'Silver' groups based on their total spending
-- compared to the average order value (AOV). If a customer's total spending exceeds the AOV,
-- label them as 'Gold'; otherwise, label them as 'Silver'. Write an SQL query to determine each segment's
-- total number of orders and total revenue

WITH CUSTOMER_SEGEMENT AS
(SELECT C.CUSTOMER_NAME, COUNT(*) AS ORDER_COUNT,SUM(TOTAL_AMOUNT) AS ORDER_VALUE,
CASE WHEN SUM(TOTAL_AMOUNT)> (SELECT AVG(TOTAL_AMOUNT) FROM orders) THEN 'GOLD'
	ELSE 'SILVER'
END AS CUSTOMER_CATOGERY
FROM ORDERS AS O
LEFT JOIN customers AS C ON C.customer_ID=O.customer_id
WHERE O.order_status='CONFIRMED'
GROUP BY C.customer_name)

SELECT CUSTOMER_CATOGERY,SUM(ORDER_VALUE) AS TOTAL_ORDERS_VALUE,SUM(ORDER_COUNT) AS TOTAL_ORDERS
FROM CUSTOMER_SEGEMENT
GROUP BY CUSTOMER_CATOGERY;

--Q-14- RIDERS TOTAL EARNING: CALCULATE RIDERS TOTAL EARNING EACH MONTH BASED ON 8 % OF TOTAL DELIVERED AMOUNT

WITH DeliveredOrders AS
(
    SELECT 
        D.rider_id,
        D.order_id,
        O.order_date,
        O.total_amount
    FROM 
        [dbo].[deliveries] AS D
    LEFT JOIN 
        [dbo].[orders] AS O ON O.order_id = D.order_id
    WHERE 
        D.delivery_status = 'DELIVERED'
        AND O.order_date IS NOT NULL
        AND O.total_amount IS NOT NULL
),
EARNING_RESULT AS
(
    SELECT 
        D.rider_id,
        SUM(D.total_amount) AS total_order_value,
        FORMAT(D.order_date, 'MM-yy') AS earning_month,
        ROUND((SUM(D.total_amount) / 100.0) * 8, 2) AS total_earning,
        YEAR(D.order_date) AS order_year,
        MONTH(D.order_date) AS order_month
    FROM 
        DeliveredOrders AS D
    GROUP BY 
        D.rider_id,
        FORMAT(D.order_date, 'MM-yy'),
        YEAR(D.order_date),
        MONTH(D.order_date)
)
SELECT 
    R.rider_name,
    EO.total_order_value,
    EO.earning_month,
    EO.total_earning
FROM 
    [dbo].[riders] AS R
LEFT JOIN 
    EARNING_RESULT AS EO ON EO.rider_id = R.riders_id
ORDER BY 
    R.rider_name,
    EO.order_year,
    EO.order_month


--15 Order Frequency by Day:Analyze order frequency per day of the week and identify the peak day for each restaurant.

WITH DAYS_ORDER AS
(
    SELECT 
        R.resturent_name,
        DATENAME(WEEKDAY, O.order_date) AS days_name,
        COUNT(O.order_id) AS total_order_count,
        RANK() OVER (
            PARTITION BY R.resturent_name 
            ORDER BY COUNT(O.order_id) DESC
        ) AS rank_num
    FROM 
        [dbo].[orders] AS O
    JOIN 
        [dbo].[restaurants] AS R ON R.resturnet_id = O.resturant_id
    WHERE 
        O.order_date IS NOT NULL
    GROUP BY 
        R.resturent_name,
        DATENAME(WEEKDAY, O.order_date)
)
SELECT 
    resturent_name,
    days_name,
    total_order_count
FROM 
    DAYS_ORDER
WHERE 
    rank_num = 1
ORDER BY 
    resturent_name,
    total_order_count DESC,
    days_name;


--16 Customer Lifetime Value (CLV): Calculate the total revenue generated by each customer over all their orders.

SELECT customer_name,SUM(O.TOTAL_AMOUNT) AS TOTAL_ORDER_AMT FROM customers AS C
LEFT JOIN orders AS O
ON O.customer_id=C.customer_ID
LEFT JOIN deliveries AS D
ON O.order_id=D.order_id
WHERE D.delivery_status='DELIVERED'
GROUP BY customer_name
ORDER BY TOTAL_ORDER_AMT DESC;

--Q.17 Monthly Sales Trends: Identify sales trends by comparing each month's total sales to the previous month.

WITH GROWTH_RATIO AS
(
    SELECT 
        YEAR(order_date) AS year_name,
        MONTH(order_date) AS month_number,
        FORMAT(order_date, 'MM') AS month_name,
        SUM(total_amount) AS total_sales,
        LAG(SUM(total_amount), 1) OVER (ORDER BY YEAR(order_date), MONTH(order_date)) AS previous_month_sales
    FROM 
        [dbo].[orders]
    WHERE 
        order_date IS NOT NULL
    GROUP BY 
        YEAR(order_date),
        MONTH(order_date),
        FORMAT(order_date, 'MM')
)
SELECT 
    year_name,
    month_name,
    total_sales,
    previous_month_sales,
    ROUND(
        CASE 
            WHEN previous_month_sales IS NULL THEN NULL
            WHEN previous_month_sales = 0 THEN NULL
            ELSE (CAST(total_sales AS FLOAT) - previous_month_sales) / previous_month_sales * 100
        END, 
        2
    ) AS change_ratio
FROM 
    GROWTH_RATIO
ORDER BY 
    year_name,
    month_number;


--Q.18-ORDER ITEM POPULARITY: TRACK THE POPULARITY OF SPECIFIC ORDER OVER TIME AND INDETIFY SEASONAL DEMAND SPIKERS.
WITH SEASONAL_ITEM AS
(SELECT *,
FORMAT(order_date,'MM') AS ORDER_MONTH,
CASE	
	WHEN FORMAT(order_date,'MM') BETWEEN 3 AND 4 THEN 'SPRING'
	WHEN FORMAT(order_date,'MM') BETWEEN 5 AND 7 THEN 'SUMMER'
	WHEN FORMAT(order_date,'MM') BETWEEN 8 AND 9 THEN 'MANSOON'
ELSE 'WINTER'
END AS SEASON
FROM orders)
SELECT ORDER_ITEM,SEASON,COUNT(ORDER_ITEM) AS ORDERS_COUNT
FROM SEASONAL_ITEM
GROUP BY ORDER_ITEM, SEASON
ORDER BY ORDERS_COUNT DESC

--Q-19-RANK EACH CITY BASED ON TOTAL REVENUE FOR THE YEAR 2024 

SELECT R.city,
	SUM(TOTAL_AMOUNT) AS CITY_REVENUE,
	RANK() OVER(ORDER BY SUM(TOTAL_AMOUNT) DESC) AS CITY_RANK
	FROM restaurants AS R
INNER JOIN orders AS O ON O.resturant_id=R.resturnet_id
WHERE YEAR(O.order_date) = 2024
GROUP BY R.city




