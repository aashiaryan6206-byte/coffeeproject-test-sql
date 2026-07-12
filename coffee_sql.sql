use monday_coffee;
-- select*from city;
-- select*from customers;
-- select*from products;
-- select*from sales;

-- q1 coffee customeers count
-- how many people in each city are estimated to consume coffee,given that 25% of the population does?  

--  select
--    city_name,
--    round((population *0.25)/1000000,3) as coffe_consumer_in_percent,
--    city_rank
-- from city
--  order by 2 desc ;  
 
 -- Q2 total revenue from coffee sales
 -- what is the total revenue generated from coffe sales across all cities in the last quarter of 2023?
-- select 
-- ci.city_name,
-- sum(total) as total_revenue
-- from sales as s
-- join customers as c
-- on s.customer_id =c.customer_id
-- join city as ci
-- on ci.city_id=c.city_id
--    where
--    year(sale_date)=2023
--    and
--    quarter(sale_date)=4
--    group by 1
--    order by 2 desc
   
 -- Q3 sales count for each product
 -- select 
--   p.product_name,
--   count(s.sale_id) as total_orders
--  from products as p
--  left join
--  sales as s
--  on s.product_id=p.product_id
--  group by 1
--  order by 2 desc


-- Q4 avg sales amount per city
-- city and total sale
-- num of cust in these city 
-- select 
-- ci.city_name,
-- sum(s.total) as total_revenue,
-- count(distinct c.customer_id) as total_cust,
-- round(sum(s.total)/count(distinct c.customer_id ),2) as avg_sale_pr_cust


--  from sales as s
--  join 
--  customers as c
--  on s.customer_id=c.customer_id
--  join city as ci
--  on ci.city_id=c.city_id
--  group by 1
--  order by 2 desc


-- Q5 city popullation and coffee consumers  
-- return city_name,total current cust,estimated coffee consumers 

-- with city_table as
-- (select 
-- city_name,
-- round((population*0.25)/1000000,2) as coffee_consumer
-- from city
-- ),

-- customer_table as
-- (
-- select
--    ci.city_name,
--    count(distinct c.customer_id) as unique_cust
-- from sales as s
-- join customers as c
-- on c.customer_id=s.customer_id
-- join 
--  city as ci
-- on ci.city_id=c.city_id

-- group by 1
-- order by 2 desc

-- )
-- select 
--  ct.city_name,
--  ct.coffee_consumer,
--  cit.unique_cust
-- from city_table as ct
-- join
-- customer_table as cit
-- on cit.city_name=ct.city_name  

-- Q6  top selling products as city
-- what are the top 3 selling products in each city based on sales value
-- select *from
-- (
--  select
--  ci.city_name,
--  p.product_name,
--  count(s.sale_id) as total_revenue,
--  dense_rank()over(partition by ci.city_name order by count(s.sale_id)desc) as rank_product
--  from sales as s
--  join products as p
--  on s.product_id=p.product_id
--  join customers as c
--  on c.customer_id=s.customer_id
--  join city as ci
--  on ci.city_id=c.city_id
--  group by 1,2
--  ) as t1
--  where rank_product<=3



-- Q7 customer segmentation by city
-- how many unique cutomers are there in each city who have purchased coffee product
-- select
--   ci.city_name,
--   count(distinct c.customer_name) as uni_cust


-- from sales as s
--  join products as p
-- on s.product_id=p.product_id
-- join customers as c
-- on c.customer_id=s.customer_id
-- join city as ci
-- on ci.city_id=c.city_id
-- where 
-- s.product_id in (1,2,3,4,5,6,7,8,9,10,11,12,13,14)
-- group by 1


-- Q8 avg sales vs rent
-- find each city and their avg sale per cust and avg rent pe cust

-- with city_table
-- as
-- (
-- select 
-- ci.city_name,
-- count(distinct s.customer_id) as total_cust,
-- round(
--   sum(s.total)/count(distinct s.customer_id),2) as avg_sale_per_cust 

-- from city as ci
-- left join 
-- customers as c
-- on c.city_id=ci.city_id
-- join sales as s
-- on s.customer_id=c.customer_id
-- group by 1
-- order by 2 desc
-- ),
-- rent_table as
-- (
-- select 
-- city_name,
-- estimated_rent
-- from city
-- )
-- select
-- cr.city_name,
-- cr.estimated_rent,
-- ct.total_cust,
-- ct.avg_sale_per_cust ,
-- round(
-- (cr.estimated_rent)/(ct.total_cust),2 )as avg_rent_per_cust

-- from rent_table as cr
-- join city_table as ct
-- on cr.city_name=ct.city_name
-- order by 4 desc


-- Q9 monthly sales growth
-- sales growth rate:calculate the percen growth or (decline) un sales over different time periods(monthly)
-- by each city
-- with monthly_sales
-- as
-- (
-- select 
-- city_name,
-- extract(month from s.sale_date) as month,
-- extract(year from s.sale_date ) as year,
-- sum(s.total) as total
-- from sales as s
-- join customers as c
-- on s.customer_id=c.customer_id
-- join city as ci
-- on ci.city_id=c.city_id
-- group by 1,2,3
-- order by 1,3,2
-- ),
-- growth_rate
-- as
-- (
-- select
-- city_name,
-- month,
-- year,
-- total as cust_month_sale,
-- lag(total,1) over(partition by city_name order by year,month) as last_month
-- from monthly_sales
-- )
-- select 
-- city_name,
-- month,
-- year,
-- cust_month_sale,
-- last_month,
-- round((cust_month_sale-last_month)/last_month*100,2)
-- from growth_rate
-- where 
-- last_month is not null

 
-- Q10 market potential analysis
-- identify top 3 city on highest sales,return city name,total sale,total rent,total cust,
-- estimated coffee consumers
with city_table as
(
select 
ci.city_name,
count(distinct s.customer_id) as total_cust,
round(
sum(s.total)/count(distinct s.customer_id),2) as avg_sale_per_cust 

from sales as s
join customers as c
on c.customer_id=s.customer_id
join city as ci
on ci.city_id=c.city_id
group by 1
order by 2 desc),
rent_table as
(
select 
city_name,
estimated_rent,
round((population*0.25)/1000000,2) as est_coffee_cons
from city
)
select
cr.city_name,
cr.estimated_rent as total_rent,
ct.total_cust,
ct.avg_sale_per_cust ,
est_coffee_cons,
round(
(cr.estimated_rent)/(ct.total_cust),2 )as avg_rent_per_cust

from rent_table as cr
join city_table as ct
on cr.city_name=ct.city_name
order by 2 desc










