-- -- TASK 1
-- Step 1: Aggregate sales per customer per channel
-- WHY:
-- We cannot rank raw transactions because one customer may have many small rows.
-- Business logic requires ranking based on TOTAL sales per customer.
with customer_sales as (
select channel_id, cust_id, sum(amount_sold) as total_sales
from sh.sales
group by channel_id, cust_id
),

-- Step 2: Compute total sales per channel
-- WHY:
-- We need this to calculate the KPI (sales_percentage).
-- Window functions like SUM() OVER(PARTITION BY ...) are not allowed,
-- so we compute totals in a separate CTE and join later.
channel_totals as (
select channel_id, sum(total_sales) as channel_total
from customer_sales
group by channel_id
)

-- Step 3: Final selection
select ch.channel_desc, c.cust_last_name, c.cust_first_name,
-- Format total sales to 2 decimal places
-- WHY:
-- Reports should have consistent numeric formatting (business requirement)
round(cs.total_sales, 2) as total_sales,
-- KPI: percentage contribution within the channel
-- WHY:
-- Shows relative importance of each customer, not just absolute value
-- Multiply by 100 and format to 4 decimal places as required
concat(round((cs.total_sales / ct.channel_total) * 100, 4),'%') as sales_percentage
from customer_sales cs
inner join channel_totals ct 
on cs.channel_id = ct.channel_id
inner join sh.customers c on c.cust_id=cs.cust_id
inner join sh.channels ch on ch.channel_id=cs.channel_id
-- Step 4: Filter TOP 5 per channel WITHOUT window functions
-- WHY:
-- Since ROW_NUMBER() is not allowed, we simulate ranking using a correlated subquery.
-- Logic:
-- Count how many customers in the same channel have higher sales.
-- If fewer than 5 customers are above → this customer is in top 5.
where (
select count(*) 
from customer_sales cs2
where cs2.channel_id = cs.channel_id
and cs2.total_sales > cs.total_sales
) < 5

-- Step 5: Order results
-- WHY:
-- First group results by channel for readability,
-- then sort customers within each channel by descending sales
order by ch.channel_desc, cs.total_sales desc;



-- TASK 2
-- Step 1: Aggregate sales per product and per quarter
-- WHY: We need to transform (pivot) row-based sales into columns (q1-q4).
-- Using CASE WHEN inside SUM allows us to "bucket" sales into specific quarters 
-- based on the calendar_quarter_number from the sh.times table.
with product_sales as (
select p.prod_name as product_name, 
sum(case when d.calendar_quarter_number = 1 then s.amount_sold else 0 end) as q1,
sum(case when d.calendar_quarter_number = 2 then s.amount_sold else 0 end) as q2,
sum(case when d.calendar_quarter_number = 3 then s.amount_sold else 0 end) as q3,
sum(case when d.calendar_quarter_number = 4 then s.amount_sold else 0 end) as q4,
sum(s.amount_sold) as total_sales
from sh.sales s inner join sh.products p on s.prod_id = p.prod_id
inner join sh.customers ct on ct.cust_id = s.cust_id
inner join sh.countries r on ct.country_id = r.country_id
join sh.times d on s.time_id = d.time_id
where p.prod_category = 'Photo'      
and r.country_region = 'Asia'  
and d.calendar_year = 2000      
group by p.prod_name),

-- Step 2: Compute overall total (YEAR_SUM) for the entire result set
-- WHY: The task requires a single total for the whole report ('YEAR_SUM').
-- We compute this in a separate CTE so we can attach it to every row later.
year_total as (select sum(total_sales) as year_sum from product_sales)

-- Step 3: Final output to match the image format
-- WHY: We apply ROUND(..., 2) here to satisfy the requirement for two decimal places.
-- We use a CROSS JOIN to the 'year_total' CTE so the grand total is available 
-- as a column on every product row, matching the requested layout.
select ps.product_name,
round(ps.q1, 2) as q1,
round(ps.q2, 2) as q2,
round(ps.q3, 2) as q3,
round(ps.q4, 2) as q4,
round(yt.year_sum, 2) as year_sum
from product_sales ps
cross join year_total yt   

-- Step 4: Order by YEAR_SUM (as requested in the task)
-- WHY: Sorting by year_sum desc ensures the products contributing to the 
-- highest overall sales appear at the top. We include product_name as a 
-- secondary sort to keep the list alphabetical if sales are tied.
order by year_sum desc, ps.product_name;


-- TASK 3
-- Step 1: Aggregate sales per customer per channel for target years
-- WHY: We need to calculate a single total for each customer per channel 
-- specifically for 1998, 1999, and 2001 to rank their combined performance.
with customer_channel_sales as (
select s.channel_id, c.cust_id, c.cust_last_name, c.cust_first_name,
sum(s.amount_sold) as total_sales from sh.sales s 
inner join sh.customers c on s.cust_id = c.cust_id
inner join sh.times t on s.time_id = t.time_id
-- WHY: This filter ensures only the three specific years contribute to the sales sum.
where t.calendar_year in (1998, 1999, 2001)
group by s.channel_id, c.cust_id, c.cust_last_name, c.cust_first_name)

-- Step 2: Final Selection and Formatting
-- WHY: We include the customer identifiers and descriptive channel names 
-- to produce a human-readable report.
select ch.channel_desc, cs.cust_id, cs.cust_last_name, cs.cust_first_name,
round(cs.total_sales, 2) as amount_sold
from customer_channel_sales cs
inner join sh.channels ch on cs.channel_id = ch.channel_id

-- Step 3: Perform "Separate Calculations" per Channel (Top 300 filter)
-- WHY: We use a correlated subquery to simulate a rank without window functions.
-- Logic: It counts how many OTHER customers in the SAME channel (cs2.channel_id = cs.channel_id)
-- have higher sales than the current row. If the count is < 300, the customer is in the Top 300.
where (
select count(*) 
from customer_channel_sales cs2
where cs2.channel_id = cs.channel_id
and cs2.total_sales > cs.total_sales
) < 300

-- Step 4: Organize the report
-- WHY: Results are categorized by channel name, then sorted by sales 
-- descending to show the top earners at the top of each section.
order by ch.channel_desc, cs.total_sales desc;


-- TASK 4
-- Step 1: Filter and Aggregate Sales
-- WHY: We need to pull descriptive names for categories, regions, and months.
-- We join through customers to reach the country/region information.
select t.calendar_month_desc as month, p.prod_category as product_category, 
round(sum(case when co.country_region = 'Americas' then s.amount_sold else 0 end), 0) as "Americas SALES",
round(sum(case when co.country_region = 'Europe' then s.amount_sold else 0 end), 0) as "Europe SALES"
from sh.sales s inner join sh.products p on s.prod_id = p.prod_id
inner join sh.customers c on s.cust_id = c.cust_id
inner join sh.countries co on c.country_id = co.country_id
inner join sh.times t on s.time_id = t.time_id

-- Step 2: Specific Filtering Requirements
where t.calendar_year = 2000
and t.calendar_month_number in (1, 2, 3) -- Jan, Feb, Mar
and co.country_region in ('Europe', 'Americas')

-- Step 3: Grouping and Alphabetical Sorting
-- WHY: Business requires results organized by month and then by category.
group by t.calendar_month_desc, t.calendar_month_number, p.prod_category
order by t.calendar_month_number, p.prod_category;