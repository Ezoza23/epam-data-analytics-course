-- setup schemas
create schema if not exists bl_src;
create schema if not exists bl_cl;
create schema if not exists bl_3nf;

-- 1. staging tables matching your csv structures
drop table if exists bl_src.src_offline_sales cascade;
create table bl_src.src_offline_sales (
transaction_date date,
fiscal_quarter varchar(10),
day_of_week varchar(15),
distributor_id int,
distributor_name varchar(255),
distributor_country varchar(100),
distributor_city varchar(100),
distributor_type varchar(50),
distributor_tier varchar(50),
product_id int,
product_name varchar(255),
product_description text,
category_id int,
category_name varchar(100),
unit_weight numeric(10,2),
brand_id int,
brand_name varchar(100),
brand_owner varchar(100),
brand_origin_country varchar(100),
brand_market_segment varchar(50),
brand_established_year int,
location_id int,
location_street varchar(255),
location_city varchar(100),
location_country varchar(100),
location_region varchar(100),
location_postal_code varchar(20),
quantity_sold int,
unit_price numeric(10,2),
gross_amount numeric(12,2));

drop table if exists bl_src.src_online_sales cascade;
create table bl_src.src_online_sales (
sale_date date,
calendar_month_num int,
calendar_year int,
employee_id int,
first_name varchar(100),
last_name varchar(100),
email varchar(100),
job_title varchar(100),
department varchar(100),
hire_date date,
distributor_id int,
distributor_name varchar(255),
distributor_status varchar(50),
distributor_region varchar(100),
payment_terms varchar(50),
contract_type varchar(50),
location_id int,
store_name varchar(100),
city varchar(100),
country varchar(100),
management_region varchar(100),
economic_region varchar(100),
product_id int,
product_sku varchar(100),
product_name varchar(255),
subcategory_name varchar(100),
package_type varchar(50),
is_perishable boolean,
brand_id int,
brand_name varchar(100),
brand_manager varchar(100),
brand_tier varchar(50),
global_presence_flag boolean,
brand_status varchar(50),
sale_id int,
payment_id int,
gross_amount numeric(12,2));


-- 2. target 3nf master tables (bl_3nf)
drop table if exists bl_3nf.ce_brands cascade;
create table bl_3nf.ce_brands (
brand_id int primary key,
brand_name varchar(100),
brand_tier varchar(50),
refresh_dt timestamp);

drop table if exists bl_3nf.ce_products cascade;
create table bl_3nf.ce_products (
product_id int primary key,
product_name varchar(255),
brand_id int references bl_3nf.ce_brands(brand_id),
refresh_dt timestamp);

drop table if exists bl_3nf.ce_distributors cascade;
create table bl_3nf.ce_distributors (
distributor_id int primary key,
distributor_name varchar(255),
distributor_tier varchar(50),
refresh_dt timestamp);


-- 3. centralized logging engine (bl_cl)
drop table if exists bl_cl.log_table cascade;
create table bl_cl.log_table (
log_id int generated always as identity primary key,
log_dt timestamp default now(),
proc_name varchar(100),
rows_affected int,
log_msg text);

-- logging procedure in pure plpgsql (no dollar-quoting)
create or replace procedure bl_cl.prc_write_log(
p_proc_name varchar,
p_rows_affected int,
p_msg text) as '
begin
insert into bl_cl.log_table(proc_name, rows_affected, log_msg)
values (p_proc_name, p_rows_affected, p_msg);
end;
' language plpgsql;


-- 4. delta detection functions (plpgsql, no dollar-quoting)

-- brands delta function
create or replace function bl_cl.fnc_get_new_brands()
returns table(
id int,
name varchar,
tier varchar) as '
begin
return query
with unified_src as (
select distinct brand_id as bid, brand_name as bname, ''n/a''::varchar as btier
from bl_src.src_offline_sales
union
select distinct brand_id as bid, brand_name as bname, brand_tier as btier
from bl_src.src_online_sales
)
select u.bid, u.bname, u.btier
from unified_src u
left join bl_3nf.ce_brands t on u.bid = t.brand_id
where t.brand_id is null 
or u.bname <> t.brand_name 
or u.btier <> t.brand_tier;
end;
' language plpgsql;

-- products delta function
create or replace function bl_cl.fnc_get_new_products()
returns table(
id int,
name varchar,
bid int) as '
begin
return query
with unified_src as (
select distinct product_id as pid, product_name as pname, brand_id as bid
from bl_src.src_offline_sales
union
select distinct product_id as pid, product_name as pname, brand_id as bid
from bl_src.src_online_sales
)
select u.pid, u.pname, u.bid
from unified_src u
left join bl_3nf.ce_products t on u.pid = t.product_id
where t.product_id is null 
or u.pname <> t.product_name 
or u.bid <> t.brand_id;
end;
' language plpgsql;

-- distributors delta function
create or replace function bl_cl.fnc_get_new_distributors()
returns table(
id int,
name varchar,
tier varchar) as '
begin
return query
with unified_src as (
select distinct distributor_id as did, distributor_name as dname, distributor_tier as dtier
from bl_src.src_offline_sales
union
select distinct distributor_id as did, distributor_name as dname, ''n/a''::varchar as dtier
from bl_src.src_online_sales
)
select u.did, u.dname, u.dtier
from unified_src u
left join bl_3nf.ce_distributors t on u.did = t.distributor_id
where t.distributor_id is null 
or u.dname <> t.distributor_name 
or u.dtier <> t.distributor_tier;
end;
' language plpgsql;



-- 5. loading procedures (plpgsql, loops, exceptions, no dollar-quoting)

-- load brands
create or replace procedure bl_cl.prc_load_ce_brands()
as '
declare
v_rec record;
v_rows int := 0;
begin
for v_rec in select id, name, tier from bl_cl.fnc_get_new_brands() loop
insert into bl_3nf.ce_brands(brand_id, brand_name, brand_tier, refresh_dt)
values (v_rec.id, v_rec.name, v_rec.tier, now())
on conflict (brand_id) do update
set brand_name = excluded.brand_name,
brand_tier = excluded.brand_tier,
refresh_dt = now();
v_rows := v_rows + 1;
end loop;
call bl_cl.prc_write_log(''prc_load_ce_brands'', v_rows, ''loading completed successfully'');
exception when others then
call bl_cl.prc_write_log(''prc_load_ce_brands'', 0, ''error encountered: '' || sqlerrm);
end;
' language plpgsql;

-- load products
create or replace procedure bl_cl.prc_load_ce_products()
as '
declare
v_rec record;
v_rows int := 0;
begin
for v_rec in select id, name, bid from bl_cl.fnc_get_new_products() loop
insert into bl_3nf.ce_products(product_id, product_name, brand_id, refresh_dt)
values (v_rec.id, v_rec.name, v_rec.bid, now())
on conflict (product_id) do update
set product_name = excluded.product_name,
brand_id = excluded.brand_id,
refresh_dt = now();
v_rows := v_rows + 1;
end loop;
call bl_cl.prc_write_log(''prc_load_ce_products'', v_rows, ''loading completed successfully'');
exception when others then
call bl_cl.prc_write_log(''prc_load_ce_products'', 0, ''error encountered: '' || sqlerrm);
end;
' language plpgsql;

-- load distributors
create or replace procedure bl_cl.prc_load_ce_distributors()
as '
declare
v_rec record;
v_rows int := 0;
begin
for v_rec in select id, name, tier from bl_cl.fnc_get_new_distributors() loop
insert into bl_3nf.ce_distributors(distributor_id, distributor_name, distributor_tier, refresh_dt)
values (v_rec.id, v_rec.name, v_rec.tier, now())
on conflict (distributor_id) do update
set distributor_name = excluded.distributor_name,
distributor_tier = excluded.distributor_tier,
refresh_dt = now();
v_rows := v_rows + 1;
end loop;
call bl_cl.prc_write_log(''prc_load_ce_distributors'', v_rows, ''loading completed successfully'');
exception when others then
call bl_cl.prc_write_log(''prc_load_ce_distributors'', 0, ''error encountered: '' || sqlerrm);
end;
' language plpgsql;


-- 6. authorization configuration
create role bl_cl with login password 'bl_cl_password';
grant usage on schema bl_3nf to bl_cl;
grant select, insert, update, delete on all tables in schema bl_3nf to bl_cl;



-- Testing
-- 1. populate staging tables with initial test records
insert into bl_src.src_offline_sales (distributor_id, distributor_name, distributor_tier, product_id, product_name, brand_id, brand_name) values 
(100, 'global logistics corp', 'tier 1', 10, 'energy bar premium', 5, 'active life');

insert into bl_src.src_online_sales (distributor_id, distributor_name, product_id, product_name, brand_id, brand_name, brand_tier) values 
(200, 'direct digital ltd', 20, 'hydration gel pure', 6, 'hydromax', 'premium');

-- 2. execute procedures (run #1 - initial population)
call bl_cl.prc_load_ce_brands();
call bl_cl.prc_load_ce_products();
call bl_cl.prc_load_ce_distributors();

-- query below showing rows_affected > 0
select * from bl_cl.log_table;

-- 3. execute consecutive second run (run #2 - repeatability check)
call bl_cl.prc_load_ce_brands();
call bl_cl.prc_load_ce_products();
call bl_cl.prc_load_ce_distributors();

-- query below showing new rows with rows_affected = 0
select * from bl_cl.log_table order by log_id desc limit 6;

-- verified target master tables
select * from bl_3nf.ce_brands;
select * from bl_3nf.ce_products;
select * from bl_3nf.ce_distributors;


-- execute the second run of the procedures immediately
call bl_cl.prc_load_ce_brands();
call bl_cl.prc_load_ce_products();
call bl_cl.prc_load_ce_distributors();

-- query to display the result
select 
log_id,
log_dt,
proc_name,
rows_affected,
log_msg
from bl_cl.log_table
where rows_affected = 0
order by log_id desc 
limit 3;