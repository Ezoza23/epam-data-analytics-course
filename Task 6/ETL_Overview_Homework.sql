-- task 6 – business layer 3nf ddl/dml pipelines (resubmission)
-- description: core 3nf engine executing 12-table tracking architecture

create schema if not exists bl_3nf;

-- part 1: definitions and sequences (surrogate key engines)
create sequence if not exists bl_3nf.seq_economic_regions start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_regions start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_countries start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_cities start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_addresses start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_categories start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_products start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_employees start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_stores start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_customers start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_sales start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_payments start with 1 increment by 1;


-- part 2: ddl structural schema generation (12 required tables from hw3)
-- table: bl_economic_regions
-- description: tracks macroeconomic regional classifications for international stores and market categorization.
create table if not exists bl_3nf.bl_economic_regions (
economic_region_surr_id bigint primary key default nextval('bl_3nf.seq_economic_regions'),
economic_region_src_id bigint not null,
economic_region varchar(255) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_economic_region_src unique (economic_region_src_id));

-- table: bl_regions
-- description: handles administrative geographic boundaries and operational management regional sectors.
create table if not exists bl_3nf.bl_regions (
region_surr_id bigint primary key default nextval('bl_3nf.seq_regions'),
region_src_id bigint not null,
region varchar(255) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_region_src unique (region_src_id));

-- table: bl_countries
-- description: mapping lookup containing national entities paired with references to management and economic regions.
create table if not exists bl_3nf.bl_countries (
country_surr_id bigint primary key default nextval('bl_3nf.seq_countries'),
country_src_id bigint not null,
country_code varchar(255) not null,
country_name varchar(255) not null,
region_surr_id bigint not null references bl_3nf.bl_regions(region_surr_id),
economic_region_surr_id bigint not null references bl_3nf.bl_economic_regions(economic_region_surr_id),
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_country_src unique (country_src_id));

-- table: bl_cities
-- description: contains individual city locations that link directly into the national country structure layer.
create table if not exists bl_3nf.bl_cities (
city_surr_id bigint primary key default nextval('bl_3nf.seq_cities'),
city_src_id bigint not null,
city varchar(255) not null,
country_surr_id bigint not null references bl_3nf.bl_countries(country_surr_id),
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_city_src unique (city_src_id));

-- table: bl_addresses
-- description: normalizes structural details including exact streets, postal code data types, and associated phone parameters.
create table if not exists bl_3nf.bl_addresses (
address_surr_id bigint primary key default nextval('bl_3nf.seq_addresses'),
address_src_id bigint not null,
address varchar(255) not null,
city_surr_id bigint not null references bl_3nf.bl_cities(city_surr_id),
postal_code bigint not null,
phone varchar(255) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_address_src unique (address_src_id));

-- table: bl_product_categories
-- description: segment categories used to sort corporate product offerings during high-level portfolio metrics mapping.
create table if not exists bl_3nf.bl_product_categories (
category_surr_id bigint primary key default nextval('bl_3nf.seq_categories'),
category_src_id bigint not null,
category_name varchar(255) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_category_src unique (category_src_id));

-- table: bl_products
-- description: base operational scd1 product master table storing standard descriptions and classification pointers.
create table if not exists bl_3nf.bl_products (
product_surr_id bigint primary key default nextval('bl_3nf.seq_products'),
product_src_id bigint not null,
product_desc varchar(255) not null,
category_surr_id bigint not null references bl_3nf.bl_product_categories(category_surr_id),
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_product_src unique (product_src_id));

-- table: bl_stores
-- description: maps company store details, including address fields and manager historical assignment profiles.
create table if not exists bl_3nf.bl_stores (
store_surr_id bigint primary key default nextval('bl_3nf.seq_stores'),
store_src_id bigint not null,
manager_surr_id bigint not null,
address_surr_id bigint not null references bl_3nf.bl_addresses(address_surr_id),
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_store_src unique (store_src_id));

-- table: bl_employees_hist
-- description: primary scd type 2 table tracking historical variations for personal properties, profile metrics, and store links.
create table if not exists bl_3nf.bl_employees_hist (
employee_surr_id bigint default nextval('bl_3nf.seq_employees'),
employee_src_id bigint not null,
first_name varchar(255) not null,
last_name varchar(255) not null,
email varchar(255) not null,
store_surr_id bigint not null references bl_3nf.bl_stores(store_surr_id),
address_surr_id bigint not null references bl_3nf.bl_addresses(address_surr_id),
start_dt date not null,
end_dt date not null,
is_active char(1) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
primary key (employee_surr_id, start_dt));

-- table: bl_customers
-- description: stores standard commercial client files containing detailed names, emails, and address lines.
create table if not exists bl_3nf.bl_customers (
customer_surr_id bigint primary key default nextval('bl_3nf.seq_customers'),
customer_src_id bigint not null,
first_name varchar(255) not null,
last_name varchar(255) not null,
email varchar(255) not null,
address_surr_id bigint not null references bl_3nf.bl_addresses(address_surr_id),
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_customer_src unique (customer_src_id));

-- table: bl_sales
-- description: primary business transaction fact table recording individual items sold, locations, dates, and handling metrics.
create table if not exists bl_3nf.bl_sales (
sales_surr_id bigint primary key default nextval('bl_3nf.seq_sales'),
sale_src_id bigint not null,
sales_date date not null,
product_surr_id bigint not null references bl_3nf.bl_products(product_surr_id),
customer_surr_id bigint not null references bl_3nf.bl_customers(customer_surr_id),
store_surr_id bigint not null references bl_3nf.bl_stores(store_surr_id),
employee_surr_id bigint not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_sale_src unique (sale_src_id));

-- table: bl_payments
-- description: transaction fact table recording financial receipts, linking values directly to sales and managing audit files.
create table if not exists bl_3nf.bl_payments (
payment_surr_id bigint primary key default nextval('bl_3nf.seq_payments'),
payment_src_id bigint not null,
customer_surr_id bigint not null references bl_3nf.bl_customers(customer_surr_id),
employee_surr_id bigint not null,
sales_surr_id bigint not null references bl_3nf.bl_sales(sales_surr_id),
amount numeric(10,2) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_payment_src unique (payment_src_id));

commit;


-- part 3: inject default dimensional architecture rows (-1 defaults except facts)
insert into bl_3nf.bl_economic_regions (economic_region_surr_id, economic_region_src_id, economic_region, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na_economic_region', 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_regions (region_surr_id, region_src_id, region, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na_region', 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_countries (country_surr_id, country_src_id, country_code, country_name, region_surr_id, economic_region_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na', 'na_country', -1, -1, 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_cities (city_surr_id, city_src_id, city, country_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na_city', -1, 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_addresses (address_surr_id, address_src_id, address, city_surr_id, postal_code, phone, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na_address', -1, -1, 'na', 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_product_categories (category_surr_id, category_src_id, category_name, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na_category', 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_products (product_surr_id, product_src_id, product_desc, category_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na_product', -1, 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_stores (store_surr_id, store_src_id, manager_surr_id, address_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, -1, -1, 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_employees_hist (employee_surr_id, employee_src_id, first_name, last_name, email, store_surr_id, address_surr_id, start_dt, end_dt, is_active, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na', 'na', 'na', -1, -1, '1900-01-01', '9999-12-31', 'y', 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_customers (customer_surr_id, customer_src_id, first_name, last_name, email, address_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na', 'na', 'na', -1, 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

commit;


-- part 4: production dml data loading pipelines from structural source systems
-- load: bl_economic_regions
insert into bl_3nf.bl_economic_regions (economic_region_src_id, economic_region, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct coalesce(economic_region, 'na'), coalesce(economic_region, 'na_economic_region'), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date
from sa_online_sales.src_online_sales where economic_region is not null
on conflict (economic_region_src_id) do update set economic_region = excluded.economic_region, update_dt = current_date;
commit;

-- load: bl_regions
insert into bl_3nf.bl_regions (region_src_id, region, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct coalesce(management_region, 'na'), coalesce(management_region, 'na_region'), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date
from sa_online_sales.src_online_sales where management_region is not null
on conflict (region_src_id) do update set region = excluded.region, update_dt = current_date;
commit;

-- load: bl_countries
insert into bl_3nf.bl_countries (country_src_id, country_code, country_name, region_surr_id, economic_region_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct coalesce(src.country, 'na'), upper(left(coalesce(src.country, 'na'), 3)), coalesce(src.country, 'na_country'), coalesce(r.region_surr_id, -1), coalesce(e.economic_region_surr_id, -1), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date
from sa_online_sales.src_online_sales src
left join bl_3nf.bl_regions r on src.management_region = r.region_src_id
left join bl_3nf.bl_economic_regions e on src.economic_region = e.economic_region_src_id
where src.country is not null
on conflict (country_src_id) do update set country_name = excluded.country_name, region_surr_id = excluded.region_surr_id, economic_region_surr_id = excluded.economic_region_surr_id, update_dt = current_date;
commit;

-- load: bl_cities
insert into bl_3nf.bl_cities (city_src_id, city, country_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct coalesce(src.city, 'na'), coalesce(src.city, 'na_city'), coalesce(c.country_surr_id, -1), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date
from sa_online_sales.src_online_sales src
left join bl_3nf.bl_countries c on src.country = c.country_src_id
where src.city is not null
on conflict (city_src_id) do update set city = excluded.city, country_surr_id = excluded.country_surr_id, update_dt = current_date;
commit;

-- load: bl_addresses
insert into bl_3nf.bl_addresses (address_src_id, address, city_surr_id, postal_code, phone, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct coalesce(src.location_id::varchar, 'na'), coalesce(src.store_name, 'na_address'), coalesce(cit.city_surr_id, -1), -1, 'na', 'sa_online_sales', 'src_online_sales', '1', current_date, current_date
from sa_online_sales.src_online_sales src
left join bl_3nf.bl_cities cit on src.city = cit.city_src_id
where src.location_id is not null
on conflict (address_src_id) do update set address = excluded.address, city_surr_id = excluded.city_surr_id, update_dt = current_date;
commit;

-- load: bl_product_categories
insert into bl_3nf.bl_product_categories (category_src_id, category_name, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct coalesce(subcategory, 'na'), coalesce(subcategory, 'na_category'), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date
from sa_online_sales.src_online_sales where subcategory is not null
on conflict (category_src_id) do update set category_name = excluded.category_name, update_dt = current_date;
commit;

-- load: bl_products
insert into bl_3nf.bl_products (product_src_id, product_desc, category_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct coalesce(src.product_id::varchar, 'na'), coalesce(src.product_name, 'na_product'), coalesce(cat.category_surr_id, -1), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date
from sa_online_sales.src_online_sales src
left join bl_3nf.bl_product_categories cat on src.subcategory = cat.category_src_id
where src.product_id is not null
on conflict (product_src_id) do update set product_desc = excluded.product_desc, category_surr_id = excluded.category_surr_id, update_dt = current_date;
commit;

-- load: bl_stores
insert into bl_3nf.bl_stores (store_src_id, manager_surr_id, address_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct coalesce(src.location_id::varchar, 'na'), -1, coalesce(adr.address_surr_id, -1), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date
from sa_online_sales.src_online_sales src
left join bl_3nf.bl_addresses adr on src.location_id::varchar = adr.address_src_id
where src.location_id is not null
on conflict (store_src_id) do update set address_surr_id = excluded.address_surr_id, update_dt = current_date;
commit;

-- load: bl_employees_hist (scd type 2 processing re-load trajectories)
insert into bl_3nf.bl_employees_hist (employee_src_id, first_name, last_name, email, store_surr_id, address_surr_id, start_dt, end_dt, is_active, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct coalesce(src.employee_id::varchar, 'na'), coalesce(src.first_name, 'na_first'), coalesce(src.last_name, 'na_last'), coalesce(src.email, 'na_email'), coalesce(st.store_surr_id, -1), -1, coalesce(src.sale_date, current_date), '9999-12-31'::date, 'y', 'sa_online_sales', 'src_online_sales', '1', current_date, current_date
from sa_online_sales.src_online_sales src
left join bl_3nf.bl_stores st on src.location_id::varchar = st.store_src_id
where src.employee_id is not null and not exists (select 1 from bl_3nf.bl_employees_hist h where h.employee_src_id = src.employee_id::varchar);
commit;

-- load: bl_customers
insert into bl_3nf.bl_customers (customer_src_id, first_name, last_name, email, address_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct coalesce(src.customer_id::varchar, 'na'), 'na_first', 'na_last', 'na_email', -1, 'sa_online_sales', 'src_online_sales', '1', current_date, current_date
from sa_online_sales.src_online_sales src
where src.customer_id is not null
on conflict (customer_src_id) do nothing;
commit;

-- load: bl_sales
insert into bl_3nf.bl_sales (sale_src_id, sales_date, product_surr_id, customer_surr_id, store_surr_id, employee_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct coalesce(src.sale_id::varchar, 'na'), coalesce(src.sale_date, current_date), coalesce(p.product_surr_id, -1), coalesce(c.customer_surr_id, -1), coalesce(st.store_surr_id, -1), coalesce(emp.employee_surr_id, -1), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date
from sa_online_sales.src_online_sales src
left join bl_3nf.bl_products p on src.product_id::varchar = p.product_src_id
left join bl_3nf.bl_customers c on src.customer_id::varchar = c.customer_src_id
left join bl_3nf.bl_stores st on src.location_id::varchar = st.store_src_id
left join bl_3nf.bl_employees_hist emp on src.employee_id::varchar = emp.employee_src_id
where src.sale_id is not null
on conflict (sale_src_id) do nothing;
commit;

-- load: bl_payments
insert into bl_3nf.bl_payments (payment_src_id, customer_surr_id, employee_surr_id, sales_surr_id, amount, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct coalesce(src.payment_id::varchar, 'na'), coalesce(c.customer_surr_id, -1), coalesce(emp.employee_surr_id, -1), coalesce(sal.sales_surr_id, -1), coalesce(src.gross_amount, 0.00), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date
from sa_online_sales.src_online_sales src
left join bl_3nf.bl_customers c on src.customer_id::varchar = c.customer_src_id
left join bl_3nf.bl_employees_hist emp on src.employee_id::varchar = emp.employee_src_id
left join bl_3nf.bl_sales sal on src.sale_id::varchar = sal.sale_src_id
where src.payment_id is not null
on conflict (payment_src_id) do nothing;
commit;