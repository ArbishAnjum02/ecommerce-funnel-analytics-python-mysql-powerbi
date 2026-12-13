create database a9;
use a9;
SELECT *FROM cleaned_data_dedup;
describe cleaned_data_dedup;

ALTER TABLE cleaned_data_dedup
MODIFY COLUMN event_date DATE,
MODIFY COLUMN event_timestamp DATETIME(6),
MODIFY COLUMN event_name VARCHAR(50),
MODIFY COLUMN user_pseudo_id VARCHAR(50),
MODIFY COLUMN session_id VARCHAR(50),
MODIFY COLUMN device_category VARCHAR(20),
MODIFY COLUMN os VARCHAR(50),
MODIFY COLUMN traffic_source VARCHAR(100),
MODIFY COLUMN traffic_medium VARCHAR(100),
MODIFY COLUMN country VARCHAR(100),
MODIFY COLUMN revenue_status VARCHAR(100)
;

SET SQL_SAFE_UPDATES = 0;

UPDATE a9.cleaned_data_dedup 
SET 
    revenue = NULL
WHERE
    TRIM(revenue) = '';

SET SQL_SAFE_UPDATES = 1;

ALTER TABLE a9.cleaned_data_dedup
MODIFY COLUMN revenue DECIMAL(12, 2) NULL;

SHOW COLUMNS FROM a9.cleaned_data_dedup LIKE 'revenue';


-- Of everyone who added something to their cart, what share never completed a purchase?

with session_analysis as(
select 
session_id,user_pseudo_id,
max(case when event_name = 'add_to_cart' then 1 else 0 end) as added_to_cart,
max(case when event_name = 'purchase' then 1 else 0 end) as purchased
from cleaned_data_dedup
WHERE session_id IS NOT NULL
group by session_id , user_pseudo_id),

cart_analysis as
(
select count(*) as Cart_sessions,
sum(case when purchased=1 then 1 else 0 end) as converted_sessions
from session_analysis
where added_to_cart = 1 
)

select Cart_sessions,converted_sessions as purchased_session,
Cart_sessions - converted_sessions as Abandonement_sessions,

round((Cart_sessions - converted_sessions) * 100.0
/ nullif (Cart_sessions, 0),2)
as card_Abandonement_rate
from cart_analysis;

-- checkout_abandonment_rate

with session_analysis as(
      select session_id , user_pseudo_id,
max(case when event_name = 'begin_checkout' then 1 else 0 end) as checkout_begins,
max(case when event_name = 'purchase' then 1 else 0 end) as purchased
from cleaned_data_dedup
WHERE session_id IS NOT NULL
group by session_id , user_pseudo_id),

checkout_analysis as (
select count(*) AS checkout_session,
sum(case when purchased = 1 then 1 else 0 end) as converted_session
from session_analysis
where checkout_begins = 1)

select checkout_session , converted_session as purchased_session ,
checkout_session - converted_session as checkout_abandonement,

round((checkout_session - converted_session) * 100.0
/ nullif(checkout_session,0),2)as checkout_abandonement_rate
from checkout_analysis;

 -- Funnel Drop off
 
 with session_data as (
 
 select session_id,user_pseudo_id,
 min(case when event_name = 'view_item' then event_timestamp  end) as view_time,
 min(case when event_name = 'add_to_cart' then event_timestamp  end) as cart_time,
 min(case when event_name = 'begin_checkout' then event_timestamp end) as checkout_time,
 min(case when event_name = 'purchase' then event_timestamp  end) as purchase_time
 from cleaned_data_dedup
 where session_id is not null
 group by session_id,user_pseudo_id),
 
 
 Funnel as (
 select 
 count(case when view_time is not null then 1 end) as V,
count(case when cart_time > view_time then 1 end) as C,
count(case when checkout_time > cart_time AND cart_time > view_time  then 1 end) as B,
count(case when purchase_time > checkout_time 
AND checkout_time > cart_time
AND cart_time > view_time then 1 end) as P
 from session_data)
 
 
 Select
 V as product_view, 
 C as Add_to_cart,
 B as Checkout_Started,
 p as purchased,
 
 ROUND((V-C) * 100.0 / NULLIF(V,0),2 ) AS VIEW_TO_CART_DROPOFF,
 ROUND((C-B) * 100.0 / NULLIF(C,0),2 ) AS CART_TO_CHECKOUT_DROPOFF,
 ROUND((B-P) * 100.0 / NULLIF(B,0),2 ) AS CHECKOUT_TO_PURCHASE_DROPOFF
 from funnel;
 

 -- SESSION LEVEL DROP OFF AND DEVICE ABANDONEMENT
 
WITH session_data AS (
SELECT
user_pseudo_id,session_id,device_category,

MIN(CASE WHEN event_name = 'view_item'
THEN event_timestamp END) AS view_time,

MIN(CASE WHEN event_name = 'add_to_cart'
THEN event_timestamp END) AS cart_time,

MIN(CASE WHEN event_name = 'begin_checkout'
THEN event_timestamp END) AS checkout_time,

MIN(CASE WHEN event_name = 'purchase'
THEN event_timestamp END) AS purchase_time

FROM cleaned_data_dedup
WHERE session_id IS NOT NULL
GROUP BY user_pseudo_id, session_id, device_category
),

funnel AS (
SELECT
device_category,

COUNT(CASE WHEN view_time IS NOT NULL
THEN 1 END) AS V,

COUNT(CASE WHEN cart_time > view_time
THEN 1 END) AS C,

COUNT(CASE WHEN checkout_time > cart_time
AND cart_time > view_time
THEN 1 END) AS B,

COUNT(CASE WHEN purchase_time > checkout_time
AND checkout_time > cart_time
AND cart_time > view_time
THEN 1 END) AS P

FROM session_data
GROUP BY device_category
)

SELECT
    device_category,
    V AS product_views,
    C AS add_to_cart,
    B AS checkout_started,
    P AS purchases,

ROUND((V-C)*100.0/NULLIF(V,0),2) AS view_to_cart_dropoff,

ROUND((C-B)*100.0/NULLIF(C,0),2) AS cart_to_checkout_dropoff,

ROUND((B-P)*100.0/NULLIF(B,0),2) AS checkout_to_purchase_dropoff
FROM funnel
ORDER BY V DESC;

-- high trafficng and drop off 

 WITH session_data AS (
SELECT
user_pseudo_id,session_id,traffic_source,

MIN(CASE WHEN event_name = 'view_item'
THEN event_timestamp END) AS view_time,

MIN(CASE WHEN event_name = 'add_to_cart'
THEN event_timestamp END) AS cart_time,

MIN(CASE WHEN event_name = 'begin_checkout'
THEN event_timestamp END) AS checkout_time,

MIN(CASE WHEN event_name = 'purchase'
THEN event_timestamp END) AS purchase_time

FROM cleaned_data_dedup
WHERE session_id IS NOT NULL
GROUP BY user_pseudo_id, session_id, traffic_source
),

funnel AS (
SELECT
traffic_source,

COUNT(CASE WHEN view_time IS NOT NULL
THEN 1 END) AS V,

COUNT(CASE WHEN cart_time > view_time
THEN 1 END) AS C,

COUNT(CASE WHEN checkout_time > cart_time
AND cart_time > view_time
THEN 1 END) AS B,

COUNT(CASE WHEN purchase_time > checkout_time
AND checkout_time > cart_time
AND cart_time > view_time
THEN 1 END) AS P

FROM session_data
GROUP BY traffic_source
)

SELECT
    traffic_source,
    V AS product_views,
    C AS add_to_cart,
    B AS checkout_started,
    P AS purchases,

ROUND((V-C)*100.0/NULLIF(V,0),2) AS view_to_cart_dropoff,

ROUND((C-B)*100.0/NULLIF(C,0),2) AS cart_to_checkout_dropoff,

ROUND((B-P)*100.0/NULLIF(B,0),2) AS checkout_to_purchase_dropoff
FROM funnel
ORDER BY V DESC;

-- SESSION LEVEL DROP OFF AND TRAFFIC MEDIUM ABANDONEMENT

 WITH session_data AS (
SELECT
user_pseudo_id,session_id,traffic_medium,

MIN(CASE WHEN event_name = 'view_item'
THEN event_timestamp END) AS view_time,

MIN(CASE WHEN event_name = 'add_to_cart'
THEN event_timestamp END) AS cart_time,

MIN(CASE WHEN event_name = 'begin_checkout'
THEN event_timestamp END) AS checkout_time,

MIN(CASE WHEN event_name = 'purchase'
THEN event_timestamp END) AS purchase_time

FROM cleaned_data_dedup
WHERE session_id IS NOT NULL
GROUP BY user_pseudo_id, session_id, traffic_medium
),

funnel AS (
SELECT
traffic_medium,

COUNT(CASE WHEN view_time IS NOT NULL
THEN 1 END) AS V,

COUNT(CASE WHEN cart_time > view_time
THEN 1 END) AS C,

COUNT(CASE WHEN checkout_time > cart_time
AND cart_time > view_time
THEN 1 END) AS B,

COUNT(CASE WHEN purchase_time > checkout_time
AND checkout_time > cart_time
AND cart_time > view_time
THEN 1 END) AS P

FROM session_data
GROUP BY traffic_medium
)

SELECT
    traffic_medium,
    V AS product_views,
    C AS add_to_cart,
    B AS checkout_started,
    P AS purchases,

ROUND((V-C)*100.0/NULLIF(V,0),2) AS view_to_cart_dropoff,

ROUND((C-B)*100.0/NULLIF(C,0),2) AS cart_to_checkout_dropoff,

ROUND((B-P)*100.0/NULLIF(B,0),2) AS checkout_to_purchase_dropoff
FROM funnel
ORDER BY V DESC;

 
 -- TOTAL REVENUE 
 select sum(revenue) from cleaned_data_dedup;
 
 -- AVG REVENUE 
  select avg(revenue) from cleaned_data_dedup;

 ----------------------------------------------------------------------
 -- CREATING A VIEW TABLE
 
USE a9;

CREATE OR REPLACE VIEW vw_funnel_dropoff AS
WITH session_data AS (
    SELECT session_id, user_pseudo_id,
        MIN(CASE WHEN event_name = 'view_item'      THEN event_timestamp END) AS view_time,
        MIN(CASE WHEN event_name = 'add_to_cart'    THEN event_timestamp END) AS cart_time,
        MIN(CASE WHEN event_name = 'begin_checkout' THEN event_timestamp END) AS checkout_time,
        MIN(CASE WHEN event_name = 'purchase'       THEN event_timestamp END) AS purchase_time
    FROM cleaned_data_dedup
    WHERE session_id IS NOT NULL
    GROUP BY session_id, user_pseudo_id
),
funnel AS (
    SELECT
        COUNT(CASE WHEN view_time IS NOT NULL THEN 1 END) AS V,
        COUNT(CASE WHEN cart_time > view_time THEN 1 END) AS C,
        COUNT(CASE WHEN checkout_time > cart_time AND cart_time > view_time THEN 1 END) AS B,
        COUNT(CASE WHEN purchase_time > checkout_time
                    AND checkout_time > cart_time
                    AND cart_time > view_time THEN 1 END) AS P
    FROM session_data
)
SELECT
    V AS product_view,
    C AS Add_to_cart,
    B AS Checkout_Started,
    P AS purchased,
    ROUND((V - C) * 100.0 / NULLIF(V, 0), 2) AS VIEW_TO_CART_DROPOFF,
    ROUND((C - B) * 100.0 / NULLIF(C, 0), 2) AS CART_TO_CHECKOUT_DROPOFF,
    ROUND((B - P) * 100.0 / NULLIF(B, 0), 2) AS CHECKOUT_TO_PURCHASE_DROPOFF
FROM funnel;


CREATE OR REPLACE VIEW vw_card_abandonement AS
WITH session_analysis AS (
    SELECT session_id, user_pseudo_id,
        MAX(CASE WHEN event_name = 'add_to_cart' THEN 1 ELSE 0 END) AS added_to_cart,
        MAX(CASE WHEN event_name = 'purchase'    THEN 1 ELSE 0 END) AS purchased
    FROM cleaned_data_dedup
    WHERE session_id IS NOT NULL
    GROUP BY session_id, user_pseudo_id
),
cart_analysis AS (
    SELECT COUNT(*) AS Cart_sessions,
           SUM(CASE WHEN purchased = 1 THEN 1 ELSE 0 END) AS converted_sessions
    FROM session_analysis
    WHERE added_to_cart = 1
)
SELECT Cart_sessions,
       converted_sessions AS purchased_session,
       Cart_sessions - converted_sessions AS Abandonement_sessions,
       ROUND((Cart_sessions - converted_sessions) * 100.0 / NULLIF(Cart_sessions, 0), 2) AS card_Abandonement_rate
FROM cart_analysis;


CREATE OR REPLACE VIEW vw_checkout_abandonement AS
WITH session_analysis AS (
    SELECT session_id, user_pseudo_id,
        MAX(CASE WHEN event_name = 'begin_checkout' THEN 1 ELSE 0 END) AS checkout_begins,
        MAX(CASE WHEN event_name = 'purchase'       THEN 1 ELSE 0 END) AS purchased
    FROM cleaned_data_dedup
    WHERE session_id IS NOT NULL
    GROUP BY session_id, user_pseudo_id
),
checkout_analysis AS (
    SELECT COUNT(*) AS checkout_session,
           SUM(CASE WHEN purchased = 1 THEN 1 ELSE 0 END) AS converted_session
    FROM session_analysis
    WHERE checkout_begins = 1
)
SELECT checkout_session,
       converted_session AS purchased_session,
       checkout_session - converted_session AS checkout_abandonement,
       ROUND((checkout_session - converted_session) * 100.0 / NULLIF(checkout_session, 0), 2) AS checkout_abandonement_rate
FROM checkout_analysis;


CREATE OR REPLACE VIEW vw_traffic_source AS
WITH session_data AS (
    SELECT user_pseudo_id, session_id, traffic_source,
        MIN(CASE WHEN event_name = 'view_item'      THEN event_timestamp END) AS view_time,
        MIN(CASE WHEN event_name = 'add_to_cart'    THEN event_timestamp END) AS cart_time,
        MIN(CASE WHEN event_name = 'begin_checkout' THEN event_timestamp END) AS checkout_time,
        MIN(CASE WHEN event_name = 'purchase'       THEN event_timestamp END) AS purchase_time
    FROM cleaned_data_dedup
    WHERE session_id IS NOT NULL
    GROUP BY user_pseudo_id, session_id, traffic_source
),
funnel AS (
    SELECT traffic_source,
        COUNT(CASE WHEN view_time IS NOT NULL THEN 1 END) AS V,
        COUNT(CASE WHEN cart_time > view_time THEN 1 END) AS C,
        COUNT(CASE WHEN checkout_time > cart_time AND cart_time > view_time THEN 1 END) AS B,
        COUNT(CASE WHEN purchase_time > checkout_time
                    AND checkout_time > cart_time
                    AND cart_time > view_time THEN 1 END) AS P
    FROM session_data
    GROUP BY traffic_source
)
SELECT traffic_source,
       V AS product_views,
       C AS add_to_cart,
       B AS checkout_started,
       P AS purchases,
       ROUND((V - C) * 100.0 / NULLIF(V, 0), 2) AS view_to_cart_dropoff,
       ROUND((C - B) * 100.0 / NULLIF(C, 0), 2) AS cart_to_checkout_dropoff,
       ROUND((B - P) * 100.0 / NULLIF(B, 0), 2) AS checkout_to_purchase_dropoff
FROM funnel
ORDER BY V DESC;


CREATE OR REPLACE VIEW vw_traffic_medium AS
WITH session_data AS (
    SELECT user_pseudo_id, session_id, traffic_medium,
        MIN(CASE WHEN event_name = 'view_item'      THEN event_timestamp END) AS view_time,
        MIN(CASE WHEN event_name = 'add_to_cart'    THEN event_timestamp END) AS cart_time,
        MIN(CASE WHEN event_name = 'begin_checkout' THEN event_timestamp END) AS checkout_time,
        MIN(CASE WHEN event_name = 'purchase'       THEN event_timestamp END) AS purchase_time
    FROM cleaned_data_dedup
    WHERE session_id IS NOT NULL
    GROUP BY user_pseudo_id, session_id, traffic_medium
),
funnel AS (
    SELECT traffic_medium,
        COUNT(CASE WHEN view_time IS NOT NULL THEN 1 END) AS V,
        COUNT(CASE WHEN cart_time > view_time THEN 1 END) AS C,
        COUNT(CASE WHEN checkout_time > cart_time AND cart_time > view_time THEN 1 END) AS B,
        COUNT(CASE WHEN purchase_time > checkout_time
                    AND checkout_time > cart_time
                    AND cart_time > view_time THEN 1 END) AS P
    FROM session_data
    GROUP BY traffic_medium
)
SELECT traffic_medium,
       V AS product_views,
       C AS add_to_cart,
       B AS checkout_started,
       P AS purchases,
       ROUND((V - C) * 100.0 / NULLIF(V, 0), 2) AS view_to_cart_dropoff,
       ROUND((C - B) * 100.0 / NULLIF(C, 0), 2) AS cart_to_checkout_dropoff,
       ROUND((B - P) * 100.0 / NULLIF(B, 0), 2) AS checkout_to_purchase_dropoff
FROM funnel
ORDER BY V DESC;

CREATE OR REPLACE VIEW vw_device_category AS
WITH session_data AS (
SELECT
user_pseudo_id,session_id,device_category,

MIN(CASE WHEN event_name = 'view_item'
THEN event_timestamp END) AS view_time,

MIN(CASE WHEN event_name = 'add_to_cart'
THEN event_timestamp END) AS cart_time,

MIN(CASE WHEN event_name = 'begin_checkout'
THEN event_timestamp END) AS checkout_time,

MIN(CASE WHEN event_name = 'purchase'
THEN event_timestamp END) AS purchase_time

FROM cleaned_data_dedup
WHERE session_id IS NOT NULL
GROUP BY user_pseudo_id, session_id, device_category
),

funnel AS (
SELECT
device_category,

COUNT(CASE WHEN view_time IS NOT NULL
THEN 1 END) AS V,

COUNT(CASE WHEN cart_time > view_time
THEN 1 END) AS C,

COUNT(CASE WHEN checkout_time > cart_time
AND cart_time > view_time
THEN 1 END) AS B,

COUNT(CASE WHEN purchase_time > checkout_time
AND checkout_time > cart_time
AND cart_time > view_time
THEN 1 END) AS P

FROM session_data
GROUP BY device_category
)

SELECT
    device_category,
    V AS product_views,
    C AS add_to_cart,
    B AS checkout_started,
    P AS purchases,

ROUND((V-C)*100.0/NULLIF(V,0),2) AS view_to_cart_dropoff,

ROUND((C-B)*100.0/NULLIF(C,0),2) AS cart_to_checkout_dropoff,

ROUND((B-P)*100.0/NULLIF(B,0),2) AS checkout_to_purchase_dropoff
FROM funnel
ORDER BY V DESC;



SELECT * FROM vw_card_abandonement;
SELECT * FROM vw_checkout_abandonement;
SELECT * FROM vw_funnel_dropoff;
 
 
 
 





