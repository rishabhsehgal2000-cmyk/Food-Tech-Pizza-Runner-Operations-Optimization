-- =======================================================================
-- Number Of Orders
select  count(distinct order_id) as total_orders
from customer_orders_new


-- =======================================================================
-- Number Of Customers
SELECT COUNT(DISTINCT customer_id) AS distinct_customers
FROM customer_orders_new



-- ====================================================================
-- Average Order Per Customer
SELECT 
    CAST(COUNT(DISTINCT order_id) * 1.0 / COUNT(DISTINCT customer_id) AS DECIMAL(5,2)) AS Avg_Orders_Per_Customer
FROM customer_orders_new;



-- ===================================================================
-- Average Pizza Per Customer
SELECT 
    CAST(COUNT(pizza_id) * 1.0 / COUNT(DISTINCT customer_id) AS DECIMAL(5,2)) AS Avg_Pizzas_Per_Customer
FROM customer_orders_new;


-- =======================================================================
-- Number of Runners
select count(runner_id) as number_of_runners
from runners_new


-- ======================================================================
---Total_delivered_orders
SELECT 
    COUNT(DISTINCT ro.order_id) AS Delivered_Orders
FROM runner_orders_new ro
WHERE ro.cancellation IS NULL OR ro.cancellation = '';


-- ======================================================================
-- Average Delivery Duration (in mins)
SELECT 
    AVG(CAST(duration AS INT)) AS Avg_Delivery_Time_Minutes
FROM runner_orders_new
WHERE cancellation IS NULL OR cancellation = '';



-- ==================================================================
-- Number_Of Pizza_Types
select count(pizza_id) as Number_of_pizzas
from pizza_names_new



-- =================================================================
-- Average Toppings Per Pizza

WITH ToppingCount AS (
    SELECT
        pr.pizza_id,
        COUNT(*) AS Topping_Count
    FROM pizza_recipes_new pr
    CROSS APPLY (
        SELECT CAST('<i>' +
                    REPLACE(REPLACE(ISNULL(pr.toppings,''), ' ', ''), ',', '</i><i>') +
                    '</i>' AS XML) AS x
    ) AS a
    CROSS APPLY a.x.nodes('/i') AS n(t)
    WHERE LTRIM(RTRIM(n.t.value('.', 'nvarchar(50)'))) <> ''   -- ignore empty tokens
    GROUP BY pr.pizza_id
)
SELECT CAST(AVG(1.0 * Topping_Count) AS DECIMAL(5,2)) AS Avg_Toppings_Per_Pizza
FROM ToppingCount;


-- =====================================================================
-- Total_customer, Active_customers,Churn Customers And Churn Rate %
WITH total_customers AS (
    SELECT DISTINCT customer_id
    FROM customer_orders_new
),
active_customers AS (
    SELECT DISTINCT customer_id
    FROM customer_orders_new
    WHERE order_time >= DATEADD(DAY, -60, GETDATE())
)
SELECT 
    COUNT(DISTINCT tc.customer_id) AS Total_Customers,
    COUNT(DISTINCT ac.customer_id) AS Active_Customers,
    (COUNT(DISTINCT tc.customer_id) - COUNT(DISTINCT ac.customer_id)) AS Churned_Customers,
    CAST( ( (COUNT(DISTINCT tc.customer_id) - COUNT(DISTINCT ac.customer_id)) * 100.0 
            / COUNT(DISTINCT tc.customer_id) ) AS DECIMAL(5,2)) AS Churn_Rate_Percent
FROM total_customers tc
LEFT JOIN active_customers ac
    ON tc.customer_id = ac.customer_id;





-- ======================================================================
-- Mostly Ordered Pizza
SELECT top 1 
    pn.pizza_name,
    COUNT(co.pizza_id) AS Total_Orders
FROM customer_orders_new co
JOIN pizza_names_new pn 
    ON co.pizza_id = pn.pizza_id
GROUP BY pn.pizza_name
ORDER BY Total_Orders DESC;



-- =======================================================================
-- Number of exclusions and extras
with case_1 as(
SELECT
    order_id,
    customer_id,
    extras,
    exclusions,
    CASE 
        WHEN extras IS NULL OR LTRIM(RTRIM(LOWER(extras))) IN ('null','') THEN 0
        ELSE LEN(extras) - LEN(REPLACE(extras, ',', '')) + 1
    END AS extras_count,
    CASE 
        WHEN exclusions IS NULL OR LTRIM(RTRIM(LOWER(exclusions))) IN ('null','') THEN 0
        ELSE LEN(exclusions) - LEN(REPLACE(exclusions, ',', '')) + 1
    END AS exclusions_count
FROM customer_orders_new)

select sum(extras_count) as Extras, sum(exclusions_count) as Exclusions
from case_1



-- ==========================================================================
-- Number Of Cancellations
select count(cancellation) as total_cancellations 
from runner_orders_new
where cancellation is not NULL


-- ==========================================================================
--	Number Of Toppings
select count(distinct topping_name) as toppings_count
from pizza_toppings_new


-- =========================================================================
-- Count Of Orders By Customers
SELECT customer_id, COUNT(order_id) AS total_orders
FROM customer_orders_new
GROUP BY customer_id


-- ======================================================================
-- Average Orders Per Runners
SELECT 
    CAST(COUNT(order_id) * 1.0 / COUNT(DISTINCT runner_id) AS DECIMAL(5,2)) AS Avg_Orders_Per_Runner
FROM runner_orders_new
WHERE cancellation IS NULL OR cancellation = '';


-- ==================================================================
-- Average Pizzas Per Runner
SELECT 
    CAST(COUNT(co.pizza_id) * 1.0 / COUNT(DISTINCT ro.runner_id) AS DECIMAL(10,2)) AS Avg_Pizzas_Per_Runner
FROM customer_orders_new co
JOIN runner_orders_new ro 
    ON co.order_id = ro.order_id
WHERE ro.cancellation IS NULL OR ro.cancellation = '';


-- ===================================================================
-- Average Customer Served Per Runners
SELECT 
    CAST(COUNT(DISTINCT co.customer_id) * 1.0 / COUNT(DISTINCT ro.runner_id) AS DECIMAL(10,2)) AS Avg_Customers_Per_Runner
FROM customer_orders_new co
JOIN runner_orders_new ro 
    ON co.order_id = ro.order_id
WHERE ro.cancellation IS NULL OR ro.cancellation = '';


-- ====================================================================
-- Average Distance Per Runner
SELECT 
    CAST(SUM(CAST(REPLACE(distance, 'km', '') AS FLOAT)) / COUNT(DISTINCT runner_id) AS DECIMAL(10,2)) AS Avg_Distance_Per_Runner
FROM runner_orders_new
WHERE cancellation IS NULL OR cancellation = '';
-- ========================================================================
-- Most frequently ordered pizza by customers
SELECT  p.pizza_name, COUNT(*) AS order_count
FROM customer_orders_new c
JOIN pizza_names_new p ON c.pizza_id = p.pizza_id
GROUP BY  p.pizza_name
ORDER BY order_count DESC;




-- ============================================================
-- Pizza polularity by days of week
SELECT DATENAME(WEEKDAY, c.order_time) AS day_of_week, 
       p.pizza_name, COUNT(*) AS total_orders
FROM customer_orders_new c
JOIN pizza_names_new p ON c.pizza_id = p.pizza_id
GROUP BY DATENAME(WEEKDAY, c.order_time), p.pizza_name
ORDER BY day_of_week, total_orders DESC;



-- ============================================================
-- Average delivery duration per runner
SELECT runner_id, AVG(duration) AS avg_delivery_time
FROM runner_orders_new
WHERE duration IS NOT NULL
GROUP BY runner_id;



-- ===========================================================
-- Average delivery distance per runner
SELECT runner_id, AVG(distance) AS avg_distance
FROM runner_orders_new
WHERE distance IS NOT NULL
GROUP BY runner_id;

--===========================================================
-- Customer distribution by pizza type
select pizza_name,count(distinct customer_id) as customer_count
from customer_orders_new c
inner join pizza_names_new p
on p.pizza_id=c.pizza_id
group by pizza_name


-- ==========================================================
-- Count cancellations by reason
SELECT cancellation, COUNT(*) AS total_cancellations
FROM runner_orders_new
WHERE cancellation IS NOT NULL
GROUP BY cancellation



-- ===========================================================
-- Cancellation rate per runner
SELECT cast(runner_id as varchar) as runner_id, 
       cast(COUNT(CASE WHEN cancellation IS NOT NULL THEN 1 END) as float) / COUNT(*) AS cancellation_rate
FROM runner_orders_new
GROUP BY runner_id;






-- =============================================================
-- Creating new table for topping_name wise order count for extras ans excusions as new_table

-- Build a crosstab of topping_name vs exclusions/extras
SELECT
    topping_name,
    ISNULL([Exclusion], 0) AS Exclusion_Order_Count,
    ISNULL([Extra], 0) AS Extra_Order_Count
INTO new_table   -- Creates a new table with this result
FROM (
    SELECT 
        t.topping_name,
        u.Category,
        COUNT(*) AS order_count
    FROM (
        -- Union of exclusions and extras mapped to toppings
        SELECT c.order_id, t.topping_name, 'Exclusion' AS Category
        FROM customer_orders_new c
        CROSS APPLY (
            SELECT CAST('<x>' + REPLACE(LTRIM(RTRIM(c.exclusions)), ',', '</x><x>') + '</x>' AS XML) AS xmlcol
        ) xa
        CROSS APPLY xa.xmlcol.nodes('/x') AS x(n)
        CROSS APPLY (
            SELECT LTRIM(RTRIM(x.n.value('.', 'VARCHAR(100)'))) AS val
        ) s
        JOIN pizza_toppings_new t
          ON PATINDEX('%[^0-9]%', s.val) = 0
             AND CAST(s.val AS INT) = t.topping_id
        WHERE c.exclusions IS NOT NULL
          AND LTRIM(RTRIM(LOWER(c.exclusions))) NOT IN ('null','')

        UNION ALL

        SELECT c.order_id, t.topping_name, 'Extra' AS Category
        FROM customer_orders_new c
        CROSS APPLY (
            SELECT CAST('<x>' + REPLACE(LTRIM(RTRIM(c.extras)), ',', '</x><x>') + '</x>' AS XML) AS xmlcol
        ) xa
        CROSS APPLY xa.xmlcol.nodes('/x') AS x(n)
        CROSS APPLY (
            SELECT LTRIM(RTRIM(x.n.value('.', 'VARCHAR(100)'))) AS val
        ) s
        JOIN pizza_toppings_new t
          ON PATINDEX('%[^0-9]%', s.val) = 0
             AND CAST(s.val AS INT) = t.topping_id
        WHERE c.extras IS NOT NULL
          AND LTRIM(RTRIM(LOWER(c.extras))) NOT IN ('null','')
    ) u
    JOIN pizza_toppings_new t ON u.topping_name = t.topping_name
    GROUP BY t.topping_name, u.Category
) src
PIVOT (
    SUM(order_count) FOR Category IN ([Exclusion], [Extra])
) p
ORDER BY topping_name;



select * from new_table





-- ==========================================================
-- Most frequently excluded toppings
SELECT topping_name, sum(Exclusion_Order_Count) as order_count
FROM new_table
WHERE Exclusion_Order_Count !=0
GROUP BY topping_name
ORDER BY order_count DESC;


-- ===========================================================
-- Most frequently added extras
SELECT topping_name,sum(Extra_Order_Count) as order_count
FROM new_table
WHERE Extra_Order_Count !=0
GROUP BY topping_name
ORDER BY order_count DESC;




-- =============================================================
-- Orders_Delivered_Per_Runner
SELECT 
    r.runner_id,
    COUNT(ro.order_id) AS Orders_Delivered
FROM runners_new r
LEFT JOIN runner_orders_new ro ON r.runner_id = ro.runner_id
WHERE ro.cancellation IS NULL OR ro.cancellation = ''
GROUP BY r.runner_id
ORDER BY Orders_Delivered DESC;



-- =================================================
-- Customer wise pizza count

SELECT 
   cast( customer_id as nvarchar) as customer_id,
    COUNT(pizza_id) AS total_pizzas_ordered
FROM customer_orders_new 
GROUP BY customer_id
ORDER BY total_pizzas_ordered DESC;







-- ===============================================================
-- Customer-wise Extras & Exclusions Count (compatible version)
WITH cleaned AS (
    SELECT
        co.customer_id,
        CASE WHEN co.extras IS NULL OR UPPER(LTRIM(RTRIM(co.extras))) = 'NULL' THEN NULL ELSE co.extras END AS extras,
        CASE WHEN co.exclusions IS NULL OR UPPER(LTRIM(RTRIM(co.exclusions))) = 'NULL' THEN NULL ELSE co.exclusions END AS exclusions
    FROM customer_orders AS co
),
tokens AS (
    -- Extras tokens
    SELECT
        c.customer_id,
        'extra' AS kind,
        LTRIM(RTRIM(t.n.value('.', 'nvarchar(100)'))) AS token
    FROM cleaned c
    CROSS APPLY (
        SELECT CAST(
            '<r><i>' +
            REPLACE(REPLACE(REPLACE(c.extras, ' ', ''), ',', '</i><i>'), ';', '</i><i>') +
            '</i></r>' AS XML
        ) AS x
    ) s
    CROSS APPLY s.x.nodes('/r/i') t(n)
    WHERE c.extras IS NOT NULL
      AND TRY_CONVERT(int, t.n.value('.', 'nvarchar(100)')) IS NOT NULL

    UNION ALL

    -- Exclusions tokens
    SELECT
        c.customer_id,
        'excl' AS kind,
        LTRIM(RTRIM(t.n.value('.', 'nvarchar(100)'))) AS token
    FROM cleaned c
    CROSS APPLY (
        SELECT CAST(
            '<r><i>' +
            REPLACE(REPLACE(REPLACE(c.exclusions, ' ', ''), ',', '</i><i>'), ';', '</i><i>') +
            '</i></r>' AS XML
        ) AS x
    ) s
    CROSS APPLY s.x.nodes('/r/i') t(n)
    WHERE c.exclusions IS NOT NULL
      AND TRY_CONVERT(int, t.n.value('.', 'nvarchar(100)')) IS NOT NULL
)
SELECT
    cast (customer_id as nvarchar) as customer_id,
    SUM(CASE WHEN kind = 'extra' THEN 1 ELSE 0 END) AS extras_count,
    SUM(CASE WHEN kind = 'excl'  THEN 1 ELSE 0 END) AS exclusions_count
FROM tokens
GROUP BY customer_id
ORDER BY customer_id;
