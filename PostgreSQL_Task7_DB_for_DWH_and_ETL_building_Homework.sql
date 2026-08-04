-- initialization
create schema if not exists sa_offline_sales;
create schema if not exists sa_online_sales;
create schema if not exists bl_cl;
create schema if not exists bl_3nf;


-- staging layer
create table if not exists sa_offline_sales.src_offline_sales (
transaction_date       varchar(4000),
fiscal_quarter         varchar(4000),
day_of_week            varchar(4000),
distributor_id         varchar(4000),
distributor_name       varchar(4000),
distributor_country    varchar(4000),
distributor_city       varchar(4000),
distributor_type       varchar(4000),
distributor_tier       varchar(4000),
product_id             varchar(4000),
product_name           varchar(4000),
product_description    varchar(4000),
category_id            varchar(4000),
category_name          varchar(4000),
unit_weight            varchar(4000),
brand_id               varchar(4000),
brand_name             varchar(4000),
brand_owner            varchar(4000),
brand_origin_country   varchar(4000),
brand_market_segment   varchar(4000),
brand_established_year varchar(4000),
location_id            varchar(4000),
location_street        varchar(4000),
location_city          varchar(4000),
location_country       varchar(4000),
location_region        varchar(4000),
location_postal_code   varchar(4000),
quantity_sold          varchar(4000),
unit_price             varchar(4000),
gross_amount           varchar(4000));

create table if not exists sa_online_sales.src_online_sales (
sale_date            varchar(4000),
calendar_month_num   varchar(4000),
calendar_year        varchar(4000),
employee_id          varchar(4000),
first_name           varchar(4000),
last_name            varchar(4000),
email                varchar(4000),
job_title            varchar(4000),
department           varchar(4000),
hire_date            varchar(4000),
distributor_id       varchar(4000),
distributor_name     varchar(4000),
distributor_status   varchar(4000),
distributor_region   varchar(4000),
payment_terms        varchar(4000),
contract_type        varchar(4000),
location_id          varchar(4000),
store_name           varchar(4000),
city                 varchar(4000),
country              varchar(4000),
management_region    varchar(4000),
economic_region      varchar(4000),
product_id           varchar(4000),
product_sku          varchar(4000),
product_name         varchar(4000),
subcategory_name     varchar(4000),
package_type         varchar(4000),
is_perishable        varchar(4000),
brand_id             varchar(4000),
brand_name           varchar(4000),
brand_manager        varchar(4000),
brand_tier           varchar(4000),
global_presence_flag varchar(4000),
brand_status         varchar(4000),
sale_id              varchar(4000),
payment_id           varchar(4000),
gross_amount         varchar(4000));


-- 3. sequences for surrogate key
create sequence if not exists bl_3nf.seq_ce_regions start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_ce_countries start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_ce_cities start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_ce_locations start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_ce_categories start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_ce_subcategories start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_ce_brands start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_ce_products start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_ce_distributors start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_ce_stores start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_ce_employees_scd start with 1 increment by 1;


-- 3NF
create sequence if not exists bl_3nf.seq_ce_customers start with 1 increment by 1;

create table if not exists bl_3nf.ce_customers (
customer_id    bigint primary key,
customer_src_id varchar(255) not null,
first_name     varchar(100) not null,
last_name      varchar(100) not null,
email          varchar(255) not null,
insert_dt      date not null,
update_dt      date not null,
source_system  varchar(100) not null,
source_entity  varchar(100) not null);

-- Default row insertion
insert into bl_3nf.ce_customers (customer_id, customer_src_id, first_name, last_name, email, insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', 'n.a.', 'n.a.', '1900-01-01', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (customer_id) do nothing;
create sequence if not exists bl_3nf.seq_ce_economic_regions start with 1 increment by 1;

create table if not exists bl_3nf.ce_economic_regions (
economic_region_id   bigint primary key,
economic_region_src_id varchar(255) not null,
economic_region_name   varchar(255) not null,
insert_dt            date not null,
update_dt            date not null,
source_system        varchar(100) not null,
source_entity        varchar(100) not null);

-- Default row insertion
insert into bl_3nf.ce_economic_regions (economic_region_id, economic_region_src_id, economic_region_name, insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', '1900-01-01', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (economic_region_id) do nothing;
create table if not exists bl_3nf.ce_regions (
region_id     bigint primary key,
region_src_id varchar(255) not null,
region_name   varchar(255) not null,
insert_dt     date not null,
update_dt     date not null,
source_system varchar(100) not null,
source_entity varchar(100) not null);

create table if not exists bl_3nf.ce_countries (
country_id     bigint primary key,
country_src_id varchar(255) not null,
country_name   varchar(255) not null,
region_id      bigint references bl_3nf.ce_regions(region_id),
insert_dt      date not null,
update_dt      date not null,
source_system  varchar(100) not null,
source_entity  varchar(100) not null);

create table if not exists bl_3nf.ce_cities (
city_id     bigint primary key,
city_src_id varchar(255) not null,
city_name   varchar(255) not null,
country_id  bigint references bl_3nf.ce_countries(country_id),
insert_dt   date not null,
update_dt   date not null,
source_system varchar(100) not null,
source_entity varchar(100) not null);

create table if not exists bl_3nf.ce_locations (
location_id     bigint primary key,
location_src_id varchar(255) not null,
street_address  varchar(255) not null,
postal_code     varchar(50) not null,
city_id         bigint references bl_3nf.ce_cities(city_id),
insert_dt       date not null,
update_dt       date not null,
source_system   varchar(100) not null,
source_entity   varchar(100) not null);

create table if not exists bl_3nf.ce_categories (
category_id     bigint primary key,
category_src_id varchar(255) not null,
category_name   varchar(255) not null,
insert_dt       date not null,
update_dt       date not null,
source_system   varchar(100) not null,
source_entity   varchar(100) not null);

create table if not exists bl_3nf.ce_subcategories (
subcategory_id     bigint primary key,
subcategory_src_id varchar(255) not null,
subcategory_name   varchar(255) not null,
category_id        bigint references bl_3nf.ce_categories(category_id),
insert_dt          date not null,
update_dt          date not null,
source_system      varchar(100) not null,
source_entity      varchar(100) not null);

create table if not exists bl_3nf.ce_brands (
brand_id      bigint primary key,
brand_src_id  varchar(255) not null,
brand_name    varchar(255) not null,
brand_tier    varchar(100) not null,
insert_dt     date not null,
update_dt     date not null,
source_system varchar(100) not null,
source_entity varchar(100) not null);

create table if not exists bl_3nf.ce_products (
product_id     bigint primary key,
product_src_id varchar(255) not null,
product_name   varchar(255) not null,
brand_id       bigint references bl_3nf.ce_brands(brand_id),
subcategory_id bigint references bl_3nf.ce_subcategories(subcategory_id),
insert_dt      date not null,
update_dt      date not null,
source_system  varchar(100) not null,
source_entity  varchar(100) not null);

create table if not exists bl_3nf.ce_distributors (
distributor_id     bigint primary key,
distributor_src_id varchar(255) not null,
distributor_name   varchar(255) not null,
distributor_tier   varchar(100) not null,
insert_dt          date not null,
update_dt          date not null,
source_system      varchar(100) not null,
source_entity      varchar(100) not null);

create table if not exists bl_3nf.ce_stores (
store_id     bigint primary key,
store_src_id varchar(255) not null,
store_name   varchar(255) not null,
location_id  bigint references bl_3nf.ce_locations(location_id),
insert_dt    date not null,
update_dt    date not null,
source_system varchar(100) not null,
source_entity varchar(100) not null);

create table if not exists bl_3nf.ce_employees_scd (
employee_id      bigint not null,
employee_src_id  varchar(255) not null,
first_name       varchar(100) not null,
last_name        varchar(100) not null,
email            varchar(255) not null,
job_title        varchar(100) not null,
department       varchar(100) not null,
start_dt         date not null,
end_dt           date not null,
is_active        varchar(1) not null,
insert_dt        date not null,
source_system    varchar(100) not null,
source_entity    varchar(100) not null,
constraint pk_ce_employees_scd primary key (employee_id, start_dt));

-- default rows insertion
insert into bl_3nf.ce_regions (region_id, region_src_id, region_name, insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', '1900-01-01', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (region_id) do nothing;

insert into bl_3nf.ce_countries (country_id, country_src_id, country_name, region_id, insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', -1, '1900-01-01', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (country_id) do nothing;

insert into bl_3nf.ce_cities (city_id, city_src_id, city_name, country_id, insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', -1, '1900-01-01', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (city_id) do nothing;

insert into bl_3nf.ce_locations (location_id, location_src_id, street_address, postal_code, city_id, insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', 'n.a.', -1, '1900-01-01', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (location_id) do nothing;

insert into bl_3nf.ce_categories (category_id, category_src_id, category_name, insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', '1900-01-01', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (category_id) do nothing;

insert into bl_3nf.ce_subcategories (subcategory_id, subcategory_src_id, subcategory_name, category_id, insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', -1, '1900-01-01', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (subcategory_id) do nothing;

insert into bl_3nf.ce_brands (brand_id, brand_src_id, brand_name, brand_tier, insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', 'n.a.', '1900-01-01', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (brand_id) do nothing;

insert into bl_3nf.ce_products (product_id, product_src_id, product_name, brand_id, subcategory_id, insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', -1, -1, '1900-01-01', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (product_id) do nothing;

insert into bl_3nf.ce_distributors (distributor_id, distributor_src_id, distributor_name, distributor_tier, insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', 'n.a.', '1900-01-01', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (distributor_id) do nothing;

insert into bl_3nf.ce_stores (store_id, store_src_id, store_name, location_id, insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', -1, '1900-01-01', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (store_id) do nothing;

insert into bl_3nf.ce_employees_scd (employee_id, employee_src_id, first_name, last_name, email, job_title, department, start_dt, end_dt, is_active, insert_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', 'n.a.', 'n.a.', 'n.a.', 'n.a.', '1900-01-01', '9999-12-31', 'Y', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (employee_id, start_dt) do nothing;



-- logging engine
create table if not exists bl_cl.log_table (
log_id        int generated always as identity primary key,
log_dt        timestamp default now(),
proc_name     varchar(100),
rows_affected int,
log_msg       text);

create or replace procedure bl_cl.prc_write_log(
p_proc_name varchar,
p_rows_affected int,
p_msg text) as '
begin
insert into bl_cl.log_table(proc_name, rows_affected, log_msg)
values (p_proc_name, p_rows_affected, p_msg);
end;'
language plpgsql;


-- loading procedures

-- brand delta function
create or replace function bl_cl.fnc_get_new_brands()
returns table(
brand_src_id varchar,
brand_name varchar,
brand_tier varchar,
src_system varchar,
src_entity varchar) as '
begin
return query
with unified_src as (
select distinct 
coalesce(s.brand_id, ''n.a.'') as b_src_id,
coalesce(s.brand_name, ''n.a.'') as b_name,
''n.a.''::varchar as b_tier,
''SA_OFFLINE_SALES''::varchar as s_sys,
''SRC_OFFLINE_SALES''::varchar as s_ent
from sa_offline_sales.src_offline_sales s
where s.brand_id is not null
union all
select distinct 
coalesce(s.brand_id, ''n.a.'') as b_src_id,
coalesce(s.brand_name, ''n.a.'') as b_name,
coalesce(s.brand_tier, ''n.a.'') as b_tier,
''SA_ONLINE_SALES''::varchar as s_sys,
''SRC_ONLINE_SALES''::varchar as s_ent
from sa_online_sales.src_online_sales s
where s.brand_id is not null)
select u.b_src_id, u.b_name, u.b_tier, u.s_sys, u.s_ent
from unified_src u
left join bl_3nf.ce_brands t 
on u.b_src_id = t.brand_src_id 
and u.s_sys = t.source_system
where t.brand_id is null 
or u.b_name <> t.brand_name 
or u.b_tier <> t.brand_tier;
end;
' language plpgsql;


create or replace procedure bl_cl.prc_load_ce_brands()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_brands (
brand_src_id,
brand_name,
brand_tier,
source_system,
source_entity,
insert_dt,
update_dt)
select distinct
src.brand_src_id,
src.brand_name,
coalesce(src.brand_tier, 'n/a') as brand_tier,
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from (
select 
brand_id as brand_src_id, 
brand_name, 
'n/a' as brand_tier, 
'SA_OFFLINE' as source_system, 
'SRC_OFFLINE_SALES' as source_entity 
from sa_offline_sales.src_offline_sales
where brand_id is not null
union all
select 
brand_id as brand_src_id, 
brand_name, 
'n/a' as brand_tier, 
'SA_ONLINE' as source_system, 
'SRC_ONLINE_SALES' as source_entity 
from sa_online_sales.src_online_sales
where brand_id is not null) src
where not exists (
select 1 
from bl_3nf.ce_brands tgt
where tgt.brand_src_id = src.brand_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_brands', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_brands', 0, 'error: ' || sqlerrm);
end;
$$;


create or replace function bl_cl.fnc_get_new_products()
returns table(
product_src_id varchar,
product_name varchar,
brand_src_id varchar,
src_system varchar,
src_entity varchar) as '
begin
return query
with unified_src as (
select distinct 
coalesce(s.product_id, ''n.a.'') as p_src_id,
coalesce(s.product_name, ''n.a.'') as p_name,
coalesce(s.brand_id, ''n.a.'') as b_src_id,
''SA_OFFLINE_SALES''::varchar as s_sys,
''SRC_OFFLINE_SALES''::varchar as s_ent
from sa_offline_sales.src_offline_sales s
where s.product_id is not null
union all
select distinct 
coalesce(s.product_id, ''n.a.'') as p_src_id,
coalesce(s.product_name, ''n.a.'') as p_name,
coalesce(s.brand_id, ''n.a.'') as b_src_id,
''SA_ONLINE_SALES''::varchar as s_sys,
''SRC_ONLINE_SALES''::varchar as s_ent
from sa_online_sales.src_online_sales s
where s.product_id is not null)
select u.p_src_id, u.p_name, u.b_src_id, u.s_sys, u.s_ent
from unified_src u
left join bl_3nf.ce_products t 
on u.p_src_id = t.product_src_id 
and u.s_sys = t.source_system
where t.product_id is null 
or u.p_name <> t.product_name;
end;
' language plpgsql;

create or replace procedure bl_cl.prc_load_ce_products()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_products (
product_src_id,
product_name,
brand_id,
source_system,
source_entity,
insert_dt,
update_dt)
select distinct
src.product_src_id,
src.product_name,
b.brand_id,
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from (
select 
product_id as product_src_id, 
product_name, 
brand_id as brand_src_id,
'SA_OFFLINE' as source_system, 
'SRC_OFFLINE_SALES' as source_entity 
from sa_offline_sales.src_offline_sales
where product_id is not null
union all
select 
product_id as product_src_id, 
product_name, 
brand_id as brand_src_id,
'SA_ONLINE' as source_system, 
'SRC_ONLINE_SALES' as source_entity 
from sa_online_sales.src_online_sales
where product_id is not null) src
inner join bl_3nf.ce_brands b 
on b.brand_src_id = src.brand_src_id 
and b.source_system = src.source_system
where not exists (
select 1 
from bl_3nf.ce_products tgt
where tgt.product_src_id = src.product_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_products', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_products', 0, 'error: ' || sqlerrm);
end;
$$;

create or replace function bl_cl.fnc_get_new_distributors()
returns table(
distributor_src_id varchar,
distributor_name varchar,
distributor_tier varchar,
src_system varchar,
src_entity varchar) as '
begin
return query
with unified_src as (
select distinct 
coalesce(s.distributor_id, ''n.a.'') as d_src_id,
coalesce(s.distributor_name, ''n.a.'') as d_name,
coalesce(s.distributor_tier, ''n.a.'') as d_tier,
''SA_OFFLINE_SALES''::varchar as s_sys,
''SRC_OFFLINE_SALES''::varchar as s_ent
from sa_offline_sales.src_offline_sales s
where s.distributor_id is not null
union all
select distinct 
coalesce(s.distributor_id, ''n.a.'') as d_src_id,
coalesce(s.distributor_name, ''n.a.'') as d_name,
''n.a.''::varchar as d_tier,
''SA_ONLINE_SALES''::varchar as s_sys,
''SRC_ONLINE_SALES''::varchar as s_ent
from sa_online_sales.src_online_sales s
where s.distributor_id is not null)
select u.d_src_id, u.d_name, u.d_tier, u.s_sys, u.s_ent
from unified_src u
left join bl_3nf.ce_distributors t 
on u.d_src_id = t.distributor_src_id 
and u.s_sys = t.source_system
where t.distributor_id is null 
or u.d_name <> t.distributor_name 
or u.d_tier <> t.distributor_tier;
end;
' language plpgsql;

create or replace procedure bl_cl.prc_load_ce_distributors()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_distributors (
distributor_src_id,
distributor_name,
distributor_tier,
source_system,
source_entity,
insert_dt,
update_dt)
select distinct
src.distributor_src_id,
src.distributor_name,
coalesce(src.distributor_tier, 'n/a') as distributor_tier,
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from (
select 
distributor_id as distributor_src_id, 
distributor_name, 
'n/a' as distributor_tier, 
'SA_OFFLINE' as source_system, 
'SRC_OFFLINE_SALES' as source_entity 
from sa_offline_sales.src_offline_sales
where distributor_id is not null
union all
select 
distributor_id as distributor_src_id, 
distributor_name, 
'n/a' as distributor_tier, 
'SA_ONLINE' as source_system, 
'SRC_ONLINE_SALES' as source_entity 
from sa_online_sales.src_online_sales
where distributor_id is not null) src
where not exists (
select 1 
from bl_3nf.ce_distributors tgt
where tgt.distributor_src_id = src.distributor_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_distributors', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_distributors', 0, 'error: ' || sqlerrm);
end;
$$;

create or replace function bl_cl.fnc_get_new_regions()
returns table(
region_src_id varchar,
region_name varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.management_region, 'n.a.') as region_src_id,
coalesce(src.management_region, 'n.a.') as region_name,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.management_region is not null;
end;
$$ language plpgsql;

create or replace procedure bl_cl.prc_load_ce_regions()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_regions (
region_id,
region_src_id,
region_name,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_regions'),
src.region_src_id,
src.region_name,
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from (
select distinct
coalesce(location_region, 'n.a.') as region_src_id,
coalesce(location_region, 'n.a.') as region_name,
'sa_offline' as source_system,
'src_offline_sales' as source_entity
from sa_offline_sales.src_offline_sales
where location_region is not null
union all
select distinct
coalesce(management_region, 'n.a.') as region_src_id,
coalesce(management_region, 'n.a.') as region_name,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales
where management_region is not null) src
where not exists (
select 1
from bl_3nf.ce_regions tgt
where tgt.region_src_id = src.region_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_regions', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_regions', 0, 'error: ' || sqlerrm);
end;
$$;

create or replace function bl_cl.fnc_get_new_countries()
returns table(
country_src_id varchar,
country_name varchar,
region_src_id varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.country, 'n.a.') as country_src_id,
coalesce(src.country, 'n.a.') as country_name,
coalesce(src.management_region, 'n.a.') as region_src_id,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.country is not null
union all
select distinct
coalesce(src.distributor_country, 'n.a.') as country_src_id,
coalesce(src.distributor_country, 'n.a.') as country_name,
'n.a.' as region_src_id,
'sa_offline' as source_system,
'src_offline_sales' as source_entity
from sa_offline_sales.src_offline_sales src
where src.distributor_country is not null;
end;
$$ language plpgsql;

create or replace procedure bl_cl.prc_load_ce_countries()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_countries (
country_id,
country_src_id,
country_name,
region_id,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_countries'),
src.country_src_id,
src.country_name,
coalesce(r.region_id, -1),
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_countries() src
left join bl_3nf.ce_regions r
on r.region_src_id = src.region_src_id
and r.source_system = src.source_system
where not exists (
select 1
from bl_3nf.ce_countries tgt
where tgt.country_src_id = src.country_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_countries', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_countries', 0, 'error: ' || sqlerrm);
end;
$$;

create or replace function bl_cl.fnc_get_new_cities()
returns table(
city_src_id varchar,
city_name varchar,
country_src_id varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.city, 'n.a.') as city_src_id,
coalesce(src.city, 'n.a.') as city_name,
coalesce(src.country, 'n.a.') as country_src_id,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.city is not null
union all
select distinct
coalesce(src.distributor_city, 'n.a.') as city_src_id,
coalesce(src.distributor_city, 'n.a.') as city_name,
coalesce(src.distributor_country, 'n.a.') as country_src_id,
'sa_offline' as source_system,
'src_offline_sales' as source_entity
from sa_offline_sales.src_offline_sales src
where src.distributor_city is not null;
end;
$$ language plpgsql;

create or replace procedure bl_cl.prc_load_ce_cities()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_cities (
city_id,
city_src_id,
city_name,
country_id,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_cities'),
src.city_src_id,
src.city_name,
coalesce(c.country_id, -1),
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_cities() src
left join bl_3nf.ce_countries c
on c.country_src_id = src.country_src_id
and c.source_system = src.source_system
where not exists (
select 1
from bl_3nf.ce_cities tgt
where tgt.city_src_id = src.city_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_cities', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_cities', 0, 'error: ' || sqlerrm);
end;
$$;

create or replace function bl_cl.fnc_get_new_locations()
returns table(
location_src_id varchar,
street_address varchar,
postal_code varchar,
city_src_id varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.location_id, 'n.a.') as location_src_id,
'n.a.' as street_address,
'n.a.' as postal_code,
coalesce(src.city, 'n.a.') as city_src_id,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.location_id is not null
union all
select distinct
coalesce(src.location_id, 'n.a.') as location_src_id,
coalesce(src.location_street, 'n.a.') as street_address,
coalesce(src.location_postal_code, 'n.a.') as postal_code,
coalesce(src.location_city, 'n.a.') as city_src_id,
'sa_offline' as source_system,
'src_offline_sales' as source_entity
from sa_offline_sales.src_offline_sales src
where src.location_id is not null;
end;
$$ language plpgsql;

create or replace procedure bl_cl.prc_load_ce_locations()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_locations (
location_id,
location_src_id,
street_address,
postal_code,
city_id,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_locations'),
src.location_src_id,
src.street_address,
src.postal_code,
coalesce(ci.city_id, -1),
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_locations() src
left join bl_3nf.ce_cities ci
on ci.city_src_id = src.city_src_id
and ci.source_system = src.source_system
where not exists (
select 1
from bl_3nf.ce_locations tgt
where tgt.location_src_id = src.location_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_locations', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_locations', 0, 'error: ' || sqlerrm);
end;
$$;

create or replace function bl_cl.fnc_get_new_locations()
returns table(
location_src_id varchar,
street_address varchar,
postal_code varchar,
city_src_id varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.location_id, 'n.a.') as location_src_id,
'n.a.' as street_address,
'n.a.' as postal_code,
coalesce(src.city, 'n.a.') as city_src_id,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.location_id is not null
union all
select distinct
coalesce(src.location_id, 'n.a.') as location_src_id,
coalesce(src.location_street, 'n.a.') as street_address,
coalesce(src.location_postal_code, 'n.a.') as postal_code,
coalesce(src.location_city, 'n.a.') as city_src_id,
'sa_offline' as source_system,
'src_offline_sales' as source_entity
from sa_offline_sales.src_offline_sales src
where src.location_id is not null;
end;
$$ language plpgsql;

create or replace procedure bl_cl.prc_load_ce_locations()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_locations (
location_id,
location_src_id,
street_address,
postal_code,
city_id,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_locations'),
src.location_src_id,
src.street_address,
src.postal_code,
coalesce(ci.city_id, -1),
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_locations() src
left join bl_3nf.ce_cities ci
on ci.city_src_id = src.city_src_id
and ci.source_system = src.source_system
where not exists (
select 1
from bl_3nf.ce_locations tgt
where tgt.location_src_id = src.location_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_locations', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_locations', 0, 'error: ' || sqlerrm);
end;
$$;

create or replace function bl_cl.fnc_get_new_categories()
returns table(
category_src_id varchar,
category_name varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.category_id, 'n.a.') as category_src_id,
coalesce(src.category_name, 'n.a.') as category_name,
'sa_offline' as source_system,
'src_offline_sales' as source_entity
from sa_offline_sales.src_offline_sales src
where src.category_id is not null;
end;
$$ language plpgsql;

create or replace procedure bl_cl.prc_load_ce_categories()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_categories (
category_id,
category_src_id,
category_name,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_categories'),
src.category_src_id,
src.category_name,
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_categories() src
where not exists (
select 1
from bl_3nf.ce_categories tgt
where tgt.category_src_id = src.category_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_categories', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_categories', 0, 'error: ' || sqlerrm);
end;
$$;

create or replace function bl_cl.fnc_get_new_subcategories()
returns table(
subcategory_src_id varchar,
subcategory_name varchar,
category_src_id varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.subcategory_name, 'n.a.') as subcategory_src_id,
coalesce(src.subcategory_name, 'n.a.') as subcategory_name,
'n.a.' as category_src_id,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.subcategory_name is not null;
end;
$$ language plpgsql;

create or replace procedure bl_cl.prc_load_ce_subcategories()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_subcategories (
subcategory_id,
subcategory_src_id,
subcategory_name,
category_id,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_subcategories'),
src.subcategory_src_id,
src.subcategory_name,
coalesce(cat.category_id, -1),
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_subcategories() src
left join bl_3nf.ce_categories cat
on cat.category_src_id = src.category_src_id
and cat.source_system = src.source_system
where not exists (
select 1
from bl_3nf.ce_subcategories tgt
where tgt.subcategory_src_id = src.subcategory_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_subcategories', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_subcategories', 0, 'error: ' || sqlerrm);
end;
$$;

create or replace function bl_cl.fnc_get_new_stores()
returns table(
store_src_id varchar,
store_name varchar,
location_src_id varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.store_name, 'n.a.') as store_src_id,
coalesce(src.store_name, 'n.a.') as store_name,
coalesce(src.location_id, 'n.a.') as location_src_id,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.store_name is not null;
end;
$$ language plpgsql;

create or replace procedure bl_cl.prc_load_ce_stores()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_stores (
store_id,
store_src_id,
store_name,
location_id,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_stores'),
src.store_src_id,
src.store_name,
coalesce(l.location_id, -1),
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_stores() src
left join bl_3nf.ce_locations l
on l.location_src_id = src.location_src_id
and l.source_system = src.source_system
where not exists (
select 1
from bl_3nf.ce_stores tgt
where tgt.store_src_id = src.store_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_stores', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_stores', 0, 'error: ' || sqlerrm);
end;
$$;

create or replace function bl_cl.fnc_get_new_economic_regions()
returns table(
econ_reg_src_id varchar,
econ_reg_name varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.economic_region, 'n.a.') as econ_reg_src_id,
coalesce(src.economic_region, 'n.a.') as econ_reg_name,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.economic_region is not null;
end;
$$ language plpgsql;

create or replace procedure bl_cl.prc_load_ce_economic_regions()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_economic_regions (
economic_region_id,
economic_region_src_id,
economic_region_name,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_economic_regions'),
src.econ_reg_src_id,
src.econ_reg_name,
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_economic_regions() src
where not exists (
select 1
from bl_3nf.ce_economic_regions tgt
where tgt.economic_region_src_id = src.econ_reg_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_economic_regions', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_economic_regions', 0, 'error: ' || sqlerrm);
end;
$$;

create or replace function bl_cl.fnc_get_new_customers()
returns table(
cust_src_id varchar,
first_name varchar,
last_name varchar,
email varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.email, 'n.a.') as cust_src_id,
coalesce(src.first_name, 'n.a.') as first_name,
coalesce(src.last_name, 'n.a.') as last_name,
coalesce(src.email, 'n.a.') as email,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.email is not null;
end;
$$ language plpgsql;

create or replace procedure bl_cl.prc_load_ce_customers()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_customers (
customer_id,
customer_src_id,
first_name,
last_name,
email,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_customers'),
src.cust_src_id,
src.first_name,
src.last_name,
src.email,
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_customers() src
where not exists (
select 1
from bl_3nf.ce_customers tgt
where tgt.customer_src_id = src.cust_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_customers', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_customers', 0, 'error: ' || sqlerrm);
end;
$$;


-- SECURITY & AUTHORIZATION CONFIGURATION
do $$ 
begin
if not exists (select from pg_catalog.pg_roles where rolname = 'bl_cl') then
create role bl_cl with login password 'bl_cl_password';
end if;
end $$;

grant usage on schema bl_3nf to bl_cl;
grant select, insert, update, delete on all tables in schema bl_3nf to bl_cl;
grant usage, select on all sequences in schema bl_3nf to bl_cl;



-- test
select table_schema, table_name 
from information_schema.tables 
where table_schema in ('sa_offline_sales', 'sa_online_sales', 'bl_3nf', 'bl_cl')
order by table_schema, table_name;

call bl_cl.prc_load_ce_brands();
call bl_cl.prc_load_ce_products();
call bl_cl.prc_load_ce_distributors();

select log_id, log_dt, proc_name, rows_affected, log_msg
from bl_cl.log_table
order by log_id asc;

select * from bl_3nf.ce_brands order by brand_id asc limit 5;
select * from bl_3nf.ce_products order by product_id asc limit 5;
select * from bl_3nf.ce_distributors order by distributor_id asc limit 5;


-- Second execution run
call bl_cl.prc_load_ce_brands();
call bl_cl.prc_load_ce_products();
call bl_cl.prc_load_ce_distributors();
-- Query to show repeatability verification
select log_id, log_dt, proc_name, rows_affected, log_msg
from bl_cl.log_table
order by log_id desc
limit 3;






