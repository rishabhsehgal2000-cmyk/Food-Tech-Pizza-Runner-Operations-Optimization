----------------------------Observations --------------------------------
-- ======================================================================
-- customer_orders
-- =======================================================================
select * from customer_orders


--------To get distinct rows
select distinct * from customer_orders



------To get nulls
SELECT
SUM(CASE WHEN order_id IS NULL  THEN 1 ELSE 0 END) AS nulls_order_id,
SUM(CASE WHEN customer_id IS NULL  THEN 1 ELSE 0 END) AS nulls_customer_id,
SUM(CASE WHEN pizza_id IS NULL THEN 1 ELSE 0 END) AS nulls_pizza_id,
SUM(CASE WHEN exclusions IS NULL or exclusions='null' THEN 1 ELSE 0 END) AS nulls_exclusions,
SUM(CASE WHEN extras IS NULL or extras='null' THEN 1 ELSE 0 END) AS nulls_duration,
SUM(CASE WHEN order_time IS NULL  THEN 1 ELSE 0 END) AS nulls_order_time
FROM customer_orders


---- to get duplicate rows
SELECT 
    order_id,customer_id,pizza_id,exclusions,extras,order_time,COUNT(*) AS duplicate_count
FROM customer_orders
GROUP BY 
    order_id,customer_id,pizza_id,exclusions,extras,order_time
HAVING COUNT(*) > 1;


-------to get rows and orders with exclusions
select * from customer_orders
where exclusions is  not null
and exclusions != 'null'


------To get rows and orders with extras
select * from customer_orders
where extras is  not null
and extras != 'null'








-- ==========================================================================================
-- Runner_orders
-- ==========================================================================================
select * from runner_orders


----To get distinct rows
select distinct * from runner_orders


----To get rows with cancellations
select * from runner_orders
where cancellation is  not null
and cancellation!= 'null'


----to get null values of each column
SELECT
SUM(CASE WHEN order_id IS NULL  THEN 1 ELSE 0 END) AS nulls_order_id,
SUM(CASE WHEN runner_id IS NULL  THEN 1 ELSE 0 END) AS nulls_runner_id,
SUM(CASE WHEN pickup_time IS NULL or pickup_time='null' THEN 1 ELSE 0 END) AS nulls_pickup_time,
SUM(CASE WHEN distance IS NULL or distance='null' THEN 1 ELSE 0 END) AS nulls_distance,
SUM(CASE WHEN duration IS NULL or duration='null' THEN 1 ELSE 0 END) AS nulls_duration,
SUM(CASE WHEN cancellation IS NULL or cancellation='null' THEN 1 ELSE 0 END) AS nulls_cancellation
FROM runner_orders


-----To get duplicate rows
SELECT 
    order_id,runner_id,pickup_time,distance,duration,cancellation,COUNT(*) AS duplicate_count
FROM runner_orders
GROUP BY 
    order_id,runner_id,pickup_time,distance,duration,cancellation
HAVING COUNT(*) > 1;


----to check if a order has multiple runner_id
SELECT 
    order_id, 
    COUNT(DISTINCT runner_id) AS total_runners
FROM runner_orders
GROUP BY order_id
HAVING COUNT(DISTINCT runner_id) > 1;









-- ======================================================================
-- pizza_names
-- ======================================================================
select * from pizza_names


----distinct rows
select distinct * from pizza_names

-----null rows
SELECT
SUM(CASE WHEN pizza_id IS NULL  THEN 1 ELSE 0 END) AS nulls_order_id,
SUM(CASE WHEN pizza_name IS NULL or pizza_name='null' THEN 1 ELSE 0 END) AS nulls_pizza_names
FROM pizza_names








-- ====================================================================
-- pizza recipes
-- ====================================================================
select * from pizza_recipes


----Distinct rows
select distinct * from pizza_recipes


---null rows
SELECT
SUM(CASE WHEN pizza_id IS NULL  THEN 1 ELSE 0 END) AS nulls_order_id,
SUM(CASE WHEN toppings IS NULL or toppings='null' THEN 1 ELSE 0 END) AS nulls_toppings
FROM pizza_recipes









-- ==========================================================
-- pizza toppings
-- ==========================================================
select * from pizza_toppings

----distinct rows 
select distinct * from pizza_toppings


---null rows
SELECT
SUM(CASE WHEN topping_id IS NULL  THEN 1 ELSE 0 END) AS nulls_topping_id,
SUM(CASE WHEN topping_name IS NULL or topping_name='null' THEN 1 ELSE 0 END) AS nulls_topping_names
FROM pizza_toppings









-- =========================================================
-- runners
-- =========================================================
select * from runners


---- distinct rows
select distinct * from runners


----null rows 
SELECT
SUM(CASE WHEN Runner_id IS NULL  THEN 1 ELSE 0 END) AS nulls_Runner_id,
SUM(CASE WHEN Registration_date IS NULL THEN 1 ELSE 0 END) AS nulls_Registration_date
FROM runners










-----------------------------------Data Discrepancies-------------------------------------------


---> Duration is of dataype nvarchar instead of numeric or decimal
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'runner_orders'
  AND COLUMN_NAME = 'duration';


---> pickup_time is of dataype nvarchar instead of datetime
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'runner_orders'
  AND COLUMN_NAME = 'pickup_time';


---> distance is of dataype nvarchar instead of datetime
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'runner_orders'
  AND COLUMN_NAME = 'distance';


---> Duplicate row in customer_orders
SELECT 
    order_id,customer_id,pizza_id,exclusions,extras,order_time,COUNT(*) AS duplicate_count
FROM customer_orders
GROUP BY 
    order_id,customer_id,pizza_id,exclusions,extras,order_time
HAVING COUNT(*) > 1;


select * from customer_orders
with case_1 as (
select c.order_id,customer_id,pizza_id,exclusions,extras,order_time,runner_id,pickup_time,distance,duration,cancellation from customer_orders c
left join runner_orders r
on r.order_id=c.order_id)

select * from case_1









------------------naming correct------------------------------------------
select order_id,customer_id,pizza_id,exclusions,extras,order_time
into customer_orders_new 
from customer_orders



select order_id,runner_id,pickup_time,distance,duration,cancellation
into runner_orders_new
from runner_orders


select pizza_id,pizza_name
into pizza_names_new
from pizza_names



select pizza_id,toppings
into pizza_recipes_new
from pizza_recipes


select  topping_id,topping_name
into pizza_toppings_new
from pizza_toppings


select Runner_id as runner_id,Registration_date as registration_date
into runners_new
from runners






-----------------------------------Cleaning_Of_Data--------------------------------------------


-- =============================================================================
-- customer_orders_new table
-- =============================================================================

-- Removing duplicate rows from customer_orders_new table

WITH CTE AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id, customer_id, order_time, pizza_id,exclusions,extras
            ORDER BY order_id
        ) AS row_num
    FROM customer_orders_new
)
DELETE FROM CTE
WHERE row_num > 1;


----Update all the values with small null to capital 'NULL' (Scaling)
UPDATE customer_orders_new
SET 
    extras = NULLIF(LOWER(extras), 'null'),
    exclusions = NULLIF(LOWER(exclusions), 'null');



----Converting order_id and customer_id to nvarchar

-- Change order_id to NVARCHAR(50)
ALTER TABLE customer_orders_new
ALTER COLUMN order_id NVARCHAR(50);

-- Change customer_id to NVARCHAR(50)
ALTER TABLE customer_orders_new
ALTER COLUMN customer_id NVARCHAR(50);








-- =====================================================================
-- runner_orders_new table
-- ======================================================================
select * from runner_orders_new


---- Removing 'null' and updating pickup time from nvarchar to datetime

UPDATE runner_orders_new
SET pickup_time = NULL
WHERE pickup_time IS NULL 
   OR LTRIM(RTRIM(LOWER(pickup_time))) = 'null' 
   OR LTRIM(RTRIM(pickup_time)) = '';

ALTER TABLE runner_orders_new
ALTER COLUMN pickup_time DATETIME;



--- Removing 'nulls' and updating distance from nvarchar to numerical value
UPDATE runner_orders_new
SET distance = NULL
WHERE distance IS NULL 
   OR LTRIM(RTRIM(LOWER(distance))) = 'null' 
   OR LTRIM(RTRIM(distance)) = '';


UPDATE runner_orders_new
SET distance = REPLACE(distance, 'km', '');   -----> replaced 'km' with ''(blank value)


ALTER TABLE runner_orders_new                ------> converted column from nvrchar to float  
ALTER COLUMN distance FLOAT;




----- removing 'null' from duration and covert it from nvarchar to numerical value
UPDATE runner_orders_new
SET duration = NULL
WHERE duration IS NULL
   OR LTRIM(RTRIM(LOWER(duration))) = 'null'
   OR LTRIM(RTRIM(duration)) = '';

UPDATE runner_orders_new
SET duration = REPLACE(duration, 'mins', '');     -----> replacing 'mins' with ''(blank value)

ALTER TABLE runner_orders_new                    ------> converting the duartion column to float
ALTER COLUMN duration FLOAT;





-----Converting all 'null' to Null in cancellation
UPDATE runner_orders_new
SET cancellation = NULL
WHERE cancellation = 'null';



---Converting order_id to nvarchar
ALTER TABLE runner_orders_new
ALTER COLUMN order_id NVARCHAR(50);


---Converting runner_id to nvarchar
ALTER TABLE runner_orders_new
ALTER COLUMN runner_id NVARCHAR(50);





-- =================================================================
-- pizza_names
-- =================================================================

--- Converting pizza id to nvarchar
ALTER TABLE pizza_names_new
ALTER COLUMN pizza_id NVARCHAR(50);



-- ================================================================
-- pizza_recipes_new
-- ================================================================

--- Converting pizza id to nvarchar
ALTER TABLE pizza_recipes_new
ALTER COLUMN pizza_id NVARCHAR(50);


-- ===============================================================
-- pizza_toppings_new
-- ===============================================================
--- Converting toppings_id to nvarchar
ALTER TABLE pizza_toppings_new
ALTER COLUMN topping_id NVARCHAR(50)


-- ===================================================
-- runner table
-- ===================================================
--- Converting runner_id to nvarchar
ALTER TABLE runners_new
ALTER COLUMN runner_id NVARCHAR(50)