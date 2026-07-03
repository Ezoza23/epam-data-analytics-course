-- task 7: dimensional layer objects (bl_dm)

create schema if not exists bl_dm;

-- 1. drop existing tables (ensures rerunnability)
drop table if exists bl_dm.fact_sales cascade;
drop table if exists bl_dm.fact_payments cascade;
drop table if exists bl_dm.dim_employees_scd2 cascade;
drop table if exists bl_dm.dim_customers cascade;
drop table if exists bl_dm.dim_stores cascade;
drop table if exists bl_dm.dim_products cascade;
drop table if exists bl_dm.dim_time cascade;

-- 2. create dimension tables (with explicit not null constraints)
-- a. time dimension
create table bl_dm.dim_time (
time_surr_id date primary key,
calendar_year int not null,
calendar_quarter varchar(10) not null,
calendar_month_num int not null,
day_of_week varchar(15) not null);

-- b. products dimension (flattened product + category)
create table bl_dm.dim_products (
product_surr_id bigint primary key,
product_src_id bigint not null,
product_desc varchar(255) not null,
category_name varchar(255) not null,
insert_dt date not null,
update_dt date not null);

-- c. stores dimension (flattened store + address + geography)
create table bl_dm.dim_stores (
store_surr_id bigint primary key,
store_src_id bigint not null,
store_address varchar(255) not null,
city varchar(255) not null,
postal_code varchar(20) not null,
country_name varchar(255) not null,
region varchar(255) not null,
economic_region varchar(255) not null,
insert_dt date not null,
update_dt date not null);

-- d. customers dimension (flattened customer + address + geography)
create table bl_dm.dim_customers (
customer_surr_id bigint primary key,
customer_src_id bigint not null,
first_name varchar(255) not null,
last_name varchar(255) not null,
email varchar(255) not null,
customer_address varchar(255) not null,
city varchar(255) not null,
country_name varchar(255) not null,
insert_dt date not null,
update_dt date not null);

-- e. employees scd type 2 dimension
create table bl_dm.dim_employees_scd2 (
employee_surr_id bigint not null,
employee_src_id bigint not null,
first_name varchar(255) not null,
last_name varchar(255) not null,
email varchar(255) not null,
start_dt date not null,
end_dt date not null,
is_active char(1) not null,
insert_dt date not null,
update_dt date not null,
primary key (employee_surr_id, start_dt));

-- 3. create fact tables
-- a. sales fact table
create table bl_dm.fact_sales (
sales_surr_id bigint primary key,
sale_src_id bigint not null,
time_surr_id date not null references bl_dm.dim_time(time_surr_id),
product_surr_id bigint not null references bl_dm.dim_products(product_surr_id),
customer_surr_id bigint not null references bl_dm.dim_customers(customer_surr_id),
store_surr_id bigint not null references bl_dm.dim_stores(store_surr_id),
employee_surr_id bigint not null,
insert_dt date not null,
update_dt date not null);

-- b. payments fact table
create table bl_dm.fact_payments (
payment_surr_id bigint primary key,
payment_src_id bigint not null,
sales_surr_id bigint not null references bl_dm.fact_sales(sales_surr_id),
customer_surr_id bigint not null references bl_dm.dim_customers(customer_surr_id),
employee_surr_id bigint not null,
amount numeric(10,2) not null,
insert_dt date not null,
update_dt date not null);

commit;

-- 4. inject default system rows (required property)
-- time default row
insert into bl_dm.dim_time (time_surr_id, calendar_year, calendar_quarter, calendar_month_num, day_of_week)
select '1900-01-01'::date, 1900, 'na', -1, 'na'
where not exists (select 1 from bl_dm.dim_time where time_surr_id = '1900-01-01'::date);

-- products default row
insert into bl_dm.dim_products (product_surr_id, product_src_id, product_desc, category_name, insert_dt, update_dt)
select -1, -1, 'na_product', 'na_category', '1900-01-01'::date, '1900-01-01'::date
where not exists (select 1 from bl_dm.dim_products where product_surr_id = -1);

-- stores default row
insert into bl_dm.dim_stores (store_surr_id, store_src_id, store_address, city, postal_code, country_name, region, economic_region, insert_dt, update_dt)
select -1, -1, 'na_address', 'na_city', 'na', 'na_country', 'na_region', 'na_economic_region', '1900-01-01'::date, '1900-01-01'::date
where not exists (select 1 from bl_dm.dim_stores where store_surr_id = -1);

-- customers default row
insert into bl_dm.dim_customers (customer_surr_id, customer_src_id, first_name, last_name, email, customer_address, city, country_name, insert_dt, update_dt)
select -1, -1, 'na_first', 'na_last', 'na_email', 'na_address', 'na_city', 'na_country', '1900-01-01'::date, '1900-01-01'::date
where not exists (select 1 from bl_dm.dim_customers where customer_surr_id = -1);

-- employees default row
insert into bl_dm.dim_employees_scd2 (employee_surr_id, employee_src_id, first_name, last_name, email, start_dt, end_dt, is_active, insert_dt, update_dt)
select -1, -1, 'na_first', 'na_last', 'na_email', '1900-01-01'::date, '9999-12-31'::date, 'y', '1900-01-01'::date, '1900-01-01'::date
where not exists (select 1 from bl_dm.dim_employees_scd2 where employee_surr_id = -1 and start_dt = '1900-01-01'::date);

commit;


-- 1. populate dim_products
insert into bl_dm.dim_products (product_surr_id, product_src_id, product_desc, category_name, insert_dt, update_dt)
select 
p.product_surr_id,
p.product_src_id,
coalesce(p.product_desc, 'na_product'),
coalesce(c.category_name, 'na_category'),
current_date,
current_date
from bl_3nf.bl_products p
left join bl_3nf.bl_product_categories c on p.category_surr_id = c.category_surr_id
on conflict (product_surr_id) do update 
set product_desc = excluded.product_desc,
category_name = excluded.category_name,
update_dt = current_date;

commit;

-- 2. populate dim_stores
insert into bl_dm.dim_stores (store_surr_id, store_src_id, store_address, city, postal_code, country_name, region, economic_region, insert_dt, update_dt)
select 
s.store_surr_id,
s.store_src_id,
coalesce(a.address, 'na_address'),
coalesce(cit.city, 'na_city'),
coalesce(a.postal_code, 'na'),
coalesce(cnt.country_name, 'na_country'),
coalesce(reg.region, 'na_region'),
coalesce(eco.economic_region, 'na_economic_region'),
current_date,
current_date
from bl_3nf.bl_stores s
left join bl_3nf.bl_addresses a on s.address_surr_id = a.address_surr_id
left join bl_3nf.bl_cities cit on a.city_surr_id = cit.city_surr_id
left join bl_3nf.bl_countries cnt on cit.country_surr_id = cnt.country_surr_id
left join bl_3nf.bl_regions reg on cnt.region_surr_id = reg.region_surr_id
left join bl_3nf.bl_economic_regions eco on cnt.economic_region_surr_id = eco.economic_region_surr_id
on conflict (store_surr_id) do update 
set store_address = excluded.store_address,
city = excluded.city,
postal_code = excluded.postal_code,
country_name = excluded.country_name,
region = excluded.region,
economic_region = excluded.economic_region,
update_dt = current_date;

commit;

-- 3. populate dim_customers
insert into bl_dm.dim_customers (customer_surr_id, customer_src_id, first_name, last_name, email, customer_address, city, country_name, insert_dt, update_dt)
select 
cust.customer_surr_id,
cust.customer_src_id,
coalesce(cust.first_name, 'na_first'),
coalesce(cust.last_name, 'na_last'),
coalesce(cust.email, 'na_email'),
coalesce(a.address, 'na_address'),
coalesce(cit.city, 'na_city'),
coalesce(cnt.country_name, 'na_country'),
current_date,
current_date
from bl_3nf.bl_customers cust
left join bl_3nf.bl_addresses a on cust.address_surr_id = a.address_surr_id
left join bl_3nf.bl_cities cit on a.city_surr_id = cit.city_surr_id
left join bl_3nf.bl_countries cnt on cit.country_surr_id = cnt.country_surr_id
on conflict (customer_surr_id) do update 
set first_name = excluded.first_name,
last_name = excluded.last_name,
email = excluded.email,
customer_address = excluded.customer_address,
city = excluded.city,
country_name = excluded.country_name,
update_dt = current_date;

commit;

-- 4. populate dim_employees_scd2
insert into bl_dm.dim_employees_scd2 (employee_surr_id, employee_src_id, first_name, last_name, email, start_dt, end_dt, is_active, insert_dt, update_dt)
select 
emp.employee_surr_id,
emp.employee_src_id,
coalesce(emp.first_name, 'na_first'),
coalesce(emp.last_name, 'na_last'),
coalesce(emp.email, 'na_email'),
emp.start_dt,
emp.end_dt,
emp.is_active,
current_date,
current_date
from bl_3nf.bl_employees_hist emp
on conflict (employee_surr_id, start_dt) do nothing;

commit;

-- 5. populate dim_time (dynamically inferred from fact dates)
insert into bl_dm.dim_time (time_surr_id, calendar_year, calendar_quarter, calendar_month_num, day_of_week)
select distinct
sales_date,
extract(year from sales_date)::int,
'q' || extract(quarter from sales_date),
extract(month from sales_date)::int,
to_char(sales_date, 'day')
from bl_3nf.bl_sales
where sales_date is not null
on conflict (time_surr_id) do nothing;

commit;


-- 6. populate fact_sales
insert into bl_dm.fact_sales (sales_surr_id, sale_src_id, time_surr_id, product_surr_id, customer_surr_id, store_surr_id, employee_surr_id, insert_dt, update_dt)
select 
s.sales_surr_id,
s.sale_src_id,
coalesce(s.sales_date, '1900-01-01'::date),
coalesce(s.product_surr_id, -1),
coalesce(s.customer_surr_id, -1),
coalesce(s.store_surr_id, -1),
coalesce(s.employee_surr_id, -1),
current_date,
current_date
from bl_3nf.bl_sales s
on conflict (sales_surr_id) do nothing;

commit;

-- 7. populate fact_payments
insert into bl_dm.fact_payments (payment_surr_id, payment_src_id, sales_surr_id, customer_surr_id, employee_surr_id, amount, insert_dt, update_dt)
select 
p.payment_surr_id,
p.payment_src_id,
coalesce(p.sales_surr_id, -1),
coalesce(p.customer_surr_id, -1),
coalesce(p.employee_surr_id, -1),
coalesce(p.amount, 0.00),
current_date,
current_date
from bl_3nf.bl_payments p
on conflict (payment_surr_id) do nothing;

commit;
