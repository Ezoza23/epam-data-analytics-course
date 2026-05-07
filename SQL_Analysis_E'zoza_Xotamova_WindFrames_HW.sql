-- task 1
-- with all_sales as (
-- select
-- co.country_region,
-- t.calendar_year,
-- ch.channel_desc,
-- s.amount_sold
-- from sh.sales s
-- join sh.times t on s.time_id = t.time_id
-- join sh.channels ch on s.channel_id = ch.channel_id
-- join sh.customers cu on s.cust_id = cu.cust_id
-- join sh.countries co on cu.country_id = co.country_id
-- where t.calendar_year between 1999 and 2001
-- and co.country_region in ('Americas', 'Asia', 'Europe')
-- ),

-- channel_totals as (
-- select
-- country_region,
-- calendar_year,
-- channel_desc,
-- sum(amount_sold) as channel_amount
-- from all_sales
-- group by country_region, calendar_year, channel_desc
-- ),

-- region_totals as (
-- select
-- country_region,
-- calendar_year,
-- sum(amount_sold) as region_amount
-- from all_sales
-- group by country_region, calendar_year
-- ),

-- channel_pct as (
-- select
-- ct.country_region,
-- ct.calendar_year,
-- ct.channel_desc,
-- ct.channel_amount,
-- round(ct.channel_amount * 100.0 / rt.region_amount, 2) as pct_by_channels
-- from channel_totals ct
-- join region_totals rt
-- on ct.country_region = rt.country_region
-- and ct.calendar_year = rt.calendar_year
-- )

-- select
-- country_region,
-- calendar_year,
-- channel_desc,
-- to_char(channel_amount, 'fm999,999,999') || ' $' as amount_sold,
-- to_char(pct_by_channels, 'fm990.99') || ' %' as "% by channels",
-- to_char(
-- lag(pct_by_channels) over (
-- partition by country_region, channel_desc
-- order by calendar_year
-- ),
-- 'fm990.99'
-- ) || ' %' as "% previous period",
-- to_char(
-- round(
-- pct_by_channels -
-- lag(pct_by_channels) over (
-- partition by country_region, channel_desc
-- order by calendar_year
-- ),
-- 2
-- ),
-- 'fm990.99'
-- ) || ' %' as "% diff"
-- from channel_pct
-- order by country_region, calendar_year, channel_desc;


-- task 2
with daily_sales as (
select
t.calendar_week_number,
t.time_id,
t.day_name,
sum(s.amount_sold) as sales
from sh.sales s
join sh.times t on s.time_id = t.time_id
where t.calendar_year = 1999
and t.calendar_week_number in (49, 50, 51)
group by t.calendar_week_number, t.time_id, t.day_name
)

select
calendar_week_number,
time_id,
day_name,
round(sales, 2) as sales,
sum(sales) over (
order by time_id
) as cum_sum,
round(
avg(sales) over (
order by time_id
rows between 1 preceding and 1 following
),
2
) as centered_3_day_avg
from daily_sales
order by time_id;


-- task 3

-- example 1: rows
-- rows defines the frame by physical row position relative to the current row.
-- it is best suited for time-ordered data where each row represents a single time step.
-- here it ensures a fixed window of the previous 6 rows plus the current row,
-- which gives a consistent 7-row rolling average regardless of value spacing.

select
t.time_id,
t.calendar_week_number,
sum(s.amount_sold) as amount_sold,
avg(sum(s.amount_sold)) over (
order by t.time_id
rows between 6 preceding and current row
) as rolling_7day_avg
from sh.sales s
join sh.times t on s.time_id = t.time_id
where t.calendar_year = 2000
group by t.time_id, t.calendar_week_number
order by t.time_id;


-- example 2: range
-- range defines the frame based on logical values of the order by column,
-- not on physical row positions.
-- here it treats all rows with the same calendar_year as peers,
-- making the cumulative sum progress at the year level instead of row level,
-- which is appropriate for yearly aggregation trends.

select
ch.channel_desc,
t.calendar_year,
sum(s.amount_sold) as amount_sold,
sum(sum(s.amount_sold)) over (
partition by ch.channel_desc
order by t.calendar_year
range between unbounded preceding and current row
) as cumulative_sales
from sh.sales s
join sh.times t on s.time_id = t.time_id
join sh.channels ch on s.channel_id = ch.channel_id
where t.calendar_year between 1998 and 2001
group by ch.channel_desc, t.calendar_year
order by ch.channel_desc, t.calendar_year;


-- example 3: groups
-- groups defines the frame based on peer groups formed by identical order by values.
-- each group represents a unique combination of year and quarter.
-- this allows the window to move across full quarter groups rather than individual rows,
-- which is ideal for comparing aggregated quarterly performance in a rolling window.

select
co.country_region,
t.calendar_year,
t.calendar_quarter_number,
sum(s.amount_sold) as amount_sold,
avg(sum(s.amount_sold)) over (
partition by co.country_region
order by t.calendar_year, t.calendar_quarter_number
groups between 1 preceding and 1 following
) as moving_3qtr_avg
from sh.sales s
join sh.times t on s.time_id = t.time_id
join sh.customers cu on s.cust_id = cu.cust_id
join sh.countries co on cu.country_id = co.country_id
where t.calendar_year between 1999 and 2001
and co.country_region in ('Americas', 'Asia', 'Europe')
group by co.country_region, t.calendar_year, t.calendar_quarter_number
order by co.country_region, t.calendar_year, t.calendar_quarter_number;