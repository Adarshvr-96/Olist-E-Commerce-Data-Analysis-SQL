use olist_case_study

-- Beginner Level (Manager’s Quick Questions)

-- 1. Customer Locations for New Marketing Campaign

-- Marketing team wants to know:
   --“In which 5 states do we have the highest number of unique customers, so we can target ads there?”


   select top 5 
   customer_state,
   count(distinct customer_id) as count_of_uniq_customers 
   from olist_customers
   group by customer_state
   order by count_of_uniq_customers desc


-- 2. Product Weight Check for Shipping Costs

-- Logistics wants to know:
   --“List the 10 heaviest products we’ve sold in the past year so we can re-check our shipping fees.”

   select top 10 
   p.product_id,
   p.product_weight_g
   from olist_order_items as oi
         join  olist_products as p
		   on p.product_id = oi.product_id
		 join olist_orders as o 
		   on oi.order_id = o.order_id 
   where year(o.order_purchase_timestamp) = 2018
   order by p.product_weight_g desc


-- 3. First-Time Buyer Count

--Growth team wants to know:
  --“How many customers placed exactly 1 order last year?”


select count(*) as cust_with_one_order 
from(
select customer_id
  from olist_orders 
  where year(order_purchase_timestamp) = 2018
  group by customer_id
  having count(order_id) = 1
) as single_order_customers;
 

----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------

--Intermediate Level (Cross-Team Insights)

----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------
-- 4. Seller Performance for Bonus Payouts

-- Finance asks:
   --“Which sellers generated more than R$50,000 in revenue in the last 6 months?”

declare @max_date date;
declare @six_months_ago date;

select @max_date = max(order_purchase_timestamp) 
from olist_orders

set @six_months_ago = dateadd(month, -6, @max_date);

select s.seller_id,
           sum(oi.price + oi.freight_value)  as rev
from olist_sellers s
   join olist_order_items oi on s.seller_id = oi.seller_id
   join olist_orders o on o.order_id = oi.order_id
   join olist_order_payments op on op.order_id = o.order_id
where o.order_purchase_timestamp between @six_months_ago and @max_date
   group by s.seller_id
   having sum(oi.price + oi.freight_value) > 50000
   order by rev desc

-- 5. Customer Complaint Hotspots

-- Customer Service asks:
   --“Which states have the lowest average review scores, so we can investigate product/service issues?”


select 
   c.customer_state,
   count(distinct o.order_id) as total_orders,
   round(avg(r.review_score * 1.0), 2) as avg_review_score,
   count(r.review_id) as total_reviews
from olist_orders o
   join olist_customers c on c.customer_id = o.customer_id 
   join olist_order_reviews r on r.order_id = o.order_id
group by c.customer_state
order by avg_review_score asc


-- 6. Delivery Delay Problem

-- Logistics asks:
   --“List the top 5 sellers with the highest average delivery delays in days.”

select top 5 
   oi.seller_id,
   avg(datediff(day, o.order_estimated_delivery_date, o.order_delivered_customer_date)) as avg_delay_days
from olist_orders o 
   join olist_order_items oi on o.order_id = oi.order_id
      where o.order_delivered_customer_date is not null
	  and
	  o.order_estimated_delivery_date is not null
	  and datediff(day, o.order_estimated_delivery_date, o.order_delivered_customer_date) > 0
group by oi.seller_id
order by avg_delay_days desc


-- 7. Payment Type Preferences

-- Finance asks:
   --“What is the most common payment method for orders above R$1,000?”

select top 1
   payment_type,
   count(*) as total_orders 
from olist_order_payments
	where payment_value > 1000
	group by payment_type
	order by total_orders desc


   -------------------------------------------------------------------------------------------------------
   -------------------------------------------------------------------------------------------------------

-- Advanced Level (Operational Improvement & Strategic Insights)

   --------------------------------------------------------------------------------------------------------
   --------------------------------------------------------------------------------------------------------


-- 8. Product Category Profitability

-- Category managers want to know:
   --“Which product categories bring in the most total revenue and have above-average review scores?”

with overall_avg as(
     select avg(cast(review_score as float)) as avg_score
   from olist_order_reviews
   ),
category_stats as(
 select 
    p.product_category_name,
    sum(oi.price + oi.freight_value) as total_rev,
    avg(cast(r.review_score as float)) as avg_review_score
from olist_order_items oi 
join olist_products p on oi.product_id = p.product_id
join olist_order_reviews r on r.order_id = oi.order_id
group by p.product_category_name
) 
select * from category_stats
where avg_review_score > (select avg_score from overall_avg)
order by total_rev desc

-- 9. High Return Risk Products

-- Customer Service asks:
   --“Which products have the highest percentage of low ratings (1 or 2 stars), so we can review quality?”


select 
   p.product_id,
   p.product_category_name,
   count(case when r.review_score <= 2 then 1 end) * 100.0 / count(*) as low_rating_perc,
   count(*) as total_reviews,
   count(case when r.review_score <= 2 then 1 end) as low_rating_count
 from olist_order_items as oi
 join olist_products p on p.product_id = oi.product_id
 join olist_order_reviews r on r.order_id = oi.order_id 
group by p.product_id, p.product_category_name
order by low_rating_perc desc


-- 10. Repeat Purchase Frequency

-- Growth team asks:
   --“Which customer segments (based on state) have the highest repeat purchase rate?”

with cust_ordercount as (
   select 
       c.customer_id,
	   c.customer_state,
	   count(distinct o.order_id) as total_orders
   from olist_customers c
   join olist_orders o  on o.customer_id = c.customer_id
   group by c.customer_id, c.customer_state
), 
state_reapeat_stats as (
   select 
     customer_state,
	 count(*) as total_customers,
	 sum(case when total_orders > 1 then 1 else 0 end) as repeat_customers
   from cust_ordercount
   group by customer_state
)
select 
   customer_state,
   total_customers,
   repeat_customers,
   (repeat_customers * 100.0 / total_customers) as repeat_purchase_rate
from state_reapeat_stats
order by repeat_purchase_rate desc


WITH customer_orders AS (
    SELECT 
        o.customer_id, 
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM olist_orders o
    GROUP BY o.customer_id
)
SELECT 
    c.customer_state,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    SUM(CASE WHEN co.total_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    CAST(SUM(CASE WHEN co.total_orders > 1 THEN 1 ELSE 0 END) AS FLOAT) 
        / COUNT(DISTINCT c.customer_id) AS repeat_purchase_rate
FROM customer_orders co
JOIN olist_customers c
    ON co.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY repeat_purchase_rate DESC;



-- 11. Multi-Seller Orders

-- Logistics asks:
   --“How many orders contain items from more than 3 distinct sellers? These are more expensive to ship.”

WITH SellerCountPerOrder AS (
    SELECT
        o.order_id,
        COUNT(DISTINCT oi.seller_id) AS distinct_sellers,
        SUM(oi.freight_value) AS total_shipping_cost
    FROM olist_orders o
    JOIN olist_order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id
),
AvgShipping AS (
    SELECT AVG(total_shipping_cost) AS avg_shipping_cost
    FROM SellerCountPerOrder
)
SELECT 
    s.order_id,
    s.distinct_sellers,
    s.total_shipping_cost
FROM SellerCountPerOrder s
CROSS JOIN AvgShipping a
WHERE s.distinct_sellers > 3
  AND s.total_shipping_cost > a.avg_shipping_cost
ORDER BY s.total_shipping_cost DESC;


-----------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------


-- Expert Level (Business Optimization)

-----------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------


-- 12. Late Delivery Impact on Reviews

-- CEO asks:
   --“Is there a correlation between late deliveries and low review scores?”

select 
     r.review_score,
	 avg(DATEDIFF(day,o.order_delivered_customer_date, o.order_estimated_delivery_date)) as delay_days,
	 count(*) as total_orders
from olist_orders  o
     join olist_order_reviews r
	 on o.order_id = r.order_id
group by r.review_score
order by r.review_score


-- 13. Seasonal Demand Patterns

-- Merchandising team asks:
   --“Which product categories see the biggest spike in sales during November–December?”

with monthly_sales as (
    select 
        p.product_category_name,
        month(o.order_purchase_timestamp) as month_num,
        sum(oi.price) as total_sales
    from olist_order_items oi
    join olist_products p 
        on oi.product_id = p.product_id
    join olist_orders o 
        on oi.order_id = o.order_id
    where o.order_status = 'delivered'
    group by p.product_category_name, month(o.order_purchase_timestamp)
),
category_avg as (
    select 
        product_category_name,
        avg(case when month_num IN (11, 12) then total_sales end) as nov_dec_avg,
        avg(case when month_num NOT IN (11, 12) then total_sales end) as other_months_avg
    from monthly_sales
    group by product_category_name
)
select 
    product_category_name,
    nov_dec_avg,
    other_months_avg,
    (nov_dec_avg - other_months_avg) as sales_spike,
    round(((nov_dec_avg - other_months_avg) / nullif(other_months_avg,0)) * 100, 2) as percent_increase
from category_avg
order by percent_increase desc

-- 14. Customer Lifetime Value

-- Finance asks:
   --“List the top 20 customers by total spending since they joined, so we can run a loyalty program.”

select top 20
   c.customer_id,
   sum(oi.price + oi.freight_value) as total_spent,
   count(distinct o.order_id) as total_orders,
   min(o.order_purchase_timestamp) as first_order_date
from olist_customers c
   join olist_orders o on o.customer_id = c.customer_id
   join olist_order_items oi on o.order_id  = oi.order_id
  where o.order_status = 'delivered'
group by c.customer_id
order by total_spent desc

-- 15. Seller Churn Risk

--Marketplace team asks:
  --“Identify sellers who haven’t had any sales in the last 3 months.”

select s.seller_id
from olist_sellers s 
	left join olist_order_items oi on s.seller_id  = oi.seller_id
	left join olist_orders o on o.order_id = oi.order_id
        and o.order_status = 'delivered'
        and o.order_purchase_timestamp >= dateadd(month, -3, getdate())
where o.order_id is null

--AI code --

-- Use the dataset’s latest order date to define "last 3 months"
DECLARE @max_ts DATETIME;
SELECT @max_ts = MAX(o.order_purchase_timestamp)
FROM olist_orders AS o;

DECLARE @cutoff DATETIME = DATEADD(MONTH, -3, @max_ts);

-- Sellers with NO delivered sales in the last 3 months
SELECT s.seller_id
-- , s.seller_city, s.seller_state   -- optional context
FROM olist_sellers AS s
WHERE NOT EXISTS (
    SELECT 1
    FROM olist_order_items AS oi
    JOIN olist_orders AS o
        ON o.order_id = oi.order_id
    WHERE oi.seller_id = s.seller_id
      AND o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= @cutoff
);





























